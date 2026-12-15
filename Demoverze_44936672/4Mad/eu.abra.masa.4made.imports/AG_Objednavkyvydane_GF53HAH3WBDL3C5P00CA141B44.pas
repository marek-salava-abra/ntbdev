uses '.fce';

const
  cOrderQueueID = 'T100000101';
  cAttachmentQueueID = 'E200000101';
  cAttachmentCategoryID = '5000000000';
  cAttachmentRelation = 632;

procedure AddExternalID(ABO: TNxCustomBusinessObject; AExternalID: string);
var
  mIDs: TNxCustomBusinessMonikerCollection;
  mID: TNxCustomBusinessObject;
begin
  mIDs := ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('ExternalIDs'));
  mID := mIDs.AddNewObject;
  mID.Prefill;
  mID.SetFieldValueAsString('ExternalID', AExternalID);
end;

procedure SaveIssuedOrder(AOS: TNxCustomObjectSpace; AOrder: TNxCustomBusinessObject;
  AOrderNode: Variant; AExternalID: string);
var
  mRows: TNxCustomBusinessMonikerCollection;
  mRow: TNxCustomBusinessObject;
  mItems, mItem: Variant;
  mDocDate, mPeriodCode, mPeriodID, mExternalNumber: string;
  mDivisionID, mBusOrderID, mDeadline, mCurrencyCode, mCurrencyID, mVATCountryID: string;
  mRate, mRefRate: Extended;
  i: Integer;
