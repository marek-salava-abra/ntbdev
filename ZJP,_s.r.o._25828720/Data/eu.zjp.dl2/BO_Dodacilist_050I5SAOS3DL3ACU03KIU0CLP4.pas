{
Pokud má firma v adresáři nastaven způsob úhrady hotovost:
"H1"    "V hotovosti"         00000H1000
"FZ"    "Zálohovou fakturou"  3110000101
"D1"    "Platba dobírkou"     00000D1000
a zárověn je to spuštěno pod uživatelem :
ID:   1100000101    "Prodejna Zábřeh"
}

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (NxGetActualUserID_1(Self)='1100000101') and (AOriginalValue.AsString <> AValue.AsString) and (AfieldCode = Self.GetFieldCode('Firm_ID')) then begin
    if (Self.GetFieldValueAsString('Firm_ID')<>'AAA1000000') and
      ((Self.GetFieldValueAsString('Firm_ID.PaymentType_ID')='00000H1000') or
       (Self.GetFieldValueAsString('Firm_ID.PaymentType_ID')='3110000101') or
       (Self.GetFieldValueAsString('Firm_ID.PaymentType_ID')='00000D1000')) and
        not(Self.GetFieldValueAsString('MasterDocCLSID') in ['G2D500MLAJEL3JY400C5PPZRN0','012F3WQVEREL3JY400C5PPZRN0']) then begin
        ShowMessage('Úhrada pouze v hotovosti !');

    end;
  end;
end;

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mCount: Integer;

begin
  if (NxGetActualUserID_1(Self)='1100000101') then begin
    if (Self.GetFieldValueAsString('Firm_ID')<>'AAA1000000') and
      ((Self.GetFieldValueAsString('Firm_ID.PaymentType_ID')='00000H1000') or
       (Self.GetFieldValueAsString('Firm_ID.PaymentType_ID')='3110000101') or
       (Self.GetFieldValueAsString('Firm_ID.PaymentType_ID')='00000D1000')) and
       not(Self.GetFieldValueAsString('MasterDocCLSID') in ['G2D500MLAJEL3JY400C5PPZRN0','012F3WQVEREL3JY400C5PPZRN0']) then begin
        ShowMessage('Úhrada pouze v hotovosti !');
    end;
  end;
end;

{
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mCount: Integer;
begin
  if (CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe) and (Self.GetFieldValueAsString('DocQueue_ID')= '4EE0000101' ) then begin
    if Self.GetFieldValueAsInteger('ObjVersion')=0 then begin
      mCount := Self.ObjectSpace.SQLSelectFirstAsInteger('select count(*) from StoreDocuments2 A'+
        ' join ReceivedOrders RO ON RO.ID=A.Provide_ID where RO.PaymentType_ID = ' + QuotedStr('00000D1000') +
        ' and A.Parent_ID = ' + QuotedStr(Self.GetFieldValueAsString('ID')),0);
      if mCount > 0 then begin
        ShowMessage('Zásilka je na dobírku, jsi si jistý, že bude objednávka celá vyčerpaná ?');
      end;
    end;
  end;
end;}

begin
end.