uses '.fce';

const
  cOrderQueueID = '4200000101';
  cImportStoreID = '1000000101';
  cDefaultDivisionID = '1000000101';

function XmlText(ANode: Variant; APath: string): string;
var
  mNode: Variant;
begin
  Result := '';
  mNode := ANode.selectSingleNode(APath);
  if not (VarIsNull(mNode) or VarIsClear(mNode)) then
    Result := mNode.text;
end;

function FlexiCode(AReference: string): string;
begin
  Result := Trim(AReference);
  if LeftStr(Result, 5) = 'code:' then
    Result := Copy(Result, 6, Length(Result));
end;

function XmlNumber(ANode: Variant; APath: string): Extended;
var
  mValue: string;
begin
  Result := 0;
  mValue := Trim(XmlText(ANode, APath));
  if mValue <> '' then
    Result := NxIBStrToFloat(mValue);
end;

function FindActiveCode(AOS: TNxCustomObjectSpace; ATable, ACode: string): string;
begin
  Result := '';
  if ACode <> '' then
    Result := AOS.SQLSelectFirstAsString(
      'select ID from ' + ATable + ' where Hidden = ''N'' and Code = ' + QuotedStr(ACode), '');
end;

function ResolveCode(AOS: TNxCustomObjectSpace; ATable, AReference, ALabel: string): string;
begin
  Result := FindActiveCode(AOS, ATable, FlexiCode(AReference));
  if (Trim(AReference) <> '') and NxIsEmptyOID(Result) then
    RaiseException(ALabel + ' ' + AReference + ' nebyl nalezen.');
end;

function ResolveFirm(AOS: TNxCustomObjectSpace; AOrderNode: Variant): string;
var
  mName, mICO, mDIC, mStreet, mCity, mPostCode, mCountryCode, mCountryName: string;
begin
  Result := FindActiveCode(AOS, 'Firms', FlexiCode(XmlText(AOrderNode, 'firma')));
  if not NxIsEmptyOID(Result) then
    Exit;

  mName := Trim(XmlText(AOrderNode, 'nazFirmy'));
  mICO := Trim(XmlText(AOrderNode, 'ic'));
  mDIC := Trim(XmlText(AOrderNode, 'dic'));
  if mDIC <> '' then
    Result := AOS.SQLSelectFirstAsString(
      'select min(ID) from Firms where Hidden = ''N'' and Firm_ID is null and VATIdentNumber = ' +
      QuotedStr(mDIC) + ' having count(*) = 1', '');
  if not NxIsEmptyOID(Result) then
    Exit;

  if mName = '' then
    RaiseException('V objednávce chybí název firmy.');
  mStreet := XmlText(AOrderNode, 'ulice');
  mCity := XmlText(AOrderNode, 'mesto');
  mPostCode := XmlText(AOrderNode, 'psc');
  mCountryCode := FlexiCode(XmlText(AOrderNode, 'stat'));
  mCountryName := '';
  if mCountryCode <> '' then
    mCountryName := AOS.SQLSelectFirstAsString(
      'select Name from Countries where Hidden = ''N'' and Code = ' + QuotedStr(mCountryCode), '');
  Result := GetOrCreateFirm(AOS, mName, mICO, mDIC, mStreet, mCity, mPostCode, mCountryCode, mCountryName);
end;

procedure AddOrderRow(AOS: TNxCustomObjectSpace; ARows: TNxCustomBusinessMonikerCollection;
  ARowNode: Variant; ADivisionID, ABusOrderID, ADeadline, ACurrencyCode, AVATCountryID: string);
var
  mRow: TNxCustomBusinessObject;
  mRowType: Integer;
  mFlexiType, mCatalogRef, mStoreCardID, mRef, mUnitCode, mActualUnit: string;
  mText, mDate, mVATRateID: string;
  mVATRate, mPrice: Extended;