begin
  mItems := AOrderNode.selectNodes('polozkyObchDokladu/objednavka-vydana-polozka[not(stornoPol = "true")]');
  if mItems.length = 0 then
    RaiseException('Objednávka neobsahuje žádné platné položky.');

  mDocDate := XmlText(AOrderNode, 'datVyst');
  mPeriodCode := LeftStr(mDocDate, 4);
  mPeriodID := GetPeriod(AOS, mPeriodCode);
  if NxIsEmptyOID(mPeriodID) then
    RaiseException('Období pro datum ' + mDocDate + ' nebylo nalezeno.');
  mCurrencyCode := FlexiCode(XmlText(AOrderNode, 'mena'));
  mCurrencyID := ResolveCode(AOS, 'Currencies', XmlText(AOrderNode, 'mena'), 'Kód měny');
  mRate := XmlNumber(AOrderNode, 'kurz');
  mRefRate := XmlNumber(AOrderNode, 'kurzMnozstvi');
  if (mCurrencyCode <> '') and (mCurrencyCode <> 'CZK') and ((mRate <= 0) or (mRefRate <= 0)) then
    RaiseException('Chybí platný kurz měny ' + mCurrencyCode + '.');
  mDivisionID := FindActiveCode(AOS, 'Divisions', FlexiCode(XmlText(AOrderNode, 'stredisko')));
  mBusOrderID := ResolveCode(AOS, 'BusOrders', XmlText(AOrderNode, 'zakazka'), 'Kód zakázky');
  mVATCountryID := '';
  if LeftStr(XmlText(AOrderNode, 'sazbaDphZakl'), 7) = 'key:CZ_' then
    mVATCountryID := ResolveCode(AOS, 'Countries', 'CZ', 'Kód země DPH');
  mDeadline := XmlText(AOrderNode, 'datTermin');
  mExternalNumber := Trim(XmlText(AOrderNode, 'cisDosle'));
  if mExternalNumber = '' then
    mExternalNumber := XmlText(AOrderNode, 'kod');

  AOrder.New;
  AOrder.Prefill;
  AOrder.SetFieldValueAsString('DocQueue_ID', cOrderQueueID);
  AOrder.SetFieldValueAsString('Period_ID', mPeriodID);
  AOrder.SetFieldValueAsDateTime('DocDate$DATE', ParseISODate(mDocDate));
  AOrder.SetFieldValueAsString('Firm_ID', ResolveFirm(AOS, AOrderNode));
  AOrder.SetFieldValueAsString('Description', LeftStr(XmlText(AOrderNode, 'kod'), 50));
  AOrder.SetFieldValueAsString('ExternalNumber', LeftStr(mExternalNumber, 60));
  AOrder.SetFieldValueAsString('InternalText', XmlText(AOrderNode, 'popis'));
  AOrder.SetFieldValueAsString('HeaderText', XmlText(AOrderNode, 'uvodTxt'));
  AOrder.SetFieldValueAsString('FooterText', XmlText(AOrderNode, 'zavTxt'));
  if not NxIsEmptyOID(mCurrencyID) then
    AOrder.SetFieldValueAsString('Currency_ID', mCurrencyID);
  if (mRate > 0) and (mRefRate > 0) then begin
    AOrder.SetFieldValueAsFloat('CurrRate', mRate);
    AOrder.SetFieldValueAsFloat('RefCurrRate', mRefRate);
  end;
  AOrder.SetFieldValueAsBoolean('PricesWithVAT', False);
  AOrder.SetFieldValueAsBoolean('WithPrices', True);
  AOrder.SetFieldValueAsBoolean('IsRowDiscount', True);
  if not NxIsEmptyOID(mVATCountryID) then begin
    AOrder.SetFieldValueAsString('VATCountry_ID', mVATCountryID);
    AOrder.SetFieldValueAsBoolean('VATDocument', True);
  end else if AOrder.GetFieldValueAsBoolean('VATDocument') then
    mVATCountryID := AOrder.GetFieldValueAsString('VATCountry_ID');
  AOrder.SetFieldValueAsFloat('DocumentDiscount', XmlNumber(AOrderNode, 'slevaDokl'));

  AddExternalID(AOrder, AExternalID);
  mRows := AOrder.GetLoadedCollectionMonikerForFieldCode(AOrder.GetFieldCode('Rows'));
  for i := 0 to mItems.length - 1 do begin
    mItem := mItems.item(i);
    try
      AddOrderRow(AOS, mRows, mItem, mDivisionID, mBusOrderID, mDeadline, mCurrencyCode, mVATCountryID, True);
    except
      RaiseException('Řádek ' + XmlText(mItem, 'cisRad') + ' – ' + ExceptionMessage);
    end;
  end;
  if XmlText(AOrderNode, 'stavUzivK') = 'stavDoklObch.hotovo' then
    AOrder.SetFieldValueAsBoolean('Closed', True);
  // Zahrne i řádky, které ABRA předvyplnila sama.
  for i := 0 to mRows.Count - 1 do begin
    mRow := mRows.BusinessObject[i];
    if NxIsEmptyOID(Trim(mRow.GetFieldValueAsString('Division_ID'))) then
      mRow.SetFieldValueAsString('Division_ID', cDefaultDivisionID);
  end;
  AOrder.Save;
end;

function ImportOrderAttachment(AOS: TNxCustomObjectSpace; AOrder: TNxCustomBusinessObject;
  AAttachment: Variant; ADivisionID, ABusOrderID: string): Boolean;
var
  mDocument, mContent, mRelation: TNxCustomBusinessObject;
  mContents: TNxCustomBusinessMonikerCollection;
  mExternalID, mDocumentID, mFileName, mBase64: string;
