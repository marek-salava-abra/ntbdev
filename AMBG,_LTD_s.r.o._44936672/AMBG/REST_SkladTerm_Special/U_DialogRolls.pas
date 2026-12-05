uses
  'REST_SkladTerm.U_Func',
  'StandardUnits.U_GetId';

// zde lze vytvaret funkce, ktere se budou volat z ciselniku v dialogu pri ukonceni dokladu (U_StandardHooks.DialogOnDocSave)

// >>> AMBG / MATL / 2026-11-11: číselník skladů s firmou a provozovnou předanými v rollName.
procedure StoresOTList(AOS: TNxCustomObjectSpace; ASearchStr, ARollName: String; var AList: TMemTable);
var
  mFirm_ID, mFirmOffice_ID, mSql: String;
begin
  // Formát StoresOT_<Firm_ID:10>_<FirmOffice_ID:10>; jednotlivá OID mají pevně 10 znaků.
  if Length(ARollName) <> 30 then
    RaiseException('Neplatná délka parametrů číselníku skladů.');
  if (Copy(ARollName, 1, 9) <> 'StoresOT_') or (Copy(ARollName, 20, 1) <> '_') then
    RaiseException('Neplatný formát parametrů číselníku skladů.');

  mFirm_ID := Copy(ARollName, 10, 10);
  mFirmOffice_ID := Copy(ARollName, 21, 10);
  if NxIsEmptyOID(mFirm_ID) or NxIsEmptyOID(mFirmOffice_ID) then
    RaiseException('Pro výběr skladu musí být určena firma i provozovna.');

  // Stejná podmínka jako v U_StandardHooks.DialogOnDocSave; zachovává vazby po zásadní opravě firmy.
  mSql :=
    'select distinct S.ID as "ID", S.Code as "Code", S.Name as "Name" ' +
    'from Stores S ' +
    'join Firms StoreFirm on StoreFirm.ID = S.X_Customer_ID ' +
    'join Firms OrderFirm on OrderFirm.ID = ' + QuotedStr(mFirm_ID) + ' ' +
    'join FirmOffices StoreOffice on StoreOffice.ID = S.X_FirmOffice_ID ' +
    'join FirmOffices OrderOffice on OrderOffice.ID = ' + QuotedStr(mFirmOffice_ID) + ' ' +
    'where (StoreFirm.ID = OrderFirm.ID or StoreFirm.Firm_ID = OrderFirm.ID) ' +
    'and StoreOffice.OfficeUnique_ID = OrderOffice.OfficeUnique_ID ';

  if Trim(ASearchStr) <> '' then
    mSql := mSql +
      'and (S.Code' + COLLATION_AI + 'like ' + QuotedStr('%' + ASearchStr + '%') +
      ' or S.Name' + COLLATION_AI + 'like ' + QuotedStr('%' + ASearchStr + '%') + ') ';

  mSql := mSql + 'order by S.Code';
  AOS.SQLSelect2(mSql, AList);
end;
// <<< AMBG / MATL / 2026-11-11.

// rozcesnik na typy ciselniku
procedure listSelection(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ASearchStr, ARollName: String; var AInputValues, AList: TMemTable);
begin
  // >>> AMBG / MATL / 2026-11-11: název číselníku obsahuje také obě OID z hlavičky dokladu.
  if Copy(ARollName, 1, 9) = 'StoresOT_' then
  begin
    StoresOTList(AOS, ASearchStr, ARollName, AList);
    Exit;
  end;
  // <<< AMBG / MATL / 2026-11-11.

  case ARollName of
    'Transport': TransporationTypeList(AOS, AModule, ADocType, AUser_ID, ASearchStr, AInputValues, AList);
    'Packages': PackagesList(AOS, AModule, ADocType, AUser_ID, ASearchStr, AInputValues, AList);
    'Pallets': PalletsList(AOS, AModule, ADocType, AUser_ID, ASearchStr, AInputValues, AList);
  end;

end;

// vraceni hodnot pro ciselnik. V AInputValue jsou dostupne vsechny hodnoty z dialogu - seznam poli je v komentaci funkce U_StandardHooks.DialogOnDocSave
// Sloupec ID se vyplni na pole na BO. Sloupec Code se zobrazi jako popiska hodnoty v dialogu
procedure TransporationTypeList(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ASearchStr: String; var AInputValues, AList: TMemTable);
var
  mSql: String;
begin
    mSql :=
      'select ' + FIRST_TOP(100) + nxCrLf +
      '  TT.ID as "ID", ' + nxCrLf +
      '  TT.Code as "Code", ' + nxCrLf +
      '  TT.Name as "Name" ' + nxCrLf +
      'from TransportationTypes TT ' + nxCrLf +
      'where TT.Hidden = ''N'' ';

  // pripadne hledani
  if trim(ASearchStr) <> '' then
  begin
    mSql := mSql +
      ' and (TT.Code' + COLLATION_AI + 'like ''%' + ASearchStr + '%''' + nxCrLf +
      '  or TT.Name' + COLLATION_AI + 'like ''%' + ASearchStr + '%'')';
  end;
  mSql := mSql + 'order by TT.Code';
  mSql := mSql + FIRST_TOP_ORACLE(100);
  AOS.SQLSelect2(mSql, AList);
end;

procedure PackagesList(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ASearchStr: String; var AInputValues, AList: TMemTable);
var
  mSql: String;
begin
    mSql :=
      'select ' + FIRST_TOP(100) + nxCrLf +
      '  S.ID as "ID", ' + nxCrLf +
      '  S.Code as "Code", ' + nxCrLf +
      '  S.Name as "Name" ' + nxCrLf +
      'from StoreCards S ' + nxCrLf +
      'where S.Hidden = ''N'' ';

  // pripadne hledani
  if trim(ASearchStr) <> '' then
  begin
    mSql := mSql +
      ' and (S.Code' + COLLATION_AI + 'like ''%' + ASearchStr + '%''' + nxCrLf +
      '  or S.Name' + COLLATION_AI + 'like ''%' + ASearchStr + '%'')';
  end;
  mSql := mSql + 'order by S.Code';
  mSql := mSql + FIRST_TOP_ORACLE(100);
  AOS.SQLSelect2(mSql, AList);
end;

procedure PalletsList(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ASearchStr: String; var AInputValues, AList: TMemTable);
var
  mSql: String;
begin
    mSql :=
      'select ' + FIRST_TOP(100) + nxCrLf +
      '  S.ID as "ID", ' + nxCrLf +
      '  S.Code as "Code", ' + nxCrLf +
      '  S.Name as "Name" ' + nxCrLf +
      'from StoreCards S ' + nxCrLf +
      'where S.Hidden = ''N'' ';

  // pripadne hledani
  if trim(ASearchStr) <> '' then
  begin
    mSql := mSql +
      ' and (S.Code' + COLLATION_AI + 'like ''%' + ASearchStr + '%''' + nxCrLf +
      '  or S.Name' + COLLATION_AI + 'like ''%' + ASearchStr + '%'')';
  end;
  mSql := mSql + 'order by S.Code';
  mSql := mSql + FIRST_TOP_ORACLE(100);
  AOS.SQLSelect2(mSql, AList);
end;


begin
end.