begin
  mFlexiType := XmlText(ARowNode, 'typPolozkyK');
  mCatalogRef := Trim(XmlText(ARowNode, 'cenik'));
  if (mCatalogRef <> '') or (mFlexiType = 'typPolozky.katalog') then begin
    mRowType := 3;
    if mCatalogRef = '' then
      RaiseException('Chybí odkaz na ceníkovou položku.');
    if LeftStr(mCatalogRef, 5) = 'code:' then
      mStoreCardID := ResolveCode(AOS, 'StoreCards', mCatalogRef, 'Kód skladové karty')
    else begin
      mStoreCardID := AOS.SQLSelectFirstAsString(
        'select SC.ID from StoreCards SC join StoreCardEIDS E on E.Parent_ID = SC.ID' +
        ' where SC.Hidden = ''N'' and E.ExternalID = ' + QuotedStr(mCatalogRef), '');
      if NxIsEmptyOID(mStoreCardID) then
        RaiseException('Skladová karta ' + mCatalogRef + ' nebyla nalezena.');
    end;
  end else if mFlexiType = 'typPolozky.text' then
    mRowType := 0
  else if mFlexiType = 'typPolozky.ucetni' then
    mRowType := 1
  else
    mRowType := 2;

  mRef := XmlText(ARowNode, 'stredisko');
  if Trim(mRef) <> '' then
    ADivisionID := FindActiveCode(AOS, 'Divisions', FlexiCode(mRef));
  if NxIsEmptyOID(ADivisionID) then
    ADivisionID := cDefaultDivisionID;
  mRef := XmlText(ARowNode, 'zakazka');
  if Trim(mRef) <> '' then
    ABusOrderID := ResolveCode(AOS, 'BusOrders', mRef, 'Kód zakázky');

  mText := XmlText(ARowNode, 'nazev');
  mRow := ARows.AddNewObject;
  mRow.Prefill;
  mRow.SetFieldValueAsInteger('RowType', mRowType);
  mRow.SetFieldValueAsInteger('PosIndex', ARows.Count - 1);
  if mRowType = 3 then begin
    mRow.SetFieldValueAsString('Store_ID', cImportStoreID);
    mRow.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
  end;
  mRow.SetFieldValueAsString('Division_ID', ADivisionID);
  if not NxIsEmptyOID(ABusOrderID) then
    mRow.SetFieldValueAsString('BusOrder_ID', ABusOrderID);
  if (mText <> '') or (mRowType <> 3) then
    mRow.SetFieldValueAsString('Text', LeftStr(mText, 160));

  if mRowType <> 0 then begin
    mRow.SetFieldValueAsBoolean('DealerDiscountExcluded', True);
    mRow.SetFieldValueAsBoolean('QuantityDiscountExcluded', True);
    mDate := XmlText(ARowNode, 'datTermin');
    if Trim(mDate) = '' then
      mDate := ADeadline;
    if Trim(mDate) <> '' then
      mRow.SetFieldValueAsDateTime('DeliveryDate$DATE', ParseISODate(mDate));

    mVATRate := XmlNumber(ARowNode, 'szbDph');
    if not NxIsEmptyOID(AVATCountryID) then begin
      mVATRateID := AOS.SQLSelectFirstAsString(
        'select ID from VATRates where Country_ID = ' + QuotedStr(AVATCountryID) +
        ' and Tariff = ' + NxFloatToIBStr(mVATRate) +
        ' order by case when Hidden = ''N'' then 0 else 1 end, ID', '');
      if NxIsEmptyOID(mVATRateID) then
        RaiseException('Sazba DPH ' + NxFloatToIBStr(mVATRate) + ' % nebyla nalezena.');
      mRow.SetFieldValueAsString('VATRate_ID', mVATRateID);
    end;

    if mRowType = 1 then begin
      if (ACurrencyCode = '') or (ACurrencyCode = 'CZK') then
        mPrice := XmlNumber(ARowNode, 'sumZkl')
      else
        mPrice := XmlNumber(ARowNode, 'sumZklMen');
      mRow.SetFieldValueAsFloat('TotalPrice', mPrice);
    end else begin
      mUnitCode := FlexiCode(XmlText(ARowNode, 'mj'));
      if (mRowType = 3) and (mUnitCode <> '') then begin
        mActualUnit := AOS.SQLSelectFirstAsString(
          'select Code from StoreUnits where Parent_ID = ' + QuotedStr(mStoreCardID) +
          ' and upper(Code) = upper(' + QuotedStr(mUnitCode) + ')', '');
        // Flexi střídá KS a PCS pro tutéž jednotku. Přednost má přesná jednotka karty.
        if (mActualUnit = '') and (SameText(mUnitCode, 'ks') or SameText(mUnitCode, 'pcs')) then
          mActualUnit := AOS.SQLSelectFirstAsString(
            'select U.Code from StoreUnits U join StoreCards SC on SC.ID = U.Parent_ID' +
            ' where SC.ID = ' + QuotedStr(mStoreCardID) +
            ' and upper(U.Code) in (''KS'', ''PCS'')' +
            ' order by case when U.Code = SC.MainUnitCode then 0 else 1 end, U.PosIndex', '');
        if mActualUnit = '' then
          RaiseException('Jednotka ' + mUnitCode + ' na kartě ' + mCatalogRef + ' nebyla nalezena.');
        mUnitCode := mActualUnit;
      end;
      if mUnitCode <> '' then
        mRow.SetFieldValueAsString('QUnit', mUnitCode);
      mRow.SetFieldValueAsFloat('UnitQuantity', XmlNumber(ARowNode, 'mnozMj'));
      mPrice := XmlNumber(ARowNode, 'cenaMj');
      if XmlText(ARowNode, 'typCenyDphK') = 'typCeny.sDph' then
        mPrice := mPrice / (1 + mVATRate / 100);
      mRow.SetFieldValueAsFloat('RowDiscount', XmlNumber(ARowNode, 'slevaPol'));
      mRow.SetFieldValueAsFloat('UnitPrice', mPrice);
    end;
  end;

  // Delší text pokračuje na samostatném řádku, protože Text má v ABRA limit 160 znaků.
  while Length(mText) > 160 do begin
    mText := Copy(mText, 161, Length(mText));
    mRow := ARows.AddNewObject;
    mRow.Prefill;
    mRow.SetFieldValueAsInteger('RowType', 0);
    mRow.SetFieldValueAsInteger('PosIndex', ARows.Count - 1);
    mRow.SetFieldValueAsString('Division_ID', ADivisionID);
    if not NxIsEmptyOID(ABusOrderID) then
      mRow.SetFieldValueAsString('BusOrder_ID', ABusOrderID);
    mRow.SetFieldValueAsString('Text', LeftStr(mText, 160));
  end;