begin
  Result := False;
  mExternalID := Trim(XmlText(AAttachment, 'id'));
  mFileName := XmlText(AAttachment, 'nazSoub');
  if mExternalID = '' then
    RaiseException('Chybí externí ID přílohy.');
  if Trim(mFileName) = '' then
    RaiseException('Chybí název souboru přílohy.');

  mDocumentID := AOS.SQLSelectFirstAsString(
    'select Parent_ID from DocumentEIDS where ExternalID = ' + QuotedStr(mExternalID), '');
  if NxIsEmptyOID(mDocumentID) then begin
    mBase64 := Trim(XmlText(AAttachment, 'content'));
    if mBase64 = '' then
      RaiseException('Chybí obsah přílohy.');

    mDocument := AOS.CreateObject(Class_Document);
    try
      mDocument.New;
      mDocument.Prefill;
      mDocument.SetFieldValueAsString('DocQueue_ID', cAttachmentQueueID);
      mDocument.SetFieldValueAsString('Category_ID', cAttachmentCategoryID);
      mDocument.SetFieldValueAsString('Period_ID', AOrder.GetFieldValueAsString('Period_ID'));
      mDocument.SetFieldValueAsDateTime('DocDate$DATE', AOrder.GetFieldValueAsDateTime('DocDate$DATE'));
      mDocument.SetFieldValueAsString('Firm_ID', AOrder.GetFieldValueAsString('Firm_ID'));
      mDocument.SetFieldValueAsString('Division_ID', ADivisionID);
      if not NxIsEmptyOID(ABusOrderID) then
        mDocument.SetFieldValueAsString('BusOrder_ID', ABusOrderID);
      mDocument.SetFieldValueAsString('Description', LeftStr(mFileName, 150));

      AddExternalID(mDocument, mExternalID);
      mContents := mDocument.GetLoadedCollectionMonikerForFieldCode(mDocument.GetFieldCode('Contents'));
      mContent := mContents.AddNewObject;
      mContent.SetFieldValueAsString('FileName', mFileName);
      mContent.SetFieldValueAsBoolean('ExternalFile', False);
      mContent.SetFieldValueAsBytes('DataAsBytes', DecodeBase64(mBase64));
      mDocument.Save;
      mDocumentID := mDocument.OID;
    finally
      mDocument.Free;
    end;
  end;

  if not NxIsEmptyOID(AOS.SQLSelectFirstAsString(
    'select ID from Relations where Rel_Def = ' + IntToStr(cAttachmentRelation) +
    ' and LeftSide_ID = ' + QuotedStr(AOrder.OID) +
    ' and RightSide_ID = ' + QuotedStr(mDocumentID), '')) then
    Exit;

  mRelation := AOS.CreateObject(Class_Relation);
  try
    mRelation.New;
    mRelation.Prefill;
    mRelation.SetFieldValueAsInteger('Rel_Def', cAttachmentRelation);
    mRelation.SetFieldValueAsString('LeftSide_ID', AOrder.OID);
    mRelation.SetFieldValueAsString('RightSide_ID', mDocumentID);
    mRelation.Save;
    Result := True;
  finally
    mRelation.Free;
  end;
end;

procedure ImportOrderAttachments(AOS: TNxCustomObjectSpace; AOrder: TNxCustomBusinessObject;
  AOrderNode, AAttachments: Variant; AExistingOrderID: string;
  var ALinked, AFailed: Integer; var AErrors: string);
var
  mAttachment: Variant;
  mDivisionID, mBusOrderID, mOrderCode: string;
  i: Integer;
begin
  if AAttachments.length = 0 then
    Exit;

  mOrderCode := XmlText(AOrderNode, 'kod');
  try
    if not NxIsEmptyOID(AExistingOrderID) then
      AOrder.Load(AExistingOrderID, nil);
    mDivisionID := FindActiveCode(AOS, 'Divisions', FlexiCode(XmlText(AOrderNode, 'stredisko')));
    if NxIsEmptyOID(mDivisionID) then
      mDivisionID := cDefaultDivisionID;
    mBusOrderID := FindActiveCode(AOS, 'BusOrders', FlexiCode(XmlText(AOrderNode, 'zakazka')));
  except
    if AFailed < 10 then
      AErrors := AErrors + NxCrLf + mOrderCode + ' – přílohy – ' + ExceptionMessage;
    AFailed := AFailed + AAttachments.length;
    Exit;
  end;

  for i := 0 to AAttachments.length - 1 do begin
    mAttachment := AAttachments.item(i);
    try
      if ImportOrderAttachment(AOS, AOrder, mAttachment, mDivisionID, mBusOrderID) then
        ALinked := ALinked + 1;
    except
      AFailed := AFailed + 1;
      if AFailed <= 10 then
        AErrors := AErrors + NxCrLf + mOrderCode + ' – příloha ' +
          XmlText(mAttachment, 'nazSoub') + ' – ' + ExceptionMessage;
    end;
  end;
end;

