uses 'eu.tomek.kamenik.fce', 'eu.tomek.kamenik.const';

const
  cRestCardCategoryID = '2000000101';
  cRestCardMenuItemID = '1000000101';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct, mAct2, mAct3: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Přiřadí materiál';
  mAct.Category := 'tabList';
  mAct.OnExecute := @SetMaterial;
  mAct2 := Self.GetNewAction;
  mAct2.Caption := 'Vyrobí';
  mAct2.Category := 'tabList';
  mAct2.OnExecute := @GeneratePLM;
  mAct3 := Self.GetNewAction;
  mAct3.Caption := 'Zruš výrobu';
  mAct3.Category := 'tabList';
  mAct3.OnExecute := @CancelProduction;
end;

Procedure SetMaterial(sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO:TNxCustomBusinessObject;
 mMaterial_ID, mtloustka, mRozmerA, mRozmerB:string;
 mResult:integer;
begin
 mSite:=TComponent(sender).DynSite;
 if Assigned(mSite) then begin
  mCurrBO:=TDynSiteForm(msite).CurrentObject;
  if Assigned(mCurrBO) then begin
   mtloustka:='';
   mMaterial_ID:='';
   if (mCurrBO.GetFieldValueAsFloat('Quantity')-GetProducedquantity(msite.BaseObjectSpace, mCurrBO.GetFieldValueAsString('StoreCard_ID')))<=0 then begin
       NxShowSimpleMessage('Výrobek je již kompletně vyroben, nelze měnit materiál. Ukončuji.',msite);
       exit;
    end;
   if mCurrBO.GetFieldValueAsInteger('U_tloustka')>0 then mtloustka:=IntToStr(mCurrBO.GetFieldValueAsInteger('U_tloustka'));
   if mCurrBO.GetFieldValueAsInteger('U_rozmer_A')>0 then mRozmerA:=IntToStr(mCurrBO.GetFieldValueAsInteger('U_rozmer_A'));
   if mCurrBO.GetFieldValueAsInteger('U_Rozmer_B')>0 then mRozmerB:=IntToStr(mCurrBO.GetFieldValueAsInteger('U_rozmer_B'));
   GetMaterial_ID(msite, mMaterial_ID,mtloustka, mrozmerA, mRozmerB, mCurrBO.GetFieldValueAsString('X_kamen_ID'),mCurrBO.GetFieldValueAsString('X_Povrch_ID'), mResult);
   if mResult=1 then begin
      if NxIsEmptyOID(mMaterial_ID) then begin
       NxShowSimpleMessage('Není vybrán materiál, ukončuji.',mSite);
       exit;
      end;
      if not(NxIsEmptyOID(mMaterial_ID)) then begin
         mCurrBO.SetFieldValueAsString('X_Material_ID',mMaterial_ID);
         mCurrBO.Save;
         TDynSiteForm(mSite).CurrentObject.Refresh;
         NxShowSimpleMessage('Materiál byl přiřazen.',mSite);

      end;
   end;
  end;
 end;
end;


procedure DeleteProductionDocument(AObjectSpace: TNxCustomObjectSpace;
  ADocumentClass: TNxPackedGuid; AOrderID, ADocumentID: string);
var
  mDocument: TNxHeaderBusinessObject;
  mLink: TNxCustomBusinessObject;
  mLinkID, mDestinationID: string;
  mDestinationClass: TNxPackedGuid;
begin
  mLinkID := AObjectSpace.SQLSelectFirstAsString(
    'SELECT ID FROM UserXLinks WHERE SourceCLSID = ' + QuotedStr(Class_ReceivedOrder) +
    ' AND Source_ID = ' + QuotedStr(AOrderID) +
    ' AND DestinationCLSID = ' + QuotedStr(ADocumentClass) +
    ' AND Destination_ID = ' + QuotedStr(ADocumentID) +
    ' AND DisplayAsSystem = ''A''', '');

  mLink := nil;
  try
    // Starší doklad může mít pouze X_OrderRow_ID.
    mDestinationID := ADocumentID;
    mDestinationClass := ADocumentClass;
    if not NxIsEmptyOID(mLinkID) then begin
      mLink := AObjectSpace.CreateObject(Class_UserXLink);
      mLink.ExplicitTransaction := True;
      mLink.Load(mLinkID, nil);
      mDestinationID := mLink.GetFieldValueAsString('Destination_ID');
      mDestinationClass := mLink.GetFieldValueAsString('DestinationCLSID');
      if (mDestinationClass <> ADocumentClass) or
         (mDestinationID <> ADocumentID) then
        RaiseException('Cíl X-vazby se změnil. Spusťte akci znovu.');
    end;

    mDocument := TNxHeaderBusinessObject(AObjectSpace.CreateObject(mDestinationClass));
    try
      mDocument.ExplicitTransaction := True;
      mDocument.Load(mDestinationID, nil);
      mDocument.Delete;
    finally
      mDocument.Free;
    end;

    if Assigned(mLink) then
      if not NxIsEmptyOID(AObjectSpace.SQLSelectFirstAsString(
        'SELECT ID FROM UserXLinks WHERE ID = ' + QuotedStr(mLinkID), '')) then
        mLink.Delete;
  finally
    if Assigned(mLink) then
      mLink.Free;
  end;
end;

procedure DeleteProductionRestCard(AObjectSpace: TNxCustomObjectSpace; ACardID: string);
var
  mCard, mSubCard: TNxCustomBusinessObject;
  mSubCardIDs: TStringList;
  mCardFilter, mCardCode: string;
  i: Integer;
begin
  mCard := AObjectSpace.CreateObject(Class_StoreCard);
  try
    mCard.ExplicitTransaction := True;
    mCard.Load(ACardID, nil);
    mCardCode := mCard.GetFieldValueAsString('Code');
    mCardFilter := ' WHERE StoreCard_ID = ' + QuotedStr(ACardID);
    if not NxIsEmptyOID(AObjectSpace.SQLSelectFirstAsString(
      'SELECT ID FROM StoreDocuments2' + mCardFilter, '')) then
      RaiseException(Format('Karta zbytku %s je použita na dalším skladovém dokladu.', [mCardCode]));

    mSubCardIDs := TStringList.Create;
    try
      AObjectSpace.SQLSelect('SELECT ID FROM StoreSubCards' + mCardFilter + ' ORDER BY ID', mSubCardIDs);
      for i := 0 to mSubCardIDs.Count - 1 do begin
        mSubCard := AObjectSpace.CreateObject(Class_StoreSubCard);
        try
          mSubCard.ExplicitTransaction := True;
          mSubCard.Load(mSubCardIDs.Strings[i], nil);
          if (mSubCard.GetFieldValueAsFloat('Quantity') <> 0) or
             (mSubCard.GetFieldValueAsFloat('BookedQuantity') <> 0) or
             (mSubCard.GetFieldValueAsFloat('AcceptedQuantity') <> 0) then
            RaiseException(Format('Karta zbytku %s má zásobu nebo rozpracovaný skladový pohyb.', [mCardCode]));
          mSubCard.Delete;
        finally
          mSubCard.Free;
        end;
      end;
    finally
      mSubCardIDs.Free;
    end;

    mCard.Delete;
  finally
    mCard.Free;
  end;
end;

procedure CancelProduction(Sender: TComponent);
const
  cDocumentsSQL = 'SELECT ID FROM StoreDocuments WHERE X_OrderRow_ID = %s AND DocumentType = %s ORDER BY ID';
  cReceiptRowsSQL =
    ' FROM StoreDocuments d JOIN StoreDocuments2 r ON r.Parent_ID = d.ID ' +
    ' LEFT JOIN StoreSubCards s ON s.StoreCard_ID = r.StoreCard_ID AND s.Store_ID = r.Store_ID ' +
    ' WHERE d.X_OrderRow_ID = %s AND d.DocumentType = ''39'' AND r.RowType = 3 ';
  cRestCardsSQL =
    'SELECT DISTINCT sc.ID FROM StoreDocuments d ' +
    'JOIN StoreDocuments2 r ON r.Parent_ID = d.ID ' +
    'JOIN StoreCards sc ON sc.ID = r.StoreCard_ID ' +
    'WHERE d.X_OrderRow_ID = %s AND d.DocumentType = ''39'' ' +
    'AND sc.StoreMenuItem_ID = %s AND sc.ID <> %s AND sc.ID <> %s ORDER BY sc.ID';
  cDeliverySQL =
    'SELECT r.ID FROM StoreDocuments2 r WHERE r.ProvideRow_ID = %s ' +
    'AND r.ProvideRowType = ''RO'' AND r.FlowType = ''21'' AND r.Quantity > 0';
var
  mSite: TSiteForm;
  mRow: TNxCustomBusinessObject;
  mObjectSpace: TNxCustomObjectSpace;
  mReceipts, mIssues, mRestCards, mCheck: TStringList;
  mRowID, mOrderID, mStockIDs, mReceiptRows, mRestCardsSQL: string;
  i: Integer;
begin
  mSite := TComponent(Sender).DynSite;
  if not Assigned(mSite) then
    Exit;
  mRow := TDynSiteForm(mSite).CurrentObject;
  if not Assigned(mRow) then begin
    NxShowSimpleMessage('Vyberte řádek objednávky.', mSite);
    Exit;
  end;

  mOrderID := mRow.GetFieldValueAsString('Parent_ID');
  if NxIsEmptyOID(mRow.OID) or NxIsEmptyOID(mOrderID) then begin
    NxShowSimpleMessage('Výrobní doklady pro vybraný řádek nebyly dohledány.', mSite);
    Exit;
  end;
  mRowID := QuotedStr(mRow.OID);
  mObjectSpace := mSite.BaseObjectSpace;
  mReceipts := TStringList.Create;
  mIssues := TStringList.Create;
  mRestCards := TStringList.Create;
  mCheck := TStringList.Create;
  try
    mObjectSpace.SQLSelect(Format(cDocumentsSQL, [mRowID, QuotedStr('39')]), mReceipts);
    mObjectSpace.SQLSelect(Format(cDocumentsSQL, [mRowID, QuotedStr('38')]), mIssues);
    if (mReceipts.Count = 0) and (mIssues.Count = 0) then begin
      NxShowSimpleMessage('Výrobní doklady pro vybraný řádek nebyly dohledány.', mSite);
      Exit;
    end;

    mRestCardsSQL := Format(cRestCardsSQL, [mRowID, QuotedStr(cRestCardMenuItemID),
      QuotedStr(mRow.GetFieldValueAsString('StoreCard_ID')), QuotedStr(cOdpadKarta_ID)]);
    mObjectSpace.SQLSelect(mRestCardsSQL, mRestCards);

    if NxMessageBox('Zruš výrobu',
      Format('Smazat výrobu k výrobku %s? Přeměna příjem: %d, Přeměna výdej: %d, karty zbytků: %d.',
        [mRow.GetFieldValueAsString('StoreCard_ID.Code'), mReceipts.Count, mIssues.Count, mRestCards.Count]),
      mdConfirm, mdbYesNo, 2, nil, False, mSite.GetSiteAppForm) <> mrYes then
      Exit;

    try
      mObjectSpace.StartTransaction(taReadCommited);
      try
        mObjectSpace.SQLSelect(Format(cDocumentsSQL, [mRowID, QuotedStr('39')]), mCheck);
        if mCheck.Text <> mReceipts.Text then
          RaiseException('Seznam výrobních dokladů se změnil. Spusťte akci znovu.');
        mCheck.Clear;
        mObjectSpace.SQLSelect(Format(cDocumentsSQL, [mRowID, QuotedStr('38')]), mCheck);
        if mCheck.Text <> mIssues.Text then
          RaiseException('Seznam výrobních dokladů se změnil. Spusťte akci znovu.');

        mCheck.Clear;
        mObjectSpace.SQLSelect(mRestCardsSQL, mCheck);
        if mCheck.Text <> mRestCards.Text then
          RaiseException('Seznam karet zbytků se změnil. Spusťte akci znovu.');

        if mReceipts.Count > 0 then begin
          if not NxIsEmptyOID(mObjectSpace.SQLSelectFirstAsString(Format(cDeliverySQL, [mRowID]), '')) then
            RaiseException('Řádek objednávky už čerpá dodací list.');

          mReceiptRows := Format(cReceiptRowsSQL, [mRowID]);
          mCheck.Clear;
          mObjectSpace.SQLSelect('SELECT r.StoreCard_ID' + mReceiptRows +
            'GROUP BY r.StoreCard_ID, r.Store_ID, s.Quantity ' +
            'HAVING COALESCE(s.Quantity, 0) < SUM(r.Quantity)', mCheck);
          if mCheck.Count > 0 then
            RaiseException('Po smazání příjmu by byla zásoba na některém skladu záporná.');

          mCheck.Clear;
          mObjectSpace.SQLSelect('SELECT DISTINCT s.ID' + mReceiptRows + 'AND s.ID IS NOT NULL', mCheck);
          mStockIDs := QuotedStr('0000000000');
          for i := 0 to mCheck.Count - 1 do
            mStockIDs := mStockIDs + ', ' + QuotedStr(mCheck.Strings[i]);

          for i := 0 to mReceipts.Count - 1 do
            DeleteProductionDocument(mObjectSpace, Class_IncomingTransformation, mOrderID, mReceipts.Strings[i]);
          // Znovu ověřit skutečný stav po odepsání příjmu ještě před vrácením materiálu.
          if not NxIsEmptyOID(mObjectSpace.SQLSelectFirstAsString(
            'SELECT ID FROM StoreSubCards WHERE Quantity < 0 AND ID IN (' + mStockIDs + ')', '')) then
            RaiseException('Po smazání příjmu je zásoba na některém skladu záporná.');
        end;

        for i := 0 to mIssues.Count - 1 do
          DeleteProductionDocument(mObjectSpace, Class_OutgoingTransformation, mOrderID, mIssues.Strings[i]);

        for i := 0 to mRestCards.Count - 1 do
          DeleteProductionRestCard(mObjectSpace, mRestCards.Strings[i]);
        mObjectSpace.Commit;
      except
        mObjectSpace.RollBack;
        RaiseException(ExceptionMessage);
      end;
    except
      NxShowSimpleMessage('Výrobu se nepodařilo zrušit. ' + ExceptionMessage, mSite);
      Exit;
    end;

    mRow.Refresh;
    NxShowSimpleMessage('Výroba pro vybraný řádek byla zrušena.', mSite);
  finally
    mCheck.Free;
    mRestCards.Free;
    mIssues.Free;
    mReceipts.Free;
  end;
end;


procedure AddProductionLink(AObjectSpace: TNxCustomObjectSpace; AOrderID, ADocumentID: string;
  ADocumentClass: TNxPackedGuid; AProductCode: string);
var
  mLink: TNxCustomBusinessObject;
begin
  mLink := AObjectSpace.CreateObject(Class_UserXLink);
  try
    mLink.ExplicitTransaction := AObjectSpace.InTransaction;
    mLink.New;
    mLink.Prefill;
    mLink.SetFieldValueAsString('SourceCLSID', Class_ReceivedOrder);
    mLink.SetFieldValueAsString('Source_ID', AOrderID);
    mLink.SetFieldValueAsString('DestinationCLSID', ADocumentClass);
    mLink.SetFieldValueAsString('Destination_ID', ADocumentID);
    mLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
    mLink.SetFieldValueAsBoolean('OneSided', False);
    mLink.SetFieldValueAsString('Description', AProductCode);
    mLink.Save;
  finally
    mLink.Free;
  end;
end;

Procedure GeneratePLM(sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO, mRestStoreCardBO:TNxCustomBusinessObject;
 mRozmerA, mRozmerB, mQuantity:Extended;
 mRozmerA2, mRozmerB2, mRestQuantity2:Extended;
 mRozmerA3, mRozmerB3, mRestQuantity3:Extended;
 mRozmerA4, mRozmerB4, mRestQuantity4:Extended;
 mRozmerA5, mRozmerB5, mRestQuantity5:Extended;
 mProcento2, mProcento3, mProcento4, mProcento5:Extended;
 mResult, mZeroResult:integer;
 mPlochaKamen, mPlochaVyrobek, mPlochaVyrobekSodpadem :Extended;
 mVyrobekName, mPlochaKamenS, mPlochaVyrobekS, mPlochaVyrobekSodpademS, mMatName:string;
 mRestStoreCard_ID, mRestStoreCard2_ID, mRestStoreCard3_ID, mRestStoreCard4_ID, mRestStoreCard5_ID:string;
 mOTBO, mITBO:TNxHeaderBusinessObject;
 mITRowBO, mOTRowBO:TNxCustomBusinessObject;
 mOTRows, mITRows, mUnits:TNxCustomBusinessMonikerCollection;
 mProcento, mRestQuantity, mAvailableQuantity:Extended;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mMaterialStoreCardBO:TNxCustomBusinessObject;
 mObjectSpace: TNxCustomObjectSpace;
 mOrderID, mProductCode, mLinkError: string;
 mLinkTransactionStarted: Boolean;
begin
 mSite:=TComponent(sender).DynSite;
 mProcento:=0;
 mProcento2:=0;
 mProcento3:=0;
 mProcento4:=0;
 mProcento5:=0;
 mRestQuantity:=0;
 mRestQuantity2:=0;
 mRestQuantity3:=0;
 mRestQuantity4:=0;
 mRestQuantity5:=0;
 if Assigned(mSite) then begin
  mCurrBO:=TDynSiteForm(msite).CurrentObject;
  if Assigned(mCurrBO) then begin
    mZeroResult:=0;
    mRestStoreCard_ID:='';
    mRestStoreCard2_ID:='';
    mRestStoreCard3_ID:='';
    mRestStoreCard4_ID:='';
    mRestStoreCard5_ID:='';
    mVyrobekName:=mCurrBO.GetFieldValueAsString('StoreCard_ID.Name');
    mPlochaVyrobek:=NxRoundByValue((mCurrBO.GetFieldValueAsInteger('U_rozmer_A')/1000)*(mCurrBO.GetFieldValueAsInteger('U_rozmer_b')/1000),ctArithmetic,0.0001);
    mPlochaVyrobekSodpadem:= ((100+mCurrBO.GetFieldValueAsInteger('U_procento'))/100)*mPlochaVyrobek;
    mPlochaVyrobekS:=NxFormatNumeric('0.0000,', mPlochaVyrobek);
    mPlochaVyrobekSodpademS:=NxFormatNumeric('0.0000,', mPlochaVyrobekSodpadem);
    if (mCurrBO.GetFieldValueAsFloat('Quantity')-GetProducedquantity(msite.BaseObjectSpace, mCurrBO.GetFieldValueAsString('StoreCard_ID')))<=0 then begin
       NxShowSimpleMessage('Výrobek je již kompletně vyroben. Ukončuji.',msite);
       exit;
    end;
    if NxMessageBox('Dotaz', 'Přejete si vyrobit '+mVyrobekName+'?', mdConfirm, mdbYesNo, 1, nil, False, mSite.GetSiteAppForm) = mrYes then begin
       if NxIsEmptyOID(mCurrBO.GetFieldValueAsString('X_Material_ID')) then begin
          NxShowSimpleMessage('Výrobek nemá přiřazený materiál. Ukončuji.',msite);
          exit;
       end;
       if not(NxIsEmptyOID(mCurrBO.GetFieldValueAsString('X_Material_ID'))) then begin
          mAvailableQuantity:=GetQuantity(msite.BaseObjectSpace,mCurrBO.GetFieldValueAsString('X_Material_ID'));
          if (mAvailableQuantity+0.0001)<mPlochaVyrobekSodpadem then begin
            NxShowSimpleMessage('Materiál '+mCurrBO.GetFieldValueAsString('X_Material_ID.name')+' není skladem v dostatečném množství (Skladem '+NxFormatNumeric('0.0000',mAvailableQuantity)+' potřeba '+NxFormatNumeric('0.0000',mPlochaVyrobekSodpadem)+') . Ukončuji.', mSite);
            exit;
          end;
          if mCurrBO.GetFieldValueAsInteger('U_rozmer_A')>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A') then begin
            NxShowSimpleMessage('Výrobek má větší rozměr A než materiál. Ukončuji.', mSite);
            exit;
          end;
          if mCurrBO.GetFieldValueAsInteger('U_rozmer_B')>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B') then begin
            NxShowSimpleMessage('Výrobek má větší rozměr A než materiál. Ukončuji.', mSite);
            exit;
          end;
       end;
       mMatName:=mCurrBO.GetFieldValueAsString('X_Material_ID.Code');
       mPlochaKamen:=NxRoundByValue((mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')/1000)*(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')/1000), ctArithmetic,0.0001);
       mPlochaKamenS:= NxFormatNumeric('0.0000,',mPlochaKamen);
       mQuantity:=mCurrBO.GetFieldValueAsFloat('Quantity');
       mRozmerA:=0;
       mRozmerB:=0;
       mRozmerA2:=0;
       mRozmerB2:=0;
       mRozmerA3:=0;
       mRozmerB3:=0;
       mRozmerA4:=0;
       mRozmerB4:=0;
       mRozmerA5:=0;
       mRozmerB5:=0;
       GetPLMData(mSite,mVyrobekName,mPlochaVyrobekS,mPlochaVyrobekSodpademS,mPlochaKamenS, mMatName, mQuantity, mRozmerA, mRozmerB, mRozmerA2, mRozmerB2,
                  mRozmerA3, mRozmerB3, mRozmerA4, mRozmerB4, mRozmerA5, mRozmerB5, mResult);
       if mResult=1 then begin

         if mQuantity=0 then begin
           NxShowSimpleMessage('Vyráběné množství musí být větší jak 0. Ukončuji.',mSite);
           Exit;
         end;
         if (mRozmerA>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')) or (mRozmerA2>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A'))
            or (mRozmerA3>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')) or (mRozmerA4>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A'))
            or (mRozmerA5>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')) then begin
            NxShowSimpleMessage('Jeden ze zbytků v rozměru A přesahuje rozměr A zdrojového materiálu. Ukončuji.',mSite);
            exit;
         end;
         if (mRozmerB>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')) or (mRozmerB2>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B'))
            or (mRozmerB3>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')) or (mRozmerB4>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B'))
            or (mRozmerB5>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')) then begin
            NxShowSimpleMessage('Jeden ze zbytků v rozměru B přesahuje rozměr B zdrojového materiálu. Ukončuji.',mSite);
            exit;
         end;
         if (mRozmerA*mRozmerB)+(mRozmerA2*mRozmerB2)+(mRozmerA3*mRozmerB3)+(mRozmerA4*mRozmerB4)+(mRozmerA5*mRozmerB5)=0 then begin
           GetZeroRest(mSite,mZeroResult);
           if not(mZeroResult=1) then exit;
         end;
         if (((mRozmerA/1000)*(mRozmerB/1000))+((mRozmerA2/1000)*(mRozmerB2/1000))+((mRozmerA3/1000)*(mRozmerB3/1000))+((mRozmerA4/1000)*(mRozmerB4/1000))+((mRozmerA5/1000)*(mRozmerB5/1000)))>mPlochaKamen then begin
            NxShowSimpleMessage('Plocha zbytků je větší než plocha kamene',mSite);
            exit;
         end;
         if mRozmerA*mRozmerB>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID', cRestCardMenuItemID);
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID', cRestCardCategoryID);
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity:=NxRoundByValue((mRozmerA/1000)*(mRozmerB/1000), ctArithmetic,0.0001);
           mProcento:= NxRoundByValue(100*((mRestQuantity/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA2*mRozmerB2>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA2));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB2));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID', cRestCardMenuItemID);
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA2)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB2)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID', cRestCardCategoryID);
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard2_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity2:=NxRoundByValue((mRozmerA2/1000)*(mRozmerB2/1000), ctArithmetic,0.0001);
           mProcento2:= NxRoundByValue(100*((mRestQuantity2/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA3*mRozmerB3>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA3));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB3));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID', cRestCardMenuItemID);
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA3)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB3)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID', cRestCardCategoryID);
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard3_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity3:=NxRoundByValue((mRozmerA3/1000)*(mRozmerB3/1000), ctArithmetic,0.0001);
           mProcento3:= NxRoundByValue(100*((mRestQuantity3/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA4*mRozmerB4>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA4));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB4));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID', cRestCardMenuItemID);
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA4)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB4)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID', cRestCardCategoryID);
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard4_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity4:=NxRoundByValue((mRozmerA4/1000)*(mRozmerB4/1000), ctArithmetic,0.0001);
           mProcento4:= NxRoundByValue(100*((mRestQuantity4/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA5*mRozmerB5>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA5));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB5));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID', cRestCardMenuItemID);
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA5)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB5)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID', cRestCardCategoryID);
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard5_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity5:=NxRoundByValue((mRozmerA5/1000)*(mRozmerB5/1000), ctArithmetic,0.0001);
           mProcento5:= NxRoundByValue(100*((mRestQuantity5/mPlochaKamen)),ctArithmetic,0.01);
         end;
         //tvorba OutgoingTransformation
         mOTBO:=TNxHeaderBusinessObject(msite.BaseObjectSpace.CreateObject(Class_OutgoingTransformation));
         mOTBO.New;
         mOTBO.Prefill;
         motbo.SetFieldValueAsString('DocQueue_ID','T200000101');
         mOTBO.SetFieldValueAsString('Firm_ID',mCurrBO.GetFieldValueAsString('Parent_ID.Firm_ID'));
         mOTBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
         mOTRows:=motbo.Rows;
         mOTRowBO:=mOTRows.AddNewObject;
         mOTRowBO.Prefill;
         mOTRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
         mOTRowBo.SetFieldValueAsString('StoreCard_ID',mCurrBO.GetFieldValueAsString('X_Material_ID'));
         mOTRowBO.SetFieldValueAsFloat('Quantity',mPlochaKamen);
         mOTRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
         mOtRowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
         mOTBO.save;

         mInputParams := TNxParameters.Create;
         mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
         mParam.AsString := 'S200000101';
         mImportMan := NxCreateDocumentImportManager(msite.BaseObjectSpace, Class_OutgoingTransformation, Class_IncomingTransformation);
         try
            mImportMan.AddInputDocument(mOTBO.OID);
            mImportMan.LoadParams(mInputParams);
            mImportMan.Execute;
            mImportMan.CheckOutputDocument;
            if Assigned(mImportMan.OutputDocument) then begin
              mITBO:=TNxHeaderBusinessObject(mImportMan.OutputDocument);
              mITBO.SetFieldValueAsString('DocQueue_ID', 'S200000101'); // musi byt...
              mITBO.SetFieldValueAsString('Firm_ID', mCurrBO.GetFieldValueAsString('Parent_ID.Firm_ID'));
              mITBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
              mITBO.SetFieldValueAsInteger('AutoFillRowsPriceTransCoef',0);
              mITRows:=mitbo.rows;
              mITRows.DeleteAll;
              mITRowBO:=mITRows.AddNewObject;
              mITRowBO.Prefill;
              mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
              mITRowBO.SetFieldValueAsString('StoreCard_ID',mCurrBO.getFieldValueAsString('StoreCard_ID'));
              mProductCode := mITRowBO.GetFieldValueAsString('StoreCard_ID.Code');
              mitrowbo.SetFieldValueAsFloat('Quantity',mQuantity);
              mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',100-(mProcento+mProcento2+mProcento3+mProcento4+mProcento5));
              mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
              mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              if (mPlochaKamen-((mQuantity*mPlochaVyrobekSodpadem)+mRestQuantity))>0 then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',cOdpadKarta_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',(mPlochaKamen-((mQuantity*mPlochaVyrobekSodpadem)+mRestQuantity+mRestQuantity2+mRestQuantity3+mRestQuantity4+mRestQuantity5)));
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',0);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity>0) and not(NxIsEmptyOID(mRestStoreCard_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity2>0) and not(NxIsEmptyOID(mRestStoreCard2_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard2_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity2);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento2);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity3>0) and not(NxIsEmptyOID(mRestStoreCard3_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard3_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity3);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento3);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity4>0) and not(NxIsEmptyOID(mRestStoreCard4_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard4_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity4);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento4);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity5>0) and not(NxIsEmptyOID(mRestStoreCard5_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard5_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity5);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento5);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              mITBO.save;
            end
            else
              RaiseException('Import z Přeměny výdej nevytvořil doklad Přeměna příjem.');
         except
           NxShowSimpleMessage('Něco se nepovedlo. '+ExceptionMessage,mSite);
           Exit;
         end;

         mObjectSpace := mSite.BaseObjectSpace;
         mOrderID := mCurrBO.GetFieldValueAsString('Parent_ID');
         mLinkError := '';
         mLinkTransactionStarted := False;
         try
           mObjectSpace.StartTransaction(taReadCommited);
           mLinkTransactionStarted := True;
           AddProductionLink(mObjectSpace, mOrderID, mOTBO.OID, Class_OutgoingTransformation, mProductCode);
           AddProductionLink(mObjectSpace, mOrderID, mITBO.OID, Class_IncomingTransformation, mProductCode);
           mObjectSpace.Commit;
         except
           mLinkError := ExceptionMessage;
           if mLinkTransactionStarted then
             mObjectSpace.RollBack;
         end;
           mMaterialStoreCardBO:=msite.BaseObjectSpace.CreateObject(Class_StoreCard);
           mMaterialStoreCardBO.Load(mCurrBO.GetFieldValueAsString('X_Material_ID'),nil);
           mMaterialStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','3000000101');
           mMaterialStoreCardBO.save;
           mMaterialStoreCardBO.free;
         if mLinkError <> '' then
           NxShowSimpleMessage('Doklady přeměny byly uloženy, ale nepodařilo se vytvořit X-vazby. ' + mLinkError, mSite)
         else
           NxShowSimpleMessage('Vyrobil jsem '+FloatToStr(mQuantity)+ ' výrobků s názvem '+mVyrobekName+'.', mSite);
       end;
    end;
  end;
 end;
