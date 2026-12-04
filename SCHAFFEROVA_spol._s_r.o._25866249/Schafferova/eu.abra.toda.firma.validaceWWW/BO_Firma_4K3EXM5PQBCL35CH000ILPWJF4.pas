procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsString('WWWADDRESS', UpperCase(Self.GetFieldValueAsString('WWWADDRESS')));
end;

function SqlSelect(sql: string; mObj: TNxCustomBusinessObject) : string;
var
    mList: TStrings;
    mContext: TNxContext;
begin
    mList := TStringList.Create;
    Result := '';
    try
        mContext := NxCreateContext_1(mObj);
        try
            mContext.SQLSelect(sql, mList);
        finally
            mContext.Free;
        end;
        if (mList.Count > 0) then
        begin
            if (VarIsStr(mList.Strings[0])) then
            begin
                Result := mList.Strings[0];
            end;
        end;
    finally
        mList.Free;
    end;
end;



{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mfirmId: string;
begin
      mfirmId := SqlSelect('SELECT ID FROM FIRMS WHERE FIRM_ID IS NULL AND HIDDEN =' + QuotedStr('N') + ' AND WWWADDRESS = ' + QuotedStr(UpperCase(Self.GetFieldValueAsString('WWWADDRESS'))), Self);
      if ((Self.GetFieldValueAsString('WWWADDRESS') <> '') and (mfirmId <> '') and (mfirmId <> Self.GetFieldValueAsString('ID')) and (mfirmId <> '0000000000')) then
      begin
        AResult := False;
        Self.AddValidateError(Self.GetFieldCode('WWWADDRESS'), 'Přihlašovací jméno do eshop (' + QuotedStr(UpperCase(Self.GetFieldValueAsString('WWWADDRESS'))) + ') musí být unikátní');
      end;
end;

begin
end.