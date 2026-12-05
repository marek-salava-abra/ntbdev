(*const
  cXavierSheet = 'Úprava (2)';
  cFirstDataRow = 3;
  cPriceListID = '1000000101';
  cFirmTypeID = '3T00000101';
  cFirmTypeClass = 'Z2XYPI1UDPR4BEFLEGL0E4ZLL4';
  cBankAccountID = '3D00000101';
  cCurrencyCode = 'EUR';
  cParentCaseCodeColumn = 392; // OB
  cLastOPNumber = 9999;
  cMaxConsecutiveErrors = 5;

function XavierCell(const AData: Variant; ARow, AColumn: Integer): String;
begin
  Result := Trim(VarToStr(AData[ARow, AColumn]));
end;

function XavierReadRow(const ASheet: Variant; ARow: Integer): Variant;
var
  mRow: String;
  mRange: Variant;
begin
  mRow := IntToStr(ARow);
  mRange := ASheet.Range['A' + mRow + ':OB' + mRow];
  Result := mRange.Value2;
end;

function XavierOfficeStart(AOffice: Integer): Integer;
begin
  case AOffice of
    1: Result := 65;  // BM
    2: Result := 97;  // CS
    3: Result := 158; // FB
    4: Result := 205; // GW
    5: Result := 237; // IC
    6: Result := 269; // JI
    7: Result := 301; // KO
    8: Result := 333; // LU
    9: Result := 365; // NA
  end;
end;

procedure XavierCheckLayout(const AData: Variant);
var
  i: Integer;
begin
  if (XavierCell(AData, 2, 2) <> 'Token') or
     (XavierCell(AData, 2, 5) <> 'CreatedAt') or
     (XavierCell(AData, 2, 7) <> 'Name') or
     (XavierCell(AData, 2, 57) <> 'DefaultPricelistToken') or
     (XavierCell(AData, 2, 58) <> 'User') or
     (XavierCell(AData, 2, cParentCaseCodeColumn) <> 'ParentBusTransactionCode') or
     (XavierCell(AData, 1, 384) <> 'Další údaje/Splatnost') or
     (XavierCell(AData, 1, 385) <> 'Další údaje/Měna') then
    RaiseException('Nesouhlasí záhlaví importu na listu ' + cXavierSheet + '.');
  for i := 1 to 9 do
    if XavierCell(AData, 2, XavierOfficeStart(i)) <> 'Address_' + IntToStr(i) + '_Name' then
      RaiseException('Nesouhlasí umístění bloku provozovny ' + IntToStr(i) + '.');
end;

function XavierOfficeColumns(const AHeaders: Variant): String;
var
  i: Integer;
  mMark: String;
begin
  Result := '';
  for i := 1 to 385 do
  begin
    mMark := UpperCase(XavierCell(AHeaders, 1, i));
    if (mMark <> '') and (mMark <> 'X') and (Copy(mMark, 1, 2) <> 'X ') then
      Result := Result + '1'
    else
      Result := Result + '0';
  end;
end;

function XavierOfficeCell(const AData: Variant; const AColumns: String; AColumn: Integer): String;
begin
  Result := '';
  if Copy(AColumns, AColumn, 1) = '1' then
    Result := XavierCell(AData, 1, AColumn);
end;

procedure XavierInitCountries(ACodes: TStringList);
begin
  ACodes.Values['Alemania'] := 'DE';
  ACodes.Values['Andorra'] := 'AD';
  ACodes.Values['Argelia'] := 'DZ';
  ACodes.Values['Argentina'] := 'AR';
  ACodes.Values['Australia'] := 'AU';
  ACodes.Values['Austria'] := 'AT';
  ACodes.Values['Bélgica'] := 'BE';
  ACodes.Values['Bosnia y Herzegovina'] := 'BA';
  ACodes.Values['Brasil'] := 'BR';
  ACodes.Values['Canadá'] := 'CA';
  ACodes.Values['China'] := 'CN';
  ACodes.Values['Chipre'] := 'CY';
  ACodes.Values['Colombia'] := 'CO';
  ACodes.Values['Costa de Marfil'] := 'CI';
  ACodes.Values['Croacia'] := 'HR';
  ACodes.Values['Dinamarca'] := 'DK';
  ACodes.Values['Egipto'] := 'EG';
  ACodes.Values['El Salvador'] := 'SV';
  ACodes.Values['Eslovaquia'] := 'SK';
  ACodes.Values['Eslovenia'] := 'SI';
  ACodes.Values['España'] := 'ES';
  ACodes.Values['Estados Unidos'] := 'US';
  ACodes.Values['Estonia'] := 'EE';
  ACodes.Values['Finlandia'] := 'FI';
  ACodes.Values['Francia'] := 'FR';
  ACodes.Values['Grecia'] := 'GR';
  ACodes.Values['Hungr'] := 'HU';
  ACodes.Values['India'] := 'IN';
  ACodes.Values['Irán'] := 'IR';
  ACodes.Values['Irlanda'] := 'IE';
  ACodes.Values['Islandia'] := 'IS';
  ACodes.Values['Israel'] := 'IL';
  ACodes.Values['Italia'] := 'IT';
  ACodes.Values['Japón'] := 'JP';
  ACodes.Values['Kenia'] := 'KE';
  ACodes.Values['Lebanon'] := 'LB';
  ACodes.Values['Letonia'] := 'LV';
  ACodes.Values['Liechtenstein'] := 'LI';
  ACodes.Values['Luxemburgo'] := 'LU';
  ACodes.Values['Marruecos'] := 'MA';
  ACodes.Values['México'] := 'MX';
  ACodes.Values['Noruega'] := 'NO';
  ACodes.Values['Nueva Zelanda'] := 'NZ';
  ACodes.Values['Paises Bajos, Holanda'] := 'NL';
  ACodes.Values['Polonia'] := 'PL';
  ACodes.Values['Portugal'] := 'PT';
  ACodes.Values['Puerto Rico'] := 'PR';
  ACodes.Values['Reino Unido'] := 'GB';
  ACodes.Values['República Checa'] := 'CZ';
  ACodes.Values['Rusia'] := 'RU';
  ACodes.Values['Senegal'] := 'SN';
  ACodes.Values['Serbia y Montenegro'] := 'RS';
  ACodes.Values['Sud África'] := 'ZA';
  ACodes.Values['Suecia'] := 'SE';
  ACodes.Values['Suiza'] := 'CH';
  ACodes.Values['Taiwán, Provincia de China'] := 'TW';
  ACodes.Values['Tunisia'] := 'TN';
  ACodes.Values['Turquía'] := 'TR';
end;

function XavierRequireOID(AOS: TNxCustomObjectSpace; const ASQL, ALabel: String;
  AParams: TNxParameters = nil): String;
var
  mIDs: TStringList;
begin
  mIDs := TStringList.Create;
  try
    AOS.SQLSelect(ASQL, mIDs, AParams);
    if mIDs.Count <> 1 then
      RaiseException(ALabel + ' – očekávám jeden záznam, nalezeno ' + IntToStr(mIDs.Count) + '.');
    Result := mIDs[0];
  finally
    mIDs.Free;
  end;
end;

function XavierPriceID(AOS: TNxCustomObjectSpace; ACache: TStringList;
  const AName: String): String;
var
  mParams: TNxParameters;
begin
  Result := ACache.Values[AName];
  if Result <> '' then
    Exit;
  mParams := TNxParameters.Create;
  try
    mParams.GetOrCreateParam(dtString, 'PriceName').AsString := AName;
    Result := XavierRequireOID(AOS,
      'SELECT ID FROM PriceDefinitions WHERE Hidden = ''N'' AND Name = :PriceName',
      'Definice ceny z BE „' + AName + '“', mParams);
    ACache.Values[AName] := Result;
  finally
    mParams.Free;
  end;
end;

function XavierMaxOPNumber(AOS: TNxCustomObjectSpace): Integer;
var
  mCodes: TStringList;
  mCode, mDigits: String;
  i, j, mNumber: Integer;
  mNumeric: Boolean;
begin
  Result := 0;
  mCodes := TStringList.Create;
  try
    AOS.SQLSelect('SELECT Code FROM Firms WHERE UPPER(Code) LIKE ''OP%''', mCodes);
    for i := 0 to mCodes.Count - 1 do
    begin
      mCode := Trim(mCodes[i]);
      mDigits := Copy(mCode, 3, Length(mCode));
      mNumeric := mDigits <> '';
      for j := 1 to Length(mDigits) do
        if Pos(Copy(mDigits, j, 1), '0123456789') = 0 then
          mNumeric := False;
      if mNumeric then
      begin
        while (Length(mDigits) > 1) and (Copy(mDigits, 1, 1) = '0') do
          Delete(mDigits, 1, 1);
        if Length(mDigits) > 4 then
        begin
          Result := cLastOPNumber;
          Exit;
        end;
        mNumber := StrToInt(mDigits);
        if mNumber > Result then
          Result := mNumber;
      end;
    end;
  finally
    mCodes.Free;
  end;
end;

function XavierFormatOP(ANumber: Integer): String;
var
  mDigits: String;
begin
  mDigits := '0000' + IntToStr(ANumber);
  Result := 'OP' + Copy(mDigits, Length(mDigits) - 3, 4);
end;

function XavierOfficeName(const AName: String): String;
begin
  // Název provozovny podléhá validátoru AMBG.
  Result := ReplaceStr(AName, Chr(13), ' ');
  Result := ReplaceStr(Result, Chr(10), ' ');
  Result := ReplaceStr(Result, Chr(9), ' ');
  Result := ReplaceStr(Result, ';', ',');
  Result := ReplaceStr(Result, Chr(34), '”');
  Result := ReplaceStr(Result, Chr(39), '’');
end;

procedure XavierFillAddress(ABO: TNxCustomBusinessObject; const APrefix,
  AStreet, ACity, APostCode, ACountry, ACode, APhone1, APhone2, AEmail,
  AGPS, ALocation: String);
var
  mStreet, mLocation: String;
  mSplit: Integer;
begin
  mStreet := AStreet;
  mLocation := ALocation;
  if Length(mStreet) > 60 then
  begin
    mSplit := 60;
    while (mSplit > 1) and (Copy(mStreet, mSplit + 1, 1) <> ' ') do
      Dec(mSplit);
    if mSplit = 1 then
      mSplit := 60;
    mLocation := Trim(mLocation + ' ' + Trim(Copy(mStreet, mSplit + 1, Length(mStreet))));
    mStreet := Trim(Copy(mStreet, 1, mSplit));
  end;
  ABO.SetFieldValueAsString(APrefix + 'Street', mStreet);
  ABO.SetFieldValueAsString(APrefix + 'City', ACity);
  if Length(APostCode) <= 10 then
    ABO.SetFieldValueAsString(APrefix + 'PostCode', APostCode)
  else
  begin
    ABO.SetFieldValueAsString(APrefix + 'PostCode', '');
    ABO.SetFieldValueAsString(APrefix + 'ZIP', APostCode);
  end;
  ABO.SetFieldValueAsString(APrefix + 'CountryCode', ACode);
  ABO.SetFieldValueAsString(APrefix + 'Country', ACountry);
  ABO.SetFieldValueAsString(APrefix + 'PhoneNumber1', APhone1);
  ABO.SetFieldValueAsString(APrefix + 'PhoneNumber2', APhone2);
  ABO.SetFieldValueAsString(APrefix + 'EMail', AEmail);
  ABO.SetFieldValueAsString(APrefix + 'GPS', AGPS);
  ABO.SetFieldValueAsString(APrefix + 'Location', mLocation);
end;

function XavierPrimaryStreet(const AData: Variant; const AColumns: String): String;
var
  mNumber: String;
begin
  Result := XavierOfficeCell(AData, AColumns, 66); // BN
  mNumber := XavierOfficeCell(AData, AColumns, 79); // CA, Address_1_Num
  if (mNumber <> '') and
     (Pos(' ' + mNumber + ' ', ' ' + Result + ' ') = 0) then
    Result := Trim(Result + ' ' + mNumber);
end;

function XavierOfficeKey(const AStreet, ACity: String): String;
var
  mStreet: String;
begin
  mStreet := AnsiLowerCase(AStreet);
  Result := IntToStr(Length(mStreet)) + ':' + mStreet + AnsiLowerCase(ACity);
end;

procedure XavierAddOffices(ABO: TNxCustomBusinessObject; const AData: Variant;
  const AColumns, AHQ, AFirmName, AHQStreet, AHQCity: String; ACountries: TStringList);
var
  mOffices: TNxCustomBusinessMonikerCollection;
  mOffice: TNxCustomBusinessObject;
  mName, mStreet, mCity, mPost, mPhone, mEmail, mCountry, mGPS, mLocation, mKey: String;
  mAddressKeys: array[0..9] of String; // sídlo a nejvýše devět bloků
  i, j, mStart, mAddressCount: Integer;
begin
  mOffices := ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('FirmOffices'));
  if mOffices.Count = 0 then
    mOffice := mOffices.AddNewObject
  else
    mOffice := mOffices.BusinessObject[0];
  mName := AHQ;
  if mName = '' then
    mName := AFirmName;
  mOffice.SetFieldValueAsString('Name', XavierOfficeName(mName));
  mOffice.SetFieldValueAsBoolean('SynchronizeAddress', True);

  mAddressKeys[0] := XavierOfficeKey(AHQStreet, AHQCity);
  mAddressCount := 1;
  for i := 1 to 9 do
  begin
    mStart := XavierOfficeStart(i);
    mName := XavierOfficeCell(AData, AColumns, mStart);
    mStreet := XavierOfficeCell(AData, AColumns, mStart + 1);
    mLocation := '';
    if i = 1 then
    begin
      mStreet := AHQStreet;
      mLocation := XavierOfficeCell(AData, AColumns, 80); // CB, Address_1_FloorLevel
    end;
    mCity := XavierOfficeCell(AData, AColumns, mStart + 2);
    mPost := XavierOfficeCell(AData, AColumns, mStart + 3);
    mPhone := XavierOfficeCell(AData, AColumns, mStart + 4);
    mEmail := XavierOfficeCell(AData, AColumns, mStart + 6);
    mCountry := XavierOfficeCell(AData, AColumns, mStart + 10);
    mGPS := XavierOfficeCell(AData, AColumns, mStart + 11);
    if mName + mStreet + mCity + mPost + mPhone + mEmail + mCountry + mGPS + mLocation = '' then
      Continue;

    mKey := XavierOfficeKey(mStreet, mCity);
    j := 0;
    while j < mAddressCount do
    begin
      if mAddressKeys[j] = mKey then
        Break;
      Inc(j);
    end;
    if j < mAddressCount then
      Continue;

    if mName = '' then
      mName := 'Provozovna ' + IntToStr(i);
    mOffice := mOffices.AddNewObject;
    mOffice.SetFieldValueAsString('Name', XavierOfficeName(mName));
    mOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
    XavierFillAddress(mOffice, 'Address_ID.', mStreet, mCity, mPost, mCountry,
      ACountries.Values[mCountry], mPhone, '', mEmail, mGPS, mLocation);
    mAddressKeys[mAddressCount] := mKey;
    Inc(mAddressCount);
  end;
