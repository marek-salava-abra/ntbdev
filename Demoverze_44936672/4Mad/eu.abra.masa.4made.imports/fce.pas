const
  cImportStoreID = '1000000101';
  cDefaultDivisionID = '1000000101';

function ParseISODate(const ADateStr: string): TDateTime;
var
  y, m, d: Word;
begin
  y := StrToInt(Copy(ADateStr, 1, 4));
  m := StrToInt(Copy(ADateStr, 6, 2));
  d := StrToInt(Copy(ADateStr, 9, 2));
  Result := EncodeDate(y, m, d);
end;

function StripOnlyNumbers(s:string):string;
var
  i,j:Integer;
begin
  for i:=1 to Length(s) do begin
    if (s[i] in ['0','1','2','3','4','5','6','7','8','9']) then
    begin
     result:= result + s[i];
    end;
  end;
end;

function GetBusOrderState(var aOS:TNxCustomObjectSpace;var aCode, aName:string):string;
var
 mBO:TNxCustomBusinessObject;
 mID:String;
begin
 Result:='';
 if not(NxIsBlank(aCode)) then begin
   mID:=aOS.SQLSelectFirstAsString('Select id from ET$BusOrderStates where code='+QuotedStr(aCode),'');
   if NxIsEmptyOID(mID) then begin
     mBO:=aos.CreateObject(Class_DefBO_BusOrderState);
     mBO.new;
     mBO.SetFieldValueAsString('Code', aCode);
     mBO.SetFieldValueAsString('Name', aName);
     mBo.Save;
     Result:=mBO.OID;
     mBO.free;
   end else begin
     Result:=mID;
   end;
 end;
end;

function GetBusOrderType(var aOS:TNxCustomObjectSpace;var aCode, aName:string):string;
var
 mBO:TNxCustomBusinessObject;
 mID:String;
begin
 Result:='';
 if not(NxIsBlank(aCode)) then begin
   mID:=aOS.SQLSelectFirstAsString('Select id from ET$BusOrderTypes where code='+QuotedStr(aCode),'');
   if NxIsEmptyOID(mID) then begin
     mBO:=aos.CreateObject(Class_DefBO_BusOrderType);
     mBO.new;
     mBO.SetFieldValueAsString('Code', aCode);
     mBO.SetFieldValueAsString('Name', aName);
     mBo.Save;
     Result:=mBO.OID;
     mBO.free;
   end else begin
     Result:=mID;
   end;
 end;
end;

function GetOrCreateFirm(var AOS:TNxCustomObjectSpace;var aFirmaName, aFirmaICO, aFirmaDIC, aFirmaStreet, aFirmaCity, aFirmaPostcode, aFirmCountry, aFirmCountryName:string):string;
var
 mBO:TNxCustomBusinessObject;
 mID:string;
 mMaxcode:string;
begin
 Result:='AAA1000000';
 mID:='';
 if not(NxIsBlank(aFirmaICO)) then mID:=aos.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and OrgIdentNumber='+QuotedStr(aFirmaICO),'');

 if NxIsEmptyOID(mID) and not(NxIsBlank(aFirmaName)) then
  mID:=aos.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and Name='+QuotedStr(aFirmaName),'');
 if NxIsEmptyOID(mID) then begin
    mMaxcode:=GetMaxCode(AOS);
    mBO:=AOS.CreateObject(Class_Firm);
    mBO.New;
    mBO.Prefill;
    mBO.SetFieldValueAsString('Code',mMaxcode);
    mBO.SetFieldValueAsString('Name', aFirmaName);
    mBO.SetFieldValueAsString('OrgIdentNumber', aFirmaICO);
    mBO.SetFieldValueAsString('VATIdentNumber', aFirmaDIC);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.Street', aFirmaStreet);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.City', aFirmaCity);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode', aFirmaPostCode);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.Country', aFirmCountryName);
    mBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode', aFirmCountry);
    mBO.Save;
    Result:=mbo.OID;
    mbo.free;
 end else begin
  Result:=mID;
 end;
end;

