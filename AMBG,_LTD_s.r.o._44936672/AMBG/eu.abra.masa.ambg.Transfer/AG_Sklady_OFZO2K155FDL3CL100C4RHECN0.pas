const
 cMainStore_ID  = '1000000101';
 cDivision_ID   = '1000000101';
 cOTDocqueue_ID = 'L000000101';
 cITDocQueue_ID = 'N000000101';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vrátit na 001';
  mAction.Hint := 'Vrátí kompletní zásobu na sklad 001';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ReturnOn001;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vrátit z 001';
  mAction.Hint := 'Vrátí kompletní zásobu ze skladu 001';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ReturnFrom001;
end;

Procedure ReturnOn001(Sender:TComponent);
var
 mSite:TSiteForm;
 mStoreList, mStoreCardList, mITList,mOTList:TStringList;
 mImportMan: TNxDocumentImportManager;
 mOS: TNxCustomObjectSpace;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 i,j,k, mVIES:integer;
 mDate, mQuantity:Extended;
 mOTBO, mOTRowBO:TNxCustomBusinessObject;
 mOTRows:TNxCustomBusinessMonikerCollection;
 mOutgoingTransfer_ID, mOTName, mCountry_ID:String;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 mStoreList:=TStringList.Create;
 mITList:=TStringList.Create;
 mOTList:=TStringList.create;
 TBusRollSiteForm(mSite).List.GetSelectedId(mStoreList);
 if mStoreList.IndexOf(cMainStore_ID)>-1 then begin
   NxShowSimpleMessage('Označené záznamy obsahují cílový sklad, nelze pokračovat.',mSite);
   exit;
 end;
 if NxMessageBox('Dotaz', 'Přejete si vrátit zásobu z označených skladů ('+IntToStr(mStoreList.Count)+') na sklad 001?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
   if GetDataForTransfer2(mSite, mDate,mCountry_ID,mVIES) then begin
     WaitWin.StartProgress('Čekejte, prosím ...', '',  mStoreList.count);
     for i:=0 to mStoreList.count-1 do begin
        mStoreCardList:=TStringList.create;
        mOS.SQLSelect('Select storecard_id from storesubcards where store_id='+QuotedStr(mStoreList.Strings[i])+' and quantity>0',mStoreCardList);
        if mStoreCardList.Count>0 then begin
           mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
           mOTBO.New;
           mOTBO.prefill;
           mOTBO.SetFieldValueAsString('DocQueue_ID', cOTDocQueue_ID);
           mOTBO.SetFieldValueAsDateTime('DocDate$Date', mDate);
           mOTBO.SetFieldValueAsString('X_FromStore_ID', mStoreList.Strings[i]);
           mOTBO.SetFieldValueAsString('Description', 'Vracení ze skladu '+mOTBO.GetFieldValueAsString('X_FromStore_ID.Code'));
           if not(NxIsEmptyOID(mCountry_ID)) then begin
             mOTBO.SetFieldValueAsInteger('TradeType',6);
             mOTBO.SetFieldValueAsString('Country_ID', mCountry_ID);
             mOTBO.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
             mOTBO.SetFieldValueAsString('IntrastatTransactionType_ID','6001000000');
             mOTBO.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');
             mOTBO.SetFieldValueAsInteger('VIESKind', mVIES);
           end;
           mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
           for j:=0 to mStoreCardList.count-1 do begin
             mOTRowBO:=mOTRows.AddNewObject;
             mOTRowBO.SetFieldValueAsInteger('RowType',3);
             mOTRowBO.SetFieldValueAsString('Store_ID',mStoreList.Strings[i]);
             mOTRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCardList.Strings[j]);
             mOTRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
             mQuantity:=mOS.SQLSelectFirstAsExtended('Select quantity from storesubcards where storecard_id='+QuotedStr(mStoreCardList.Strings[j])+
                                                     ' and store_id='+QuotedStr(mStoreList.Strings[i]),0);
             mOTRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
           end;
           mOTBO.save;
           mOTList.add(QuotedStr(mOTBO.OID));
           mInputParams := TNxParameters.Create;
            try
              mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
              mParam.AsString := cITDocQueue_ID;
              mParam := mInputParams.GetOrCreateParam(dtString, 'Store_ID');
              mParam.AsString := cMainStore_ID;
              mImportMan := NxCreateDocumentImportManager(mOS, Class_OutgoingTransfer, Class_IncomingTransfer);
              try
                mImportMan.AddInputDocument(mOTBO.OID);
                mimportman.SelectedHeader:=mOTBO;
                mImportMan.LoadParams(mInputParams);
                mImportMan.Execute;
                mImportMan.CheckOutputDocument;
                mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID',cITDocQueue_ID);
                mImportMan.OutputDocument.SetFieldValueAsBoolean('X_FromScript', true);
                mImportMan.OutputDocument.SetFieldValueAsString('X_FromStore_ID',mStoreList.Strings[i]);
                mImportMan.OutputDocument.save;
                mITList.add(QuotedStr(mImportMan.OutputDocument.OID));
              finally
                mImportMan.free;
              end;
            finally
             mInputParams.free;
            end;
        end;
      WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mStoreList.Count));
      WaitWin.StepIt;
     end;
    WaitWin.Stop;
   end;
   if mITList.Count>0 then begin
     mSite.ShowSite(Site_OutgoingTransfers,true,'QueryByUserDynSQLCondition;A.id in ('+mOTList.DelimitedText+')');
   end;
 end;