end;

function ImportOrder(AOS: TNxCustomObjectSpace; AOrderNode: Variant): Boolean;
var
  mOrder, mExternalIDRow: TNxCustomBusinessObject;
  mRows, mExternalIDs: TNxCustomBusinessMonikerCollection;
  mItems, mItem: Variant;
  mFlexiID, mOrderCode, mDocDate, mPeriodCode, mPeriodID, mExternalNumber: string;
  mDivisionID, mBusOrderID, mDeadline, mCurrencyCode, mCurrencyID, mVATCountryID: string;
  mRate, mRefRate: Extended;
  i, mItemCount: Integer;
begin
  Result := False;
  if XmlText(AOrderNode, 'storno') = 'true' then
    Exit;
  mFlexiID := Trim(XmlText(AOrderNode, 'id'));
  if mFlexiID = '' then
    RaiseException('Chybí externí ID objednávky.');
  if not NxIsEmptyOID(AOS.SQLSelectFirstAsString(
    'select Parent_ID from ReceivedOrderEIDS where ExternalID = ' + QuotedStr(mFlexiID), '')) then
    Exit;

  mItems := AOrderNode.selectNodes('polozkyObchDokladu/objednavka-prijata-polozka[not(stornoPol = "true")]');
  mItemCount := mItems.length;
  if mItemCount = 0 then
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
  mVATCountryID := ResolveCode(AOS, 'Countries', XmlText(AOrderNode, 'statDph'), 'Kód země DPH');
  mDeadline := XmlText(AOrderNode, 'datTermin');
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
    end else if mOrder.GetFieldValueAsBoolean('VATDocument') then
      mVATCountryID := mOrder.GetFieldValueAsString('VATCountry_ID');
    mOrder.SetFieldValueAsFloat('DocumentDiscount', XmlNumber(AOrderNode, 'slevaDokl'));

    mExternalIDs := mOrder.GetLoadedCollectionMonikerForFieldCode(mOrder.GetFieldCode('ExternalIDs'));
    mExternalIDRow := mExternalIDs.AddNewObject;
    mExternalIDRow.Prefill;
    mExternalIDRow.SetFieldValueAsString('ExternalID', mFlexiID);

    mRows := mOrder.GetLoadedCollectionMonikerForFieldCode(mOrder.GetFieldCode('Rows'));
    for i := 0 to mItemCount - 1 do begin
      mItem := mItems.item(i);
      try
        AddOrderRow(AOS, mRows, mItem, mDivisionID, mBusOrderID, mDeadline, mCurrencyCode, mVATCountryID);
      except
        RaiseException('Řádek ' + XmlText(mItem, 'cisRad') + ' – ' + ExceptionMessage);
      end;
    end;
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
  mErrors, mSummary: string;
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
    WaitWin.StartProgress('Importuji přijaté objednávky…', '', mCount);
    try
      for i := 0 to mCount - 1 do begin
        mOrderNode := mOrders.item(i);
        try
          if ImportOrder(mOS, mOrderNode) then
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