end;

function XavierFirmKey(const AToken, AName: String): String;
begin
  // Jeden token může v exportu patřit více firmám.
  Result := UpperCase(Trim(AToken)) + Chr(1) + UpperCase(Trim(AName));
end;

procedure XavierLoadFirmKeys(AOS: TNxCustomObjectSpace; AKeys: TStringList);
var
  mRows: TMemoryDataSet;
  mToken: String;
begin
  mRows := TMemoryDataSet.Create(nil);
  try
    AOS.SQLSelect2('SELECT X_XavierID, Name FROM Firms WHERE Firm_ID IS NULL AND ' +
      'X_XavierID IS NOT NULL AND X_XavierID <> ' + QuotedStr(' '), mRows);
    if mRows.Active then
    begin
      mRows.First;
      while not mRows.Eof do
      begin
        mToken := Trim(mRows.FieldByName('X_XavierID').AsString);
        if mToken <> '' then
          AKeys.Add(XavierFirmKey(mToken, mRows.FieldByName('Name').AsString));
        mRows.Next;
      end;
    end;
    AKeys.Sorted := True;
  finally
    mRows.Free;
  end;
end;

function XavierCountryID(AOS: TNxCustomObjectSpace; ACache: TStringList;
  const ACode, AName: String): String;
begin
  Result := ACache.Values[ACode];
  if Result = '' then
  begin
    Result := XavierRequireOID(AOS, 'SELECT ID FROM Countries WHERE Hidden = ''N'' AND Code = ' +
      QuotedStr(ACode), 'Země DPH z BW „' + AName + '“');
    ACache.Values[ACode] := Result;
  end;