end;

Procedure ReturnFrom001(Sender:TComponent);
var
 mSite:TSiteForm;
 mStoreList, mITList, mDocList,mOTList:TStringList;
 mOS:TNxCustomObjectSpace;
 i,j,k,l:Integer;
 mDocument_ID, mCountry_ID,mOTFirm_ID:string;
 mDate:extended;
 mVIES:integer;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mQuantity, mCena9, mCena13, mPriceCZK:Extended;
 mOTBO, mOTRowBO, mOrigITBO, mOrigITRowBO:TNxCustomBusinessObject;
 mOTRows, mOrigRows:TNxCustomBusinessMonikerCollection;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 mStoreList:=TStringList.Create;
 mDocList:=TStringList.Create;
 mITList:=TStringList.Create;
 mOTList:=TStringList.Create;
 NxShowMessage('Upozornění', 'Z označených skladů vrátí pouze ty, které na sobě mají převodku na sklad 001 a datum vrácení bude vyšší nebo rovno původnímu datu.', mdWarning,true, mSite);
 TBusRollSiteForm(mSite).List.GetSelectedId(mStoreList);
 for i:=0 to mStoreList.Count-1 do begin
   mDocument_ID:=mOS.SQLSelectFirstAsString('Select id from storedocuments where X_FromScript='+Quotedstr('A')+' and X_UsedForOT='+Quotedstr('N')+' and X_FromStore_ID='+quotedstr(mStoreList.Strings[i]),'');
   if not(NxIsEmptyOID(mDocument_ID)) then mDocList.Add(mDocument_ID);
 end;
 if mDocList.count=0 then begin
   NxShowSimpleMessage('Nepovedlo se dohledat doklady převodu pro označené sklady. Ukončuji.',mSite);
   exit;
 end;
 if mDocList.count>0 then begin
   if NxMessageBox('Dotaz', 'Přejete si vrátit zásobu na '+#13#10+'označené sklady('+IntToStr(mStoreList.Count)+') a dohledané doklady('+IntToStr(mDocList.Count)+')'+#13#10+'ze skladu 001?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
     if GetDataForTransfer2(mSite, mDate, mCountry_ID, mVIES) then begin
      WaitWin.StartProgress('Čekejte, prosím ...', '',  mDocList.count);
      for i:=0 to mDocList.count-1 do begin
// do objektu morigitbo natahnoout doklad
         mOrigITBO:=mOS.CreateObject(Class_IncomingTransfer);
         mOrigITBO.Load(mDocList.Strings[i],nil);
         //zjisit, že mdate je vyšší nebo rovno původnímu datu
         if mDate < mOrigITBO.GetFieldValueAsDateTime('DocDate$date')
          then begin
           NxShowSimpleMessage('Datum je nižší než původní datum dokladu. Ukončuji.',mSite);
           exit
          end;
         mOrigRows:=mOrigITBO.GetLoadedCollectionMonikerForFieldCode(mOrigITBO.GetFieldCode('Rows'));
         mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
         mOTBO.New;
         mOTBO.prefill;
         mOTBO.SetFieldValueAsString('DocQueue_ID', cOTDocqueue_ID);
         mOTBO.SetFieldValueAsString('Description', 'Odeslání na sklad '+mOrigITBO.GetFieldValueAsString('X_FromStore_ID.code'));
         mOTBO.SetFieldValueAsDateTime('DocDate$Date', mDate);
         mOTBO.SetFieldValueAsString('X_FromStore_ID',mOrigITBO.GetFieldValueAsString('X_FromStore_ID'));
         mOTFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and id='+QuotedStr(mOTBO.GetFieldValueAsString('X_FromStore_ID.X_Customer_ID')),'');
         if NxIsEmptyOID(mOTFirm_ID) then
           mOTFirm_ID:=mOS.SQLSelectFirstAsString('Select firm_id from firms where hidden=''N'' and id='+QuotedStr(mOTBO.GetFieldValueAsString('X_FromStore_ID.X_Customer_ID')),'');
         mOTBO.SetFieldValueAsString('Firm_ID', mOTFirm_ID);
         if not(NxIsEmptyOID(mCountry_ID)) then begin
          mOTBO.SetFieldValueAsInteger('TradeType',6);
          mOTBO.SetFieldValueAsString('Country_ID', mCountry_ID);
          mOTBO.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
          mOTBO.SetFieldValueAsString('IntrastatTransactionType_ID','6101000000');
          mOTBO.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');
          mOTBO.SetFieldValueAsInteger('VIESKind', mVIES);
         end;
         mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
         for l:=0 to mOrigRows.Count-1 do begin
           mOrigITRowBO:=(mOrigRows.BusinessObject[l]);
              mcena9:=0;
              mcena13:=0;
              mOTRowBO:=mOTRows.AddNewObject;
              mOTRowBO.SetFieldValueAsInteger('RowType',3);
              mOTRowBO.SetFieldValueAsString('Store_ID',cMainStore_ID);
              mOTRowBO.SetFieldValueAsString('StoreCard_ID',mOrigITRowBO.GetFieldValueAsString('StoreCard_ID'));
              mOTRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
              mOTRowBO.SetFieldValueAsFloat('Quantity', mOrigITRowBO.GetFieldValueAsFloat('Quantity'));
              mCena9:=NxEvalObjectExprAsFloatDef(mOTRowBO,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', ' +
                                                          QuotedStr(mOTRowBO.GetFieldValueAsString('StoreCard_ID')) + ','+
                                                          Quotedstr('2500000101')+', '+Quotedstr(mOTRowBO.GetFieldValueAsString('Qunit'))+',false,'+
                                                          QuotedStr('0000EUR000')+','+inttostr(trunc(mDate))+')',0);
              mCena13:=NxEvalObjectExprAsFloatDef(mOTRowBO,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', ' +
                                                          QuotedStr(mOTRowBO.GetFieldValueAsString('StoreCard_ID')) + ','+
                                                          Quotedstr('1800000101')+', '+Quotedstr(mOTRowBO.GetFieldValueAsString('Qunit'))+',false,'+
                                                          QuotedStr('0000PLN000')+','+inttostr(trunc(mDate))+')',0);
              mPriceCZK:=NxEvalObjectExprAsFloatDef(mOTRowBO,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', ' +
                                                          QuotedStr(mOTRowBO.GetFieldValueAsString('StoreCard_ID')) + ','+
                                                          Quotedstr('1000000101')+', '+Quotedstr(mOTRowBO.GetFieldValueAsString('Qunit'))+',false,'+
                                                          QuotedStr('0000CZK000')+','+inttostr(trunc(mDate))+')',0);
              if mOTBO.GetFieldValueAsString('Country_ID.code')='SK' then mOTRowBO.SetFieldValueAsFloat('X_Price',mCena9);
              if mOTBO.GetFieldValueAsString('Country_ID.code')='PL' then mOTRowBO.SetFieldValueAsFloat('X_Price',mCena13);
              if mOTBO.GetFieldValueAsString('Country_ID.code')='HU' then mOTRowBO.SetFieldValueAsFloat('X_Price',mCena9);
              if mOTBO.GetFieldValueAsString('Country_ID.code')='SK' then mOTRowBO.SetFieldValueAsFloat('X_Price2',mCena9);
              if mOTBO.GetFieldValueAsString('Country_ID.code')='PL' then mOTRowBO.SetFieldValueAsFloat('X_Price2',mCena13);
              if mOTBO.GetFieldValueAsString('Country_ID.code')='HU' then mOTRowBO.SetFieldValueAsFloat('X_Price2',mCena9);
              mOTRowBO.SetFieldValueAsFloat('InitialLocalIntrastatAmount',mPriceCZK);
           end;
         mOTBO.save;
         mOTList.add(QuotedStr(mOTBO.OID));
         minputParams := TNxParameters.Create;
          try
              mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
              mParam.AsString := cITDocQueue_ID;
              mParam := mInputParams.GetOrCreateParam(dtString, 'Store_ID');
              mParam.AsString := mOrigITBO.GetFieldValueAsString('X_FromStore_ID');
              mImportMan := NxCreateDocumentImportManager(mOS, Class_OutgoingTransfer, Class_IncomingTransfer);
              try
                mImportMan.AddInputDocument(mOTBO.OID);
                mImportMan.SelectedHeader:=mOTBO;
                mImportMan.LoadParams(mInputParams);
                mImportMan.Execute;
                mImportMan.CheckOutputDocument;
                mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID',cITDocQueue_ID);
                mImportMan.OutputDocument.save;
                mITList.add(QuotedStr(mImportMan.OutputDocument.OID));
              finally
                mImportMan.free;
              end;
            finally
             mInputParams.free;
            end;
          mOrigITBO.SetFieldValueAsBoolean('X_UsedForOT',true);
          morigitbo.save;
          morigitbo.free;
          mOTBO.free;
         WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mDocList.Count));
         WaitWin.StepIt;
      end;
      WaitWin.Stop;
      // zobrazit výsledky
      if mITList.Count>0 then begin
        mSite.ShowSite(Site_OutgoingTransfers,true,'QueryByUserDynSQLCondition;A.id in ('+mOTList.DelimitedText+')');
      end;
     end;
   end;
 end;
