uses '.fce';

const
  cOrderQueueID = '4200000101';

function ImportOrder(AOS: TNxCustomObjectSpace; AOrderNode: Variant; var AWarnings: string): Boolean;
var
  mOrder: TNxCustomBusinessObject;
  mItems: Variant;
  mOrderID: string;
  mFlexiID, mOrderCode, mDocDate, mPeriodCode, mPeriodID, mExternalNumber: string;
  mCurrencyCode, mCurrencyID, mVATCountryID: string;
  mRate, mRefRate: Extended;
begin
  Result := False;
  if (XmlText(AOrderNode, 'storno') = 'true') or
     (XmlText(AOrderNode, 'stavUzivK') = 'stavDoklObch.storno') then
    Exit;
  mFlexiID := Trim(XmlText(AOrderNode, 'id'));
  if mFlexiID = '' then
    RaiseException('Chybí externí ID objednávky.');
  mOrderID := FindFlexiID(AOS, 'ReceivedOrderEIDS', mFlexiID);
  mItems := AOrderNode.selectNodes('polozkyObchDokladu/objednavka-prijata-polozka[not(stornoPol = "true")]');
  if not NxIsEmptyOID(mOrderID) then begin
    mOrder := AOS.CreateObject(Class_ReceivedOrder);
    try
      mOrder.Load(mOrderID, nil);
      Result := SyncOrderRows(AOS, mOrder, AOrderNode, mItems, False, False, AWarnings);
      if Result then
        mOrder.Save;
    finally
      mOrder.Free;
    end;
    Exit;
  end;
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
  mVATCountryID := ResolveCode(AOS, 'Countries', XmlText(AOrderNode, 'statDph'), 'Kód země DPH');
  mOrderCode := XmlText(AOrderNode, 'kod');
  mExternalNumber := Trim(XmlText(AOrderNode, 'cisDosle'));
  if mExternalNumber = '' then
    mExternalNumber := mOrderCode;
  mOrder := AOS.CreateObject(Class_ReceivedOrder);
  try
    mOrder.New;
    mOrder.Prefill;
    mOrder.SetFieldValueAsString('DocQueue_ID', cOrderQueueID);
    mOrder.SetFieldValueAsString('Period_ID', mPeriodID);
    mOrder.SetFieldValueAsDateTime('DocDate$DATE', ParseISODate(mDocDate));
    mOrder.SetFieldValueAsString('Firm_ID', ResolveFirm(AOS, AOrderNode));
    mOrder.SetFieldValueAsString('Description', LeftStr(mOrderCode, 50));
    mOrder.SetFieldValueAsString('ExternalNumber', LeftStr(mExternalNumber, 60));
    mOrder.SetFieldValueAsString('InternalText', XmlText(AOrderNode, 'popis'));
    mOrder.SetFieldValueAsString('HeaderText', XmlText(AOrderNode, 'uvodTxt'));
    mOrder.SetFieldValueAsString('FooterText', XmlText(AOrderNode, 'zavTxt'));
    if not NxIsEmptyOID(mCurrencyID) then
      mOrder.SetFieldValueAsString('Currency_ID', mCurrencyID);
    if (mRate > 0) and (mRefRate > 0) then begin
      mOrder.SetFieldValueAsFloat('CurrRate', mRate);
      mOrder.SetFieldValueAsFloat('RefCurrRate', mRefRate);
    end;
    mOrder.SetFieldValueAsBoolean('PricesWithVAT', False);
    mOrder.SetFieldValueAsBoolean('IsFinancialDiscount', False);
    mOrder.SetFieldValueAsBoolean('IsRowDiscount', True);
    if not NxIsEmptyOID(mVATCountryID) then begin
      mOrder.SetFieldValueAsString('VATCountry_ID', mVATCountryID);
      mOrder.SetFieldValueAsBoolean('VATDocument', True);
    end;
    mOrder.SetFieldValueAsFloat('DocumentDiscount', XmlNumber(AOrderNode, 'slevaDokl'));

    AddExternalID(mOrder, mFlexiID);
    SyncOrderRows(AOS, mOrder, AOrderNode, mItems, False, True, AWarnings);
    if XmlText(AOrderNode, 'stavUzivK') = 'stavDoklObch.hotovo' then
      mOrder.SetFieldValueAsBoolean('Closed', True);
    mOrder.Save;
    Result := True;
  finally
    mOrder.Free;
  end;
end;

procedure ImportXMLOrders(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mOpenDlg: TOpenDialog;
  mXML, mOrders, mOrderNode: Variant;
  mErrors, mSummary, mWarnings: string;
  i, mCount, mImported, mSkipped, mFailed: Integer;
begin
  mSite := TComponent(Sender).Site;
  mOS := mSite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import přijatých objednávek z XML';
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

    mOrders := mXML.selectNodes('/winstrom/objednavka-prijata');
    mCount := mOrders.length;
    if mCount = 0 then begin
      NxShowSimpleMessage('XML neobsahuje přijaté objednávky.', mSite);
      Exit;
    end;
    if NxIsEmptyOID(mOS.SQLSelectFirstAsString(
      'select ID from DocQueues where Hidden = ''N'' and ID = ' + QuotedStr(cOrderQueueID), '')) then begin
      NxShowSimpleMessage('Řada dokladů ' + cOrderQueueID + ' není dostupná.', mSite);
      Exit;
    end;

    mImported := 0;
    mSkipped := 0;
    mFailed := 0;
    mErrors := '';
    mWarnings := '';
    WaitWin.StartProgress('Importuji přijaté objednávky…', '', mCount);
    try
      for i := 0 to mCount - 1 do begin
        mOrderNode := mOrders.item(i);
        try
          if ImportOrder(mOS, mOrderNode, mWarnings) then
            mImported := mImported + 1
          else
            mSkipped := mSkipped + 1;
        except
          mFailed := mFailed + 1;
          if mFailed <= 10 then
            mErrors := mErrors + NxCrLf + XmlText(mOrderNode, 'kod') + ' – ' + ExceptionMessage;
        end;
        WaitWin.ChangeText(IntToStr(i + 1) + ' / ' + IntToStr(mCount));
        WaitWin.StepIt;
      end;
    finally
      WaitWin.Stop;
    end;

    mSummary := 'Uloženo ' + IntToStr(mImported) + ', přeskočeno ' + IntToStr(mSkipped) +
      ', s chybou ' + IntToStr(mFailed) + '.' + mErrors;
    if mFailed > 10 then
      mSummary := mSummary + NxCrLf + 'Zobrazeno prvních 10 chyb.';
    if mWarnings <> '' then
      mSummary := mSummary + NxCrLf + 'Řádky ke kontrole:' + mWarnings;
    NxShowSimpleMessage(mSummary, mSite);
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