end;

function XavierTryCreatedAt(ABO: TNxCustomBusinessObject; const AData: Variant;
  ARow: Integer; ADate1904: Boolean; var AOriginalDate: TDateTime): Boolean;
begin
  Result := False;
  try
    // Value2 vrací sériové číslo Excelu. Data v tomto exportu jsou po 1. 3. 1900.
    AOriginalDate := AData[1, 5];
    if ADate1904 then
      AOriginalDate := AOriginalDate + 1462;
    if AOriginalDate > 60 then
    begin
      ABO.SetFieldValueAsDateTime('CreatedAt$DATE', AOriginalDate);
      Result := True;
    end;
  except
    OutputDebugString('Xavier, řádek ' + IntToStr(ARow) + ', datum E: ' + ExceptionMessage);
  end;
end;

function XavierFindParentCase(AOS: TNxCustomObjectSpace; const AName, ACode: String): String;
var
  mIDs: TStringList;
  mParams: TNxParameters;
  mSQL: String;
begin
  Result := '';
  mIDs := TStringList.Create;
  mParams := TNxParameters.Create;
  try
    mSQL := 'SELECT ID FROM BusTransactions WHERE Hidden = ''N'' AND ' +
      '(Parent_ID IS NULL OR Parent_ID = ''0000000000'') AND Name = :CaseName';
    mParams.GetOrCreateParam(dtString, 'CaseName').AsString := AName;
    AOS.SQLSelect(mSQL, mIDs, mParams);
    if mIDs.Count > 1 then
    begin
      mIDs.Clear;
      mParams.GetOrCreateParam(dtString, 'CaseCode').AsString := ACode;
      AOS.SQLSelect(mSQL + ' AND Code = :CaseCode', mIDs, mParams);
      if mIDs.Count <> 1 then
        RaiseException('Nadřazený obchodní případ „' + AName + '“ má v ABRA více shod.');
    end;
    if mIDs.Count = 1 then
      Result := mIDs[0];
  finally
    mParams.Free;
    mIDs.Free;
  end;