procedure ImportXMLOrders(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mOpenDlg: TOpenDialog;
  mOrder: TNxCustomBusinessObject;
  mXML, mOrders, mOrderNode, mAttachments: Variant;
  mErrors, mAttachmentErrors, mOrderID, mExternalID: string;
  i, mCount, mImported, mFailed, mLinked, mAttachmentsFailed: Integer;
begin
  mSite := TComponent(Sender).Site;
  mOS := mSite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import vydaných objednávek z XML';
    mOpenDlg.Filter := 'Soubory s daty (*.xml)|*.xml';
    if not mOpenDlg.Execute then
      Exit;

    mXML := CreateOleObject('Msxml2.DOMDocument.6.0');
    mXML.async := False;
    mXML.resolveExternals := False;
    mXML.validateOnParse := False;
    if not mXML.load(mOpenDlg.FileName) then begin
      NxShowSimpleMessage('XML se nepodařilo načíst. ' + VarToStr(mXML.parseError.reason), mSite);
      Exit;
    end;

    mOrders := mXML.selectNodes('/winstrom/objednavka-vydana');
    mCount := mOrders.length;
    if mCount = 0 then begin
      NxShowSimpleMessage('XML neobsahuje vydané objednávky.', mSite);
      Exit;
    end;
    if NxIsEmptyOID(mOS.SQLSelectFirstAsString(
      'select ID from DocQueues where Hidden = ''N'' and ID = ' + QuotedStr(cOrderQueueID), '')) then begin
      NxShowSimpleMessage('Řada dokladů ' + cOrderQueueID + ' není dostupná.', mSite);
      Exit;
    end;

    mImported := 0;
    mFailed := 0;
    mLinked := 0;
    mAttachmentsFailed := 0;
    mAttachmentErrors := '';
    mErrors := '';
    WaitWin.StartProgress('Importuji vydané objednávky…', '', mCount);
    try
      for i := 0 to mCount - 1 do begin
        WaitWin.ChangeText(IntToStr(i + 1) + ' / ' + IntToStr(mCount));
        WaitWin.StepIt;
        mOrderNode := mOrders.item(i);
        if (XmlText(mOrderNode, 'storno') = 'true') or
          (XmlText(mOrderNode, 'stavUzivK') = 'stavDoklObch.storno') then
          Continue;
        try
          mExternalID := Trim(XmlText(mOrderNode, 'id'));
          if mExternalID = '' then
            RaiseException('Chybí externí ID objednávky.');
          mOrderID := mOS.SQLSelectFirstAsString(
            'select Parent_ID from IssuedOrderEIDS where ExternalID = ' + QuotedStr(mExternalID), '');
          mAttachments := mOrderNode.selectNodes('prilohy/priloha');
          if not NxIsEmptyOID(mOrderID) and (mAttachments.length = 0) then
            Continue;

          mOrder := mOS.CreateObject(Class_IssuedOrder);
          try
            if NxIsEmptyOID(mOrderID) then begin
              SaveIssuedOrder(mOS, mOrder, mOrderNode, mExternalID);
              mImported := mImported + 1;
            end;
            ImportOrderAttachments(mOS, mOrder, mOrderNode, mAttachments, mOrderID,
              mLinked, mAttachmentsFailed, mAttachmentErrors);
          finally
            mOrder.Free;
          end;
        except
          mFailed := mFailed + 1;
          if mFailed <= 10 then
            mErrors := mErrors + NxCrLf + XmlText(mOrderNode, 'kod') + ' – ' + ExceptionMessage;
        end;
      end;
    finally
      WaitWin.Stop;
    end;

    NxShowSimpleMessage(
      Format('Uloženo %d, přeskočeno %d, s chybou %d.', [mImported, mCount - mImported - mFailed, mFailed]) +
      NxCrLf + Format('Připojeno příloh %d, s chybou %d.', [mLinked, mAttachmentsFailed]) +
      mErrors + mAttachmentErrors, mSite);
  finally
    mOpenDlg.Free;
  end;
end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XML';
  mAction.Hint := 'XML';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportXMLOrders;
end;

begin
end.