end;

function GetZeroRest(var bSite:TSiteForm;var ZeroResult:integer):boolean;
var
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
begin
 Result:=False;
  if bSite <> nil then begin
    mForm:= TForm.Create(BSite);
    mForm.Left:= 300;
    mForm.Top:= 100;
    mForm.Width:= 400;
    mForm.Height:= 130;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Nulový zbytek';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zadali jste nulový zbytek, potvrďte výrobu z celého materiálu.';
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 300;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Beze zbytku';
    mButOk.Top := 50;
    mButOk.Left := 212;
    mButOk.Height := 24;
    mButOk.Width := 100;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 50;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(BSite);
    ZeroResult:=mResult;
    if mResult = 1 then begin

        Result:=true;
    end;
  end;
end;

function GetPLMData(var bSite:TSiteForm; var aVyrobekName, aPlochaVyrobekS, aPlochaVyrobeksOdpademS, aPlochaKamenS, aMatName:string;
                    var aQuantity, aRozmerA, aRozmerB, aRozmerA2, aRozmerB2, aRozmerA3, aRozmerB3, aRozmerA4, aRozmerB4, aRozmerA5, aRozmerB5:Extended; var aResult:Integer):Boolean;
var
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
 mEd:TEdit;
 mNumEd1, mNumEd2, mNumEd3:TNumEdit;
 mNumEd4, mNumEd5, mNumEd6, mNumEd7:TNumEdit;
 mNumEd8, mNumEd9, mNumEd10, mNumEd11:TNumEdit;