end;

function XavierCreateBusCase(AOS: TNxCustomObjectSpace; AUsedCodes: TStringList;
  const ACode, AName, AParentID, AFirmID, AOfficeID: String): String;
var
  mCase: TNxCustomBusinessObject;
begin
  if AUsedCodes.IndexOf(AnsiUpperCase(ACode)) >= 0 then
    RaiseException('Kód obchodního případu ' + ACode + ' už je v ABRA obsazený.');
  mCase := AOS.CreateObject(Class_BusTransaction);
  try
    mCase.New;
    mCase.Prefill;
    mCase.SetFieldValueAsString('Name', AName);
    if not NxIsEmptyOID(AParentID) then
    begin
      mCase.SetFieldValueAsString('Parent_ID', AParentID);
      mCase.SetFieldValueAsString('Firm_ID', AFirmID);
      mCase.SetFieldValueAsString('X_FirmOffice_ID', AOfficeID);
      if Trim(mCase.GetFieldValueAsString('X_FirmOffice_ID')) <> AOfficeID then
        RaiseException('Obchodní případ ' + ACode + ' nepřevzal provozovnu do X_FirmOffice_ID.');
    end;
    mCase.SetFieldValueAsString('Code', ACode);
    if Trim(mCase.GetFieldValueAsString('Code')) <> ACode then
      RaiseException('ABRA nepřevzala kód obchodního případu ' + ACode + '.');
    mCase.SetFieldValueAsDateTime('Date$DATE', Date);
    mCase.Save;
    Result := mCase.OID;
    if NxIsEmptyOID(Result) or (Trim(mCase.GetFieldValueAsString('Code')) <> ACode) then
      RaiseException('Obchodní případ se nepodařilo uložit pod kódem ' + ACode + '.');
  finally
    mCase.Free;
  end;
end;

function XavierCreateFirmCases(AOS: TNxCustomObjectSpace; AFirm: TNxCustomBusinessObject;
  AUsedCodes: TStringList; const AFirmCode, AParentID, ANewParentCode: String): Integer;
var
  mOffices: TNxCustomBusinessMonikerCollection;
  mOffice: TNxCustomBusinessObject;
  mCode: String;
  i: Integer;
begin
  mOffices := AFirm.GetLoadedCollectionMonikerForFieldCode(AFirm.GetFieldCode('FirmOffices'));
  Result := mOffices.Count;
  for i := 0 to mOffices.Count - 1 do
  begin
    mOffice := mOffices.BusinessObject[i];
    mCode := AFirmCode + '_' + IntToStr(i + 1);
    if AnsiUpperCase(mCode) = AnsiUpperCase(ANewParentCode) then
      RaiseException('Kód provozovny ' + mCode + ' se shoduje s kódem nadřazeného obchodního případu.');
    if NxIsEmptyOID(mOffice.OID) then
      RaiseException('Uložená provozovna pro případ ' + mCode + ' nemá ID.');
    XavierCreateBusCase(AOS, AUsedCodes, mCode, mOffice.GetFieldValueAsString('Name'),
      AParentID, AFirm.OID, mOffice.OID);
  end;
end;

procedure XavierCreateFirm(AOS: TNxCustomObjectSpace; const AData: Variant; ARow: Integer;
  const AColumns, ACode, AToken, AName, ACurrencyID: String;
  ACountries, ACountryIDs, APrices, AParentIDs, AUsedCaseCodes: TStringList;
  ADate1904, AUseCreatedAt: Boolean; var ADateStored, AParentCreated: Boolean; var AOfficeCases: Integer);
var
  mFirm: TNxCustomBusinessObject;
  mHQ, mHQStreet, mHQCity, mVAT, mVATCountry, mCountry, mCountryCode, mPrice, mDue: String;
  mParentName, mParentID, mParentCode, mNewParentCode, mError: String;
  mOriginalDate: TDateTime;
  mDateAssigned: Boolean;
  mDueDays, i: Integer;