end;


Function GetDataForTransfer2(var ASite : TSiteform; var aDate:Extended; var ACountry_ID:string; var AVIES:integer;):Boolean;
var
    mLabel,mCbCCCountry: TLabel;
    mDateEd: TDateEdit;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mOS:TNxCustomObjectSpace;
    mViesList:TStringList;
    mCBVies:TComboBox;
    mCbCountry:TRollComboEdit;
 begin
 if ASite <> nil then begin
    mOS:=ASite.BaseObjectSpace;
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro převod:';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mViesList:=TStringList.Create;
    mViesList.add('Nevykazovat');
    mViesList.add('Odeslání');
    mViesList.add('Změna odběratele');
    mViesList.add('Vráceni');
    mViesList.add('Oprava');

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum dokladu:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDateEd := TDateEdit.Create(mForm);
    mDateEd.Left := 140;
    mDateEd.Top := (mCount*25)+10;
    mDateEd.Width := 80;
    mDateEd.Date := Date;
    mDateEd.Parent := mForm;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Země:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCCountry:= TLabel.Create(mForm);
    mCbCCCountry.Parent:= mForm;
    mCbCCCountry.Left:= 236;
    mCbCCCountry.Top:= (mCount*25)+12;
    mCbCCCountry.Width:= 255;

    mCbCountry:= TRollComboEdit.Create(mForm);
    mCbCountry.Parent:= mForm;
    mCbCountry.ClassID:= Roll_Countries;
    mCbCountry.Complete:= True;
    mCbCountry.Prefilling:= pmNone;
    mCbCountry.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbCountry.Top:= (mCount*25)+10;
    mCbCountry.Left:= 140;
    mCbCountry.Width:= 80;
    mCbCountry.ConnectedControl:= mCbCCCountry;
    mCbCountry.ConnectedControlField:= 'Name';

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Režim pro VIES:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCBVies:= TComboBox.Create(mForm);
    mCBVies.Parent:=mForm;
    mCBVies.Left := 140;
    mCBVies.Top := (mCount*25)+10;
    mCBVies.Width := 120;
    mCBVies.Text := '';
    mCBVies.Items:=mViesList;
    mCBVies.ItemIndex:=0;

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         Result:=True;
         aDate:=mDateEd.date;
         ACountry_ID:=mCbCountry.DataText;
         AVIES:=mCBVies.ItemIndex;
     end;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

begin
end.