begin
 Result:=False;
  if bSite <> nil then begin
    mForm:= TForm.Create(BSite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 600;
    mForm.Height:= 315;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro výrobu:';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Výrobek '+aVyrobekName+' čistá plocha ' +aPlochaVyrobekS+'  s odpadem '+aPlochaVyrobeksOdpademS;
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 200;
    mLabel.Font.Size := 12;
    mlabel.Font.Style := [fsBold];

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Materiál '+aMatName+' plocha ' +aPlochaKamenS;
    mLabel.Top := 30;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 200;
    mLabel.Font.Size := 11;
    //mlabel.Font.Style := [fsBold];


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Počet kusů:';
    mLabel.Top := 70;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd1 := TNumEdit.Create(mForm);
    mNumEd1.Left := 125;
    mNumEd1.Top := 70;
    mNumEd1.Width := 80;
    mNumed1.DecimalPlaces:=0;
    mNumEd1.Value := aQuantity;
    mNumEd1.Parent := mForm;




    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Údaje pro zbytek';
    mLabel.Top := 100;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 12;
    mlabel.Font.Style := [fsBold];

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 1';
    mLabel.Top := 120;
    mLabel.Left := 135;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 2';
    mLabel.Top := 120;
    mLabel.Left := 215;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 3';
    mLabel.Top := 120;
    mLabel.Left := 295;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 4';
    mLabel.Top := 120;
    mLabel.Left := 375;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 5';
    mLabel.Top := 120;
    mLabel.Left := 455;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr A v mm:';
    mLabel.Top := 146;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd2 := TNumEdit.Create(mForm);
    mNumEd2.Left := 125;
    mNumEd2.Top := 146;
    mNumEd2.Width := 60;
    mNumed2.DecimalPlaces:=0;
    mNumEd2.Value := aRozmerA;
    mNumEd2.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr B v mm:';
    mLabel.Top := 171;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd3 := TNumEdit.Create(mForm);
    mNumEd3.Left := 125;
    mNumEd3.Top := 171;
    mNumEd3.Width := 60;
    mNumed3.DecimalPlaces:=0;
    mNumEd3.Value := aRozmerB;
    mNumEd3.Parent := mForm;

    mNumEd4 := TNumEdit.Create(mForm);
    mNumEd4.Left := 205;
    mNumEd4.Top := 146;
    mNumEd4.Width := 60;
    mNumed4.DecimalPlaces:=0;
    mNumEd4.Value := aRozmerA2;
    mNumEd4.Parent := mForm;

    mNumEd5 := TNumEdit.Create(mForm);
    mNumEd5.Left := 205;
    mNumEd5.Top := 171;
    mNumEd5.Width := 60;
    mNumed5.DecimalPlaces:=0;
    mNumEd5.Value := aRozmerB2;
    mNumEd5.Parent := mForm;

    mNumEd6 := TNumEdit.Create(mForm);
    mNumEd6.Left := 285;
    mNumEd6.Top := 146;
    mNumEd6.Width := 60;
    mNumed6.DecimalPlaces:=0;
    mNumEd6.Value := aRozmerA3;
    mNumEd6.Parent := mForm;

    mNumEd7 := TNumEdit.Create(mForm);
    mNumEd7.Left := 285;
    mNumEd7.Top := 171;
    mNumEd7.Width := 60;
    mNumed7.DecimalPlaces:=0;
    mNumEd7.Value := aRozmerB3;
    mNumEd7.Parent := mForm;

    mNumEd8 := TNumEdit.Create(mForm);
    mNumEd8.Left := 365;
    mNumEd8.Top := 146;
    mNumEd8.Width := 60;
    mNumed8.DecimalPlaces:=0;
    mNumEd8.Value := aRozmerA4;
    mNumEd8.Parent := mForm;

    mNumEd9 := TNumEdit.Create(mForm);
    mNumEd9.Left := 365;
    mNumEd9.Top := 171;
    mNumEd9.Width := 60;
    mNumed9.DecimalPlaces:=0;
    mNumEd9.Value := aRozmerB4;
    mNumEd9.Parent := mForm;

    mNumEd10 := TNumEdit.Create(mForm);
    mNumEd10.Left := 445;
    mNumEd10.Top := 146;
    mNumEd10.Width := 60;
    mNumed10.DecimalPlaces:=0;
    mNumEd10.Value := aRozmerA5;
    mNumEd10.Parent := mForm;

    mNumEd11 := TNumEdit.Create(mForm);
    mNumEd11.Left := 445;
    mNumEd11.Top := 171;
    mNumEd11.Width := 60;
    mNumed11.DecimalPlaces:=0;
    mNumEd11.Value := aRozmerB5;
    mNumEd11.Parent := mForm;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 230;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 230;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(BSite);
    aResult:=mResult;
    if mResult = 1 then begin
        aQuantity:=mNumEd1.value;
        aRozmerA:=mNumEd2.Value;
        aRozmerB:=mnumed3.value;
        aRozmerA2:=mNumEd4.Value;
        aRozmerB2:=mnumed5.value;
        aRozmerA3:=mNumEd6.Value;
        aRozmerB3:=mnumed7.value;
        aRozmerA4:=mNumEd8.Value;
        aRozmerB4:=mnumed9.value;
        aRozmerA5:=mNumEd10.Value;
        aRozmerB5:=mnumed11.value;
        Result:=true;
    end;
  end;
end;

begin
end.