begin
  mParentName := XavierCell(AData, 1, 58); // BF
  mParentCode := XavierCell(AData, 1, cParentCaseCodeColumn);
  if (mParentName = '') or (Length(mParentName) > 100) then
    RaiseException('Název nadřazeného obchodního případu v BF chybí nebo překračuje 100 znaků.');
  if (mParentCode = '') or (Length(mParentCode) > 20) then
    RaiseException('Kód nadřazeného obchodního případu v OB chybí nebo překračuje 20 znaků.');
  mVAT := XavierCell(AData, 1, 8); // H
  mHQ := XavierCell(AData, 1, 9); // I
  mVATCountry := XavierOfficeCell(AData, AColumns, 75); // BW
  mCountry := mVATCountry;
  if mCountry = '' then
    mCountry := XavierOfficeCell(AData, AColumns, 107); // DC, země další adresy
  mCountryCode := ACountries.Values[mCountry];
  if mCountry = '' then
  begin
    mCountryCode := UpperCase(Copy(mVAT, 1, 2));
    if mCountryCode = 'EL' then
      mCountryCode := 'GR';
    mCountry := AOS.SQLSelectFirstAsString(
      'SELECT Name FROM Countries WHERE Hidden = ''N'' AND Code = ' + QuotedStr(mCountryCode), '');
    if mCountry = '' then
      mCountryCode := '';
  end;
  mDue := XavierCell(AData, 1, 384); // NT
  mDueDays := StrToIntDef(mDue, -1);
  if (mDueDays < 0) or (mDueDays > 999) then
    RaiseException('Neplatná splatnost v NT: ' + mDue);
  if UpperCase(XavierCell(AData, 1, 385)) <> cCurrencyCode then // NU
    RaiseException('Očekávám měnu EUR ve sloupci NU.');

  mFirm := AOS.CreateObject(Class_Firm);
  try
    mFirm.New;
    mFirm.Prefill;
    mFirm.SetFieldValueAsString('Code', ACode);
    mFirm.SetFieldValueAsString('Name', AName);
    mFirm.SetFieldValueAsString('X_XavierID', AToken);
    if Trim(mFirm.GetFieldValueAsString('X_XavierID')) <> AToken then
      RaiseException('X_XavierID neuchovává plnou hodnotu ze sloupce B.');
    if mVATCountry <> '' then
      mFirm.SetFieldValueAsString('VATCountry_ID', XavierCountryID(AOS, ACountryIDs, mCountryCode, mVATCountry));
    mFirm.SetFieldValueAsString('VATIdentNumber', mVAT);
    mFirm.SetFieldValueAsString('Currency_ID', ACurrencyID);
    mFirm.SetFieldValueAsString('PriceList_ID', cPriceListID);
    mPrice := XavierCell(AData, 1, 57); // BE
    if mPrice <> '' then
      mFirm.SetFieldValueAsString('Price_ID', XavierPriceID(AOS, APrices, mPrice));
    mFirm.SetFieldValueAsString('U_Note', VarToStr(AData[1, 58])); // BF
    mFirm.SetFieldValueAsInteger('DueTerm', mDueDays);
    mFirm.SetFieldValueAsString('X_Typ', cFirmTypeID);
    mFirm.SetFieldValueAsString('BankAccount_ID', cBankAccountID);
    mHQStreet := XavierPrimaryStreet(AData, AColumns);
    mHQCity := XavierOfficeCell(AData, AColumns, 67);
    XavierFillAddress(mFirm, 'ResidenceAddress_ID.', mHQStreet,
      mHQCity, XavierOfficeCell(AData, AColumns, 68), mCountry,
      mCountryCode, XavierCell(AData, 1, 12), XavierCell(AData, 1, 13),
      XavierCell(AData, 1, 15), XavierOfficeCell(AData, AColumns, 76), mHQ);
    XavierAddOffices(mFirm, AData, AColumns, mHQ, AName, mHQStreet, mHQCity, ACountries);
    mDateAssigned := False;
    ADateStored := False;
    if AUseCreatedAt and (XavierCell(AData, 1, 5) <> '') then
      mDateAssigned := XavierTryCreatedAt(mFirm, AData, ARow, ADate1904, mOriginalDate);
    if Trim(mFirm.GetFieldValueAsString('Code')) <> ACode then
      RaiseException('ABRA nepřevzala přidělený kód ' + ACode + '.');
    AParentCreated := False;
    mNewParentCode := '';
    mParentID := AParentIDs.Values[mParentName];
    AOS.StartTransaction(taReadCommited);
    try
      mFirm.Save;
      if NxIsEmptyOID(mFirm.OID) or (Trim(mFirm.GetFieldValueAsString('Code')) <> ACode) then
        RaiseException('Firmu se nepodařilo uložit pod kódem ' + ACode + '.');
      if NxIsEmptyOID(mParentID) then
      begin
        mParentID := XavierFindParentCase(AOS, mParentName, mParentCode);
        if NxIsEmptyOID(mParentID) then
        begin
          mNewParentCode := mParentCode;
          mParentID := XavierCreateBusCase(AOS, AUsedCaseCodes, mParentCode, mParentName, '', '', '');
          AParentCreated := True;
        end;
      end;
      AOfficeCases := XavierCreateFirmCases(AOS, mFirm, AUsedCaseCodes, ACode, mParentID, mNewParentCode);
      AOS.Commit;
    except
      mError := ExceptionMessage;
      if AOS.InTransaction then
        AOS.RollBack;
      RaiseException(mError);
    end;
    AParentIDs.Values[mParentName] := mParentID;
    if AParentCreated then
      AUsedCaseCodes.Add(AnsiUpperCase(mParentCode));
    for i := 1 to AOfficeCases do
      AUsedCaseCodes.Add(AnsiUpperCase(ACode) + '_' + IntToStr(i));
    if mDateAssigned then
    begin
      try
        ADateStored := Abs(mFirm.GetFieldValueAsDateTime('CreatedAt$DATE') - mOriginalDate) < 1 / 86400;
      except
        OutputDebugString('Xavier, řádek ' + IntToStr(ARow) + ', ověření data E: ' + ExceptionMessage);
      end;
    end;
  finally
    mFirm.Free;
  end;
end;

function XavierNextOPNumber(AOS: TNxCustomObjectSpace; ALastNumber: Integer): Integer;
var
  mCode: String;
begin
  Result := ALastNumber;
  repeat
    Inc(Result);
    if Result > cLastOPNumber then
      RaiseException('Došly čtyřmístné kódy OP.');
    mCode := XavierFormatOP(Result);
  until NxIsEmptyOID(AOS.SQLSelectFirstAsString(
    'SELECT ID FROM Firms WHERE Code = ' + QuotedStr(mCode), ''));
end;

function XavierImportRows(ASite: TSiteForm; const ASheet: Variant; ALastRow: Integer;
  ADate1904: Boolean; const AColumns: String): String;
var
  mData: Variant;
  mOS: TNxCustomObjectSpace;
  mCountries, mCountryIDs, mPrices, mExisting, mErrors, mParentIDs, mUsedCaseCodes: TStringList;
  mDateStored, mProgressOpen, mParentCreated: Boolean;
  mLastNumber, mNextNumber, mCreated, mSkipped, mFailed, mDates, mConsecutiveErrors, mStoppedAt, i: Integer;
  mParentCases, mOfficeCases, mFirmOfficeCases: Integer;
  mToken, mName, mKey, mCode, mCurrencyID, mError, mStatus, mStage, mLastError: String;
begin
  mOS := ASite.BaseObjectSpace;
  if mOS.InTransaction then
    RaiseException('Import firem a obchodních případů vyžaduje samostatnou transakci pro každou firmu.');
  mCountries := TStringList.Create;
  mCountryIDs := TStringList.Create;
  mPrices := TStringList.Create;
  mExisting := TStringList.Create;
  mErrors := TStringList.Create;
  mParentIDs := TStringList.Create;
  mUsedCaseCodes := TStringList.Create;
  try
    mCreated := 0;
    mParentCases := 0;
    mOfficeCases := 0;
    mSkipped := 0;
    mFailed := 0;
    mDates := 0;
    mConsecutiveErrors := 0;
    mStoppedAt := 0;
    mLastError := '';
    WaitWin.StartProgress('Import firem Xavier', 'Ověřuji číselníky…', ALastRow - cFirstDataRow + 1);
    mProgressOpen := True;
    try
      XavierInitCountries(mCountries);
      mCurrencyID := XavierRequireOID(mOS,
        'SELECT ID FROM Currencies WHERE Hidden = ''N'' AND Code = ''EUR''', 'Měna EUR');
      XavierRequireOID(mOS, 'SELECT ID FROM PriceLists WHERE Hidden = ''N'' AND ID = ' +
        QuotedStr(cPriceListID), 'Preferovaný ceník ' + cPriceListID);
      XavierRequireOID(mOS, 'SELECT ID FROM BankAccounts WHERE Hidden = ''N'' AND ID = ' +
        QuotedStr(cBankAccountID), 'Bankovní účet ' + cBankAccountID);
      XavierRequireOID(mOS, 'SELECT ID FROM DefRollData WHERE Hidden = ''N'' AND ID = ' +
        QuotedStr(cFirmTypeID) + ' AND CLSID = ' + QuotedStr(cFirmTypeClass), 'Typ firmy ' + cFirmTypeID);

      WaitWin.ChangeText('Načítám existující Xavier ID z adresáře firem…');
      XavierLoadFirmKeys(mOS, mExisting);
      WaitWin.ChangeText('Načítám kódy obchodních případů…');
      mOS.SQLSelect('SELECT Code FROM BusTransactions', mUsedCaseCodes);
      for i := 0 to mUsedCaseCodes.Count - 1 do
        mUsedCaseCodes[i] := AnsiUpperCase(Trim(mUsedCaseCodes[i]));
      mUsedCaseCodes.Sorted := True;
      WaitWin.ChangeText('Hledám nejvyšší kód OP…');
      mLastNumber := XavierMaxOPNumber(mOS);
      for i := cFirstDataRow to ALastRow do
      begin
        mToken := '';
        mName := '';
        mStatus := 'řádek ' + IntToStr(i) + '/' + IntToStr(ALastRow) +
          ' | založeno ' + IntToStr(mCreated) + ', přeskočeno ' + IntToStr(mSkipped) +
          ', chyby ' + IntToStr(mFailed);
        if mLastError <> '' then
          mStatus := mStatus + NxCrLf + 'Poslední chyba: ' + Copy(mLastError, 1, 180);
        mStage := 'Čtení Excelu';
        WaitWin.ChangeText(mStage + ' – ' + mStatus);
        try
          mData := XavierReadRow(ASheet, i);
          mToken := XavierCell(mData, 1, 2);
          mName := XavierCell(mData, 1, 7);
          if mToken + mName <> '' then
          begin
            mStage := 'Kontrola firmy';
            if (mToken = '') or (mName = '') then
              RaiseException('Chybí Xavier ID ve sloupci B nebo název ve sloupci G.');
            mKey := XavierFirmKey(mToken, mName);
            if mExisting.IndexOf(mKey) >= 0 then
              Inc(mSkipped)
            else
            begin
              mStage := 'Přidělení kódu OP';
              WaitWin.ChangeText(mStage + ' – ' + mStatus);
              mNextNumber := XavierNextOPNumber(mOS, mLastNumber);
              mCode := XavierFormatOP(mNextNumber);
              mStage := 'Ukládání firmy a obchodních případů ' + mCode;
              WaitWin.ChangeText(mStage + ' – ' + mStatus);
              try
                XavierCreateFirm(mOS, mData, i, AColumns, mCode, mToken, mName, mCurrencyID,
                  mCountries, mCountryIDs, mPrices, mParentIDs, mUsedCaseCodes,
                  ADate1904, True, mDateStored, mParentCreated, mFirmOfficeCases);
              except
                mError := ExceptionMessage;
                if Pos('CREATEDAT', UpperCase(mError)) = 0 then
                  RaiseException(mError);
                XavierCreateFirm(mOS, mData, i, AColumns, mCode, mToken, mName, mCurrencyID,
                  mCountries, mCountryIDs, mPrices, mParentIDs, mUsedCaseCodes,
                  ADate1904, False, mDateStored, mParentCreated, mFirmOfficeCases);
              end;
              mLastNumber := mNextNumber;
              mExisting.Add(mKey);
              Inc(mCreated);
              if mParentCreated then
                Inc(mParentCases);
              mOfficeCases := mOfficeCases + mFirmOfficeCases;
              if not mDateStored and (XavierCell(mData, 1, 5) <> '') then
                Inc(mDates);
            end;
            mConsecutiveErrors := 0;
          end;
        except
          Inc(mFailed);
          Inc(mConsecutiveErrors);
          mError := 'Řádek ' + IntToStr(i) + ' (B ' + mToken + '), ' + mStage + ': ' + ExceptionMessage;
          OutputDebugString('Xavier: ' + mError);
          if mErrors.Count < 10 then
            mErrors.Add(mError);
          mLastError := mError;
        end;
        WaitWin.StepIt;
        if (mConsecutiveErrors >= cMaxConsecutiveErrors) and (i < ALastRow) then
        begin
          WaitWin.Stop;
          mProgressOpen := False;
          if MessageDlg(IntToStr(mConsecutiveErrors) + ' chyb za sebou.' + NxCrLf + mLastError +
            NxCrLf + NxCrLf + 'Pokračovat od dalšího řádku?',
            mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
          begin
            mStoppedAt := i;
            Break;
          end;
          mConsecutiveErrors := 0;
          WaitWin.StartProgress('Import firem Xavier', 'Pokračuji v importu…', ALastRow - i);
          mProgressOpen := True;
        end;
      end;
    finally
      if mProgressOpen then
        WaitWin.Stop;
    end;

    Result := 'Založeno ' + IntToStr(mCreated) + ', již existovalo ' + IntToStr(mSkipped) +
      ', chybné řádky ' + IntToStr(mFailed) + '.' + NxCrLf +
      'Obchodní případy: nadřazené ' + IntToStr(mParentCases) + ', pro provozovny ' + IntToStr(mOfficeCases) + '.';
    if mStoppedAt > 0 then
      Result := Result + NxCrLf + 'Import skončil na řádku ' + IntToStr(mStoppedAt) +
        ' po ' + IntToStr(cMaxConsecutiveErrors) + ' chybách za sebou.' + NxCrLf + mLastError;
    if mDates > 0 then
      Result := Result + NxCrLf + 'Původní datum se nepřevzalo u ' + IntToStr(mDates) + ' firem.';
    if mFailed > 0 then
      Result := Result + NxCrLf + NxCrLf + mErrors.Text;
    if mFailed > mErrors.Count then
      Result := Result + 'Úplný výpis chyb je v ladicím výstupu ABRA Gen.';
    if mCreated > 0 then
    begin
      try
        TBusRollSiteForm(ASite).RefreshData;
      except
        Result := Result + NxCrLf + 'Seznam se nepodařilo obnovit: ' + ExceptionMessage;
      end;
    end;
  finally
    mUsedCaseCodes.Free;
    mParentIDs.Free;
    mErrors.Free;
    mExisting.Free;
    mPrices.Free;
    mCountryIDs.Free;
    mCountries.Free;
  end;
end;

procedure XavierImport(ASite: TSiteForm; const AFilename: String);
var
  mExcel, mWorkbook, mSheet, mUsed, mRange, mHeaders: Variant;
  mLastRow: Integer;
  mWaitOpen, mDate1904: Boolean;
  mColumns, mMessage, mStage: String;
begin
  mMessage := '';
  mStage := 'Spouštím Excel';
  WaitWin.StartProgress('Import firem Xavier', mStage + '…', 1);
  mWaitOpen := True;
  try
    try
      mExcel := CreateOleObject('Excel.Application');
      try
        mExcel.DisplayAlerts := False;
        mExcel.AutomationSecurity := 3; // msoAutomationSecurityForceDisable
        mStage := 'Otevírám soubor XLSX k četbě';
        WaitWin.ChangeText(mStage + '…');
        mWorkbook := mExcel.Workbooks.Open(AFilename, 0, True);
        try
          mStage := 'Kontroluji záhlaví listu ' + cXavierSheet;
          WaitWin.ChangeText(mStage + '…');
          mSheet := mWorkbook.Worksheets[cXavierSheet];
          mUsed := mSheet.UsedRange;
          mLastRow := mUsed.Rows.Count;
          if (mUsed.Row <> 1) or (mUsed.Column <> 1) or
             (mLastRow < cFirstDataRow) or (mUsed.Columns.Count < cParentCaseCodeColumn) then
            RaiseException('List ' + cXavierSheet + ' nemá očekávaný formát.');
          mRange := mSheet.Range['A1:OB2'];
          mHeaders := mRange.Value2;
          XavierCheckLayout(mHeaders);
          mColumns := XavierOfficeColumns(mHeaders);
          mDate1904 := mWorkbook.Date1904;
          WaitWin.Stop;
          mWaitOpen := False;
          if MessageDlg('Spustit import firem z listu ' + cXavierSheet + '?',
            mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
            Exit;
          mStage := 'Import firem';
          mMessage := XavierImportRows(ASite, mSheet, mLastRow, mDate1904, mColumns);
        finally
          try
            mWorkbook.Close(False);
          except
            OutputDebugString('Xavier, zavření sešitu: ' + ExceptionMessage);
            if mMessage <> '' then
              mMessage := mMessage + NxCrLf + 'Sešit se nepodařilo zavřít: ' + ExceptionMessage;
          end;
        end;
      finally
        try
          mExcel.Quit;
        except
          OutputDebugString('Xavier, ukončení Excelu: ' + ExceptionMessage);
          if mMessage <> '' then
            mMessage := mMessage + NxCrLf + 'Excel se nepodařilo ukončit: ' + ExceptionMessage;
        end;
      end;
    except
      RaiseException(mStage + ': ' + ExceptionMessage);
    end;
  finally
    if mWaitOpen then
      WaitWin.Stop;
  end;
  NxShowSimpleMessage(mMessage, ASite);
end;

procedure XavierImportClick(Sender: TComponent);
var
  mSite: TSiteForm;
  mDialog: TOpenDialog;
begin
  mSite := TComponent(Sender).BusRollSite;
  mDialog := TOpenDialog.Create(Sender);
  try
    mDialog.Title := 'Vybrat sešit pro import firem Xavier';
    mDialog.Filter := 'Sešity Excel (*.xlsx)|*.xlsx';
    if mDialog.Execute then
    begin
      try
        XavierImport(mSite, mDialog.FileName);
      except
        NxShowSimpleMessage('Import Xavier: ' + ExceptionMessage, mSite);
      end;
    end;
  finally
    mDialog.Free;
  end;
end;

procedure XavierQuickDeleteClick(Sender: TComponent);
var
  mSite: TSiteForm;
  mGrid: TDBGrid;
  mOS: TNxCustomObjectSpace;
  mFirmBO: TNxCustomBusinessObject;
  mIDs, mErrors: TStringList;
  mFirmID, mLabel, mError, mMessage: String;
  i, mDeleted, mFailed: Integer;
begin
  mSite := TComponent(Sender).BusRollSite;
  mGrid := TDBGrid(NxFindChildControl(mSite.GetSiteAppForm, 'grdList'));
  if not Assigned(mGrid) then
  begin
    NxShowSimpleMessage('Seznam firem se nepodařilo najít.', mSite);
    Exit;
  end;
  if mGrid.SelectedRows.Count = 0 then
  begin
    NxShowSimpleMessage('Označte firmy, které chcete smazat.', mSite);
    Exit;
  end;

  mIDs := TStringList.Create;
  try
    mSite.List.GetSelectedId(mIDs);
    if mIDs.Count = 0 then
      Exit;
    if MessageDlg('Smazat označené firmy (' + IntToStr(mIDs.Count) + ')?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;

    mErrors := TStringList.Create;
    try
      mOS := mSite.BaseObjectSpace;
      mDeleted := 0;
      mFailed := 0;
      WaitWin.StartProgress('Quick delete firem', '', mIDs.Count);
      try
        for i := 0 to mIDs.Count - 1 do
        begin
          mFirmID := mIDs[i];
          mLabel := mFirmID;
          WaitWin.ChangeText('Firma ' + IntToStr(i + 1) + ' / ' + IntToStr(mIDs.Count) +
            ' | smazáno ' + IntToStr(mDeleted) + ', chyby ' + IntToStr(mFailed));
          try
            mFirmBO := mOS.CreateObject(Class_Firm);
            try
              mFirmBO.Load(mFirmID, nil);
              mLabel := mFirmBO.GetFieldValueAsString('Code') + ' – ' +
                mFirmBO.GetFieldValueAsString('Name');
              mFirmBO.MarkForDelete;
              mFirmBO.Save;
              Inc(mDeleted);
            finally
              mFirmBO.Free;
            end;
          except
            Inc(mFailed);
            mError := mLabel + ': ' + ExceptionMessage;
            OutputDebugString('Quick delete firem: ' + mError);
            if mErrors.Count < 10 then
              mErrors.Add(mError);
          end;
          WaitWin.StepIt;
        end;
      finally
        WaitWin.Stop;
      end;

      mMessage := 'Smazáno ' + IntToStr(mDeleted) + ', chyby ' + IntToStr(mFailed) + '.';
      if mFailed > 0 then
        mMessage := mMessage + NxCrLf + NxCrLf + mErrors.Text;
      if mFailed > mErrors.Count then
        mMessage := mMessage + 'Úplný výpis chyb je v ladicím výstupu ABRA Gen.';
      if mDeleted > 0 then
      begin
        try
          TBusRollSiteForm(mSite).RefreshData;
        except
          mMessage := mMessage + NxCrLf + 'Seznam se nepodařilo obnovit: ' + ExceptionMessage;
        end;
      end;
      NxShowSimpleMessage(mMessage, mSite);
    finally
      mErrors.Free;
    end;
  finally
    mIDs.Free;
  end;
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name := 'actXavierImport';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '# Import firem Xavier #';
  mAction.Category := 'tabList';
  mAction.OnExecute := @XavierImportClick;

  mAction := Self.GetNewAction;
  mAction.Name := 'actXavierQuickDelete';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Quick delete';
  mAction.Hint := 'Smaže označené firmy v adresáři';
  mAction.Category := 'tabList';
  mAction.OnExecute := @XavierQuickDeleteClick;
end; *)

begin
end.
