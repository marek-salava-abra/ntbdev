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

// Obnova databáze 4Made mění UUID. Číslo je stabilní v rámci jedné evidence.
function NormalizeFlexiID(AExternalID: string): string;
var
  mUUID, mNumber, mChar: string;
  i: Integer;
begin
  Result := Trim(AExternalID);
  if Result = '' then
    RaiseException('Chybí externí ID.');

  if LeftStr(Result, 3) = 'ws:' then begin
    mUUID := LowerCase(Copy(Result, 4, 36));
    if (Length(mUUID) <> 36) or (Copy(Result, 40, 1) <> ':') then
      RaiseException('Neplatné UUID v ' + Result);
    for i := 1 to 36 do begin
      mChar := Copy(mUUID, i, 1);
      if (i = 9) or (i = 14) or (i = 19) or (i = 24) then begin
        if mChar <> '-' then
          RaiseException('Neplatné UUID v ' + Result);
      end else if Pos(mChar, '0123456789abcdef') = 0 then
        RaiseException('Neplatné UUID v ' + Result);
    end;
    mNumber := Copy(Result, 41, Length(Result));
  end else if LeftStr(Result, 6) = 'Flexi:' then
    mNumber := Copy(Result, 7, Length(Result))
  else
    Exit;

  if mNumber = '' then
    RaiseException('Chybí číslo záznamu v ' + Result);
  for i := 1 to Length(mNumber) do
    if Pos(Copy(mNumber, i, 1), '0123456789') = 0 then
      RaiseException('Neplatné číslo záznamu v ' + Result);
  Result := 'Flexi:' + mNumber;
end;

function FindFlexiID(AOS: TNxCustomObjectSpace; ATable, AExternalID: string): string;
var
  mID, mCondition, mSQL: string;
begin
  mID := NormalizeFlexiID(AExternalID);
  mCondition := 'E.ExternalID = ' + QuotedStr(mID);
  // Starší importy mají celé ws:UUID:číslo. Podtržítka zastupují jednotlivé znaky UUID.
  if LeftStr(mID, 6) = 'Flexi:' then
    mCondition := mCondition + ' or E.ExternalID like ' +
      QuotedStr('ws:________-____-____-____-____________:' + Copy(mID, 7, Length(mID)));

  // Více ID smí odkazovat jen na jeden objekt.
  mSQL := 'select case when count(distinct E.Parent_ID) > 1 then ''CONFLICT'' ' +
          'else min(E.Parent_ID) end from ' + ATable + ' E';
  if ATable = 'FirmEIDS' then
    mSQL := mSQL + ' join Firms F on F.ID = E.Parent_ID and F.Hidden = ''N'' and F.Firm_ID is null'
  else if ATable = 'StoreCardEIDS' then
    mSQL := mSQL + ' join StoreCards S on S.ID = E.Parent_ID and S.Hidden = ''N'''
  else if ATable = 'BusOrderEIDS' then
    mSQL := mSQL + ' join BusOrders B on B.ID = E.Parent_ID and B.Hidden = ''N''';
  Result := Trim(AOS.SQLSelectFirstAsString(mSQL + ' where (' + mCondition + ')', ''));
  if Result = 'CONFLICT' then
    RaiseException('Externí ID odpovídá více záznamům v ' + ATable + ': ' + AExternalID);
end;

function FindFlexiFirm(AOS: TNxCustomObjectSpace; AReference: string): string;
begin
  AReference := Trim(AReference);
  if (LeftStr(AReference, 3) = 'ws:') or (LeftStr(AReference, 4) = 'key:') or
     (LeftStr(AReference, 6) = 'Flexi:') then
    Result := FindFlexiID(AOS, 'FirmEIDS', AReference)
  else
    Result := FindActiveCode(AOS, 'Firms', FlexiCode(AReference));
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
  Result := FindFlexiFirm(AOS, XmlText(AOrderNode, 'firma'));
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

procedure AddExternalID(ABO: TNxCustomBusinessObject; AExternalID: string);
var
  mIDs: TNxCustomBusinessMonikerCollection;
  mID: TNxCustomBusinessObject;
begin
  mIDs := ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('ExternalIDs'));
  mID := mIDs.AddNewObject;
  mID.Prefill;
  mID.SetFieldValueAsString('ExternalID', NormalizeFlexiID(AExternalID));
end;

// Index v seznamu odpovídá pozici ve stávající kolekci Rows, včetně ručních řádků.
function OrderRowID(ARow: TNxCustomBusinessObject): string;
var
  mIDs: TNxCustomBusinessMonikerCollection;
  mID: string;
  i: Integer;
begin
  Result := '';
  mIDs := ARow.GetLoadedCollectionMonikerForFieldCode(ARow.GetFieldCode('ExternalIDs'));
  for i := 0 to mIDs.Count - 1 do begin
    mID := Trim(mIDs.BusinessObject[i].GetFieldValueAsString('ExternalID'));
    if (LeftStr(mID, 6) = 'Flexi:') or (LeftStr(mID, 10) = 'FlexiText:') or
       (LeftStr(mID, 3) = 'ws:') or (LeftStr(mID, 4) = 'key:') then begin
      mID := NormalizeFlexiID(mID);
      if (Result <> '') and (Result <> mID) then
        RaiseException('Řádek má více různých ID Flexi: ' + Result + ', ' + mID);
      Result := mID;
    end;
  end;
end;

procedure WarnOrderRow(AID, AReason: string; var AWarnings: string);
begin
  AWarnings := AWarnings + NxCrLf + '  ' + AID + ' – ' + AReason;
end;

function OrderRowUnit(AOS: TNxCustomObjectSpace; ARowNode: Variant; ARowType: Integer;
  AStoreCardID, ACatalogRef: string): string;
var
  mActualUnit: string;
begin
  Result := FlexiCode(XmlText(ARowNode, 'mj'));
  if (ARowType = 3) and (Result <> '') then begin
    mActualUnit := AOS.SQLSelectFirstAsString(
      'select Code from StoreUnits where Parent_ID = ' + QuotedStr(AStoreCardID) +
      ' and upper(Code) = upper(' + QuotedStr(Result) + ')', '');
    // Flexi střídá KS a PCS pro tutéž jednotku. Přednost má přesná jednotka karty.
    if (mActualUnit = '') and (SameText(Result, 'ks') or SameText(Result, 'pcs')) then
      mActualUnit := AOS.SQLSelectFirstAsString(
        'select U.Code from StoreUnits U join StoreCards SC on SC.ID = U.Parent_ID' +
        ' where SC.ID = ' + QuotedStr(AStoreCardID) +
        ' and upper(U.Code) in (''KS'', ''PCS'')' +
        ' order by case when U.Code = SC.MainUnitCode then 0 else 1 end, U.PosIndex', '');
    if mActualUnit = '' then
      RaiseException('Jednotka ' + Result + ' na kartě ' + ACatalogRef + ' nebyla nalezena.');
    Result := mActualUnit;
  end;
end;

function OrderRowNumber(ARowNode: Variant; AField: string): Extended;
var
  mValue: string;
begin
  // Chybějící údaj v doplňkovém exportu nesmí přepsat cenu nebo množství nulou.
  mValue := Trim(XmlText(ARowNode, AField));
  if mValue = '' then
    RaiseException('V XML chybí hodnota ' + AField + '.');
  Result := NxIBStrToFloat(mValue);
end;

function SyncOrderItem(AOS: TNxCustomObjectSpace; ARows: TNxCustomBusinessMonikerCollection;
  ARowNode: Variant; ADivisionID, ABusOrderID, ADeadline, ACurrencyCode, AVATCountryID: string;
  AAllowMissingCard, AClosed: Boolean; AExisting, ASeen: TStringList; var AWarnings: string): Boolean;
var
  mRow: TNxCustomBusinessObject;
  mRowType, mIndex, mPart: Integer;
  mID, mPartID, mPartText, mReason: string;
  mNew, mChanged, mDelivered: Boolean;
  mFlexiType, mCatalogRef, mCardCode, mStoreCardID, mRef, mUnitCode: string;
  mText, mDate, mVATRateID: string;
  mVATRate, mPrice, mQuantity, mDiscount: Extended;
begin
  Result := False;
  mID := NormalizeFlexiID(XmlText(ARowNode, 'id'));
  if (LeftStr(mID, 6) <> 'Flexi:') and (LeftStr(mID, 4) <> 'key:') then
    RaiseException('Neznámý formát ID řádku ' + mID);
  mStoreCardID := '';
  mFlexiType := XmlText(ARowNode, 'typPolozkyK');
  mCatalogRef := Trim(XmlText(ARowNode, 'cenik'));
  mText := XmlText(ARowNode, 'nazev');
  if (mCatalogRef <> '') or (mFlexiType = 'typPolozky.katalog') then begin
    if LeftStr(mCatalogRef, 5) = 'code:' then begin
      mCardCode := FlexiCode(mCatalogRef);
      mStoreCardID := FindActiveCode(AOS, 'StoreCards', mCardCode);
      if NxIsEmptyOID(mStoreCardID) and (mCardCode <> Trim(mCardCode)) then
        mStoreCardID := FindActiveCode(AOS, 'StoreCards', Trim(mCardCode));
    end else if mCatalogRef <> '' then
      mStoreCardID := FindFlexiID(AOS, 'StoreCardEIDS', mCatalogRef);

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

  mDate := '';
  mVATRateID := '';
  mUnitCode := '';
  mPrice := 0;
  mQuantity := 0;
  mDiscount := 0;
  if mRowType <> 0 then begin
    mDate := XmlText(ARowNode, 'datTermin');
    if Trim(mDate) = '' then
      mDate := ADeadline;

    mVATRate := XmlNumber(ARowNode, 'szbDph');
    if not NxIsEmptyOID(AVATCountryID) then begin
      mVATRateID := AOS.SQLSelectFirstAsString(
        'select ID from VATRates where Country_ID = ' + QuotedStr(AVATCountryID) +
        ' and Tariff = ' + NxFloatToIBStr(mVATRate) +
        ' order by case when Hidden = ''N'' then 0 else 1 end, ID', '');
      if NxIsEmptyOID(mVATRateID) then
        RaiseException('Sazba DPH ' + NxFloatToIBStr(mVATRate) + ' % nebyla nalezena.');
    end;

    if mRowType = 1 then begin
      if (ACurrencyCode = '') or (ACurrencyCode = 'CZK') then
        mPrice := OrderRowNumber(ARowNode, 'sumZkl')
      else
        mPrice := OrderRowNumber(ARowNode, 'sumZklMen');
    end else begin
      mUnitCode := OrderRowUnit(AOS, ARowNode, mRowType, mStoreCardID, mCatalogRef);
      mQuantity := OrderRowNumber(ARowNode, 'mnozMj');
      mPrice := OrderRowNumber(ARowNode, 'cenaMj');
      if XmlText(ARowNode, 'typCenyDphK') = 'typCeny.sDph' then
        mPrice := mPrice / (1 + mVATRate / 100);
      mDiscount := XmlNumber(ARowNode, 'slevaPol');
    end;
  end;

  // ABRA ukládá nejvýše 160 znaků na řádek. Pokračování patří ke stejnému zdrojovému ID.
  mPart := 0;
  mDelivered := False;
  repeat
    mPart := mPart + 1;
    if mPart = 1 then
      mPartID := mID
    else begin
      mPartID := 'FlexiText:' + mID + ':' + IntToStr(mPart);
      mRowType := 0;
    end;
    mPartText := LeftStr(mText, 160);
    mText := Copy(mText, 161, Length(mText));
    if ASeen.IndexOf(mPartID) >= 0 then
      RaiseException('Duplicitní ID v XML: ' + mPartID);
    ASeen.Add(mPartID);
    mIndex := AExisting.IndexOf(mPartID);
    mNew := mIndex < 0;
    mChanged := mNew;
    mReason := '';
    if not mNew then begin
      mRow := ARows.BusinessObject[mIndex];
      if Abs(mRow.GetFieldValueAsFloat('DeliveredQuantity')) > 0 then
        mDelivered := True;
      if mRow.GetFieldValueAsInteger('RowType') <> mRowType then
        mReason := 'změna typu řádku'
      else if (mRowType = 3) and (mRow.GetFieldValueAsString('StoreCard_ID') <> mStoreCardID) then
        mReason := 'změna skladové karty'
      else if (mRowType >= 2) and (mUnitCode <> '') and
              not SameText(Trim(mRow.GetFieldValueAsString('QUnit')), mUnitCode) then
        mReason := 'změna jednotky';
      if mReason <> '' then begin
        WarnOrderRow(mPartID, mReason, AWarnings);
        Exit;
      end;

      if (mPartText <> '') or (mRowType <> 3) then
        mChanged := Trim(mRow.GetFieldValueAsString('Text')) <> Trim(mPartText);
      if mRowType <> 0 then begin
        if Trim(mDate) <> '' then
          if mRow.GetFieldValueAsDateTime('DeliveryDate$DATE') <> ParseISODate(mDate) then
            mChanged := True;
        if not NxIsEmptyOID(mVATRateID) and (mRow.GetFieldValueAsString('VATRate_ID') <> mVATRateID) then
          mChanged := True;
        if mRowType = 1 then begin
          if Abs(mRow.GetFieldValueAsFloat('TotalPrice') - mPrice) > 0.000005 then
            mChanged := True;
        end else if (Abs(mRow.GetFieldValueAsFloat('UnitQuantity') - mQuantity) > 0.0000005) or
                    (Abs(mRow.GetFieldValueAsFloat('UnitPrice') - mPrice) > 0.000005) or
                    (Abs(mRow.GetFieldValueAsFloat('RowDiscount') - mDiscount) > 0.005) then
          mChanged := True;
      end;
    end;

    if mChanged then begin
      if AClosed then
        WarnOrderRow(mPartID, 'uzavřená objednávka', AWarnings)
      else if mDelivered then
        WarnOrderRow(mPartID, 'řádek už byl čerpán v ABRA', AWarnings)
      else begin
        if mNew then begin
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
          AddExternalID(mRow, mPartID);
        end;
        if (mPartText <> '') or (mRowType <> 3) then
          mRow.SetFieldValueAsString('Text', mPartText);
        if mRowType <> 0 then begin
          if mNew then begin
            mRow.SetFieldValueAsBoolean('DealerDiscountExcluded', True);
            mRow.SetFieldValueAsBoolean('QuantityDiscountExcluded', True);
          end;
          if Trim(mDate) <> '' then
            mRow.SetFieldValueAsDateTime('DeliveryDate$DATE', ParseISODate(mDate));
          if not NxIsEmptyOID(mVATRateID) then
            mRow.SetFieldValueAsString('VATRate_ID', mVATRateID);
          if mRowType = 1 then
            mRow.SetFieldValueAsFloat('TotalPrice', mPrice)
          else begin
            if mNew and (mUnitCode <> '') then
              mRow.SetFieldValueAsString('QUnit', mUnitCode);
            mRow.SetFieldValueAsFloat('UnitQuantity', mQuantity);
            mRow.SetFieldValueAsFloat('RowDiscount', mDiscount);
            mRow.SetFieldValueAsFloat('UnitPrice', mPrice);
          end;
        end;
        if mNew then
          mRow.SetFieldValueAsString('Division_ID', ADivisionID);
        Result := True;
      end;
    end;
  until mText = '';
end;

function SyncOrderRows(AOS: TNxCustomObjectSpace; AOrder: TNxCustomBusinessObject;
  AOrderNode, AItems: Variant; AIssued, ANew: Boolean; var AWarnings: string): Boolean;
var
  mRows: TNxCustomBusinessMonikerCollection;
  mExisting, mSeen: TStringList;
  mItem: Variant;
  mDivisionID, mBusOrderID, mDeadline, mCurrencyCode, mVATCountryID, mID, mWarnings: string;
  mClosed: Boolean;
  i: Integer;
begin
  Result := False;
  mWarnings := '';
  mClosed := not ANew and AOrder.GetFieldValueAsBoolean('Closed');
  mCurrencyCode := FlexiCode(XmlText(AOrderNode, 'mena'));
  if not ANew then begin
    if AOrder.GetFieldValueAsBoolean('PricesWithVAT') then
      RaiseException('Objednávka má ceny s DPH. Řádky nebyly změněny.');
    if (mCurrencyCode = '') or not SameText(mCurrencyCode, Trim(AOrder.GetFieldValueAsString('Currency_ID.Code'))) then
      RaiseException('Měna objednávky neodpovídá XML.');
  end;
  mDivisionID := FindActiveCode(AOS, 'Divisions', FlexiCode(XmlText(AOrderNode, 'stredisko')));
  mBusOrderID := ResolveCode(AOS, 'BusOrders', XmlText(AOrderNode, 'zakazka'), 'Kód zakázky');
  mDeadline := XmlText(AOrderNode, 'datTermin');
  mVATCountryID := '';
  if AOrder.GetFieldValueAsBoolean('VATDocument') then
    mVATCountryID := AOrder.GetFieldValueAsString('VATCountry_ID');

  mRows := AOrder.GetLoadedCollectionMonikerForFieldCode(AOrder.GetFieldCode('Rows'));
  mExisting := TStringList.Create;
  mSeen := TStringList.Create;
  try
    for i := 0 to mRows.Count - 1 do begin
      mID := OrderRowID(mRows.BusinessObject[i]);
      if (mID <> '') and (mExisting.IndexOf(mID) >= 0) then
        RaiseException('Duplicitní ID řádku v ABRA: ' + mID);
      mExisting.Add(mID);
    end;

    for i := 0 to AItems.length - 1 do begin
      mItem := AItems.item(i);
      try
        if SyncOrderItem(AOS, mRows, mItem, mDivisionID, mBusOrderID, mDeadline,
          mCurrencyCode, mVATCountryID, AIssued, mClosed, mExisting, mSeen, mWarnings) then
          Result := True;
      except
        RaiseException('Řádek ' + XmlText(mItem, 'cisRad') + ' – ' + ExceptionMessage);
      end;
    end;
    for i := 0 to mExisting.Count - 1 do begin
      mID := mExisting[i];
      if (mID <> '') and (mSeen.IndexOf(mID) < 0) then
        WarnOrderRow(mID, 'chybí v XML nebo je stornován, ponechán v ABRA', mWarnings);
    end;
    if mWarnings <> '' then
      AWarnings := AWarnings + NxCrLf + XmlText(AOrderNode, 'kod') + mWarnings;
  finally
    mSeen.Free;
    mExisting.Free;
  end;
end;

begin
end.