Function CheckOrCreatePayment(var aOS:TNxCustomObjectSpace;var mBO:TNxCustomBusinessObject; var mDatUhrady:string;var mjuhSum, mjuhSumMen:Extended; var mDivision_ID:string):boolean;
var
 mPayment_ID, mDocQueue_ID:string;
 mPaymentBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
 mDocQueue_ID:='C300000101';
 mPayment_ID:=aos.SQLSelectFirstAsString('Select id from OtherExpenses where pdocumenttype=''04'' and pdocument_id='+QuotedStr(mBO.OID)+'and docqueue_id='+QuotedStr(mDocQueue_ID),'');
 if NxIsEmptyOID(mPayment_ID) then begin
    mPaymentBO:=aOS.CreateObject(Class_OtherExpense);
    mPaymentBO.new;
    mPaymentBO.prefill;
    mPaymentBO.SetFieldValueAsString('DocQueue_ID', mDocQueue_ID);
    mPaymentBO.SetFieldValueAsString('Firm_ID', mBO.GetFieldValueAsString('Firm_ID'));
    mPaymentBO.SetFieldValueAsDateTime('DocDate$Date',ParseISODate(mDatUhrady));
    mPaymentBO.SetFieldValueAsString('Period_ID',GetPeriod(aos,AnsiLeftStr(mDatUhrady,4)));
    mPaymentBO.SetFieldValueAsBoolean('VATDocument',false);
    mPaymentBO.SetFieldValueAsString('PDocumentType','04');
    mPaymentBO.SetFieldValueAsString('PDocument_ID',mBO.OID);
    mPaymentBO.SetFieldValueAsString('Currency_ID', mbo.GetFieldValueAsString('Currency_ID'));
    mPaymentBO.SetFieldValueAsFloat('CurrRate', mBO.GetFieldValueAsFloat('CurrRate'));
    mPaymentBO.SetFieldValueAsFloat('RefCurrRate', mBO.GetFieldValueAsFloat('RefCurrRate'));
    mRows:=mPaymentBO.GetCollectionMonikerForFieldCode(mPaymentBO.GetFieldCode('Rows'));
     mRowBO:=mRows.AddNewObject;
     mRowBO.Prefill;
     mRowBO.SetFieldValueAsString('Text','Zaplacení '+mbo.DisplayName);
     if mbo.GetFieldValueAsString('Currency_ID')='0000CZK000' then
     mRowBO.SetFieldValueAsFloat('TAmount',mjuhSum) else
     mRowBO.SetFieldValueAsFloat('TAmount',mjuhSumMen);
     mRowBO.SetFieldValueAsString('Division_ID',mDivision_ID);
    mPaymentBO.save;
    mPaymentBO.free;
 end;
end;

Function GetPeriod(var aOS:TNxCustomObjectSpace;var aCode:string):string;
begin
  Result:=aOS.SQLSelectFirstAsString('Select id from periods where code='+QuotedStr(aCode),'');
end;

Function GetMaxCode(var AOS:TNxCustomObjectSpace):String;
var
 mCode:string;
begin
 mCode:=AOS.SQLSelectFirstAsString('Select max(code) from firms where hidden=''N'' and firm_id is null and CHAR_LENGTH(code) = 5 AND code SIMILAR TO ''[0-9]{5}'' ','');
 if NxIsNumeric(mCode) then begin
   mCode:= AnsiRightStr('00000'+IntToStr(StrToInt(mCode)+1),5);
   Result:=mcode;
 end;
end;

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
  ARowNode: Variant; ADivisionID, ABusOrderID, ADeadline, ACurrencyCode, AVATCountryID: string;
  AAllowMissingCard: Boolean = False);
var
  mRow: TNxCustomBusinessObject;
  mRowType: Integer;
  mFlexiType, mCatalogRef, mCardCode, mStoreCardID, mRef, mUnitCode, mActualUnit: string;
  mText, mDate, mVATRateID: string;
  mVATRate, mPrice: Extended;
begin
  mFlexiType := XmlText(ARowNode, 'typPolozkyK');
  mCatalogRef := Trim(XmlText(ARowNode, 'cenik'));
  mText := XmlText(ARowNode, 'nazev');
  if (mCatalogRef <> '') or (mFlexiType = 'typPolozky.katalog') then begin
    mStoreCardID := '';
    if LeftStr(mCatalogRef, 5) = 'code:' then begin
      mCardCode := FlexiCode(mCatalogRef);
      mStoreCardID := FindActiveCode(AOS, 'StoreCards', mCardCode);
      if NxIsEmptyOID(mStoreCardID) and (mCardCode <> Trim(mCardCode)) then
        mStoreCardID := FindActiveCode(AOS, 'StoreCards', Trim(mCardCode));
    end else if mCatalogRef <> '' then
      mStoreCardID := AOS.SQLSelectFirstAsString(
        'select SC.ID from StoreCards SC join StoreCardEIDS E on E.Parent_ID = SC.ID' +
        ' where SC.Hidden = ''N'' and E.ExternalID = ' + QuotedStr(mCatalogRef), '');

    if not NxIsEmptyOID(mStoreCardID) then
      mRowType := 3
    else if AAllowMissingCard then begin
      mRowType := 2;
      if mCatalogRef <> '' then
        mText := Trim(Trim(FlexiCode(mCatalogRef)) + ' ' + mText);
    end else begin
      if mCatalogRef = '' then
        RaiseException('Chybí odkaz na ceníkovou položku.');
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

  mRow := ARows.AddNewObject;
  mRow.Prefill;
  mRow.SetFieldValueAsInteger('RowType', mRowType);
  mRow.SetFieldValueAsInteger('PosIndex', ARows.Count - 1);
  if mRowType = 3 then begin
    mRow.SetFieldValueAsString('Store_ID', cImportStoreID);
    mRow.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
  end;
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
  mRow.SetFieldValueAsString('Division_ID', ADivisionID);

  // Delší text pokračuje na samostatném řádku, protože Text má v ABRA limit 160 znaků.
  while Length(mText) > 160 do begin
    mText := Copy(mText, 161, Length(mText));
    mRow := ARows.AddNewObject;
    mRow.Prefill;
    mRow.SetFieldValueAsInteger('RowType', 0);
    mRow.SetFieldValueAsInteger('PosIndex', ARows.Count - 1);
    if not NxIsEmptyOID(ABusOrderID) then
      mRow.SetFieldValueAsString('BusOrder_ID', ABusOrderID);
    mRow.SetFieldValueAsString('Text', LeftStr(mText, 160));
    mRow.SetFieldValueAsString('Division_ID', ADivisionID);
  end;
end;

begin
end.
