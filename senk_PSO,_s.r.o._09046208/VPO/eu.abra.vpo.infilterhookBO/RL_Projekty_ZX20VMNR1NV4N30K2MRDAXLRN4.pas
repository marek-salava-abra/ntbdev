
uses 'eu.abra.vpo.infilterhookBO.fce';

procedure OnSelectSQL_Hook(Self: TNxBusinessRoll; AParams: TNxParameters; ADSQL: TRollDynamicSQL; AKind: TRollOnSelectSQLKind);
var
 mS1, mS2, mUsers: string;
 mSQL: string;
 mStr: TStringList;
begin
 mSQL := Format('Select X_filtrovat_zakazky from SecurityUsers where ID=%s', [QuotedStr(NxGetActualUserID(self.ObjectSpace))]);
 mStr := TStringList.Create;
 self.ObjectSpace.SQLSelect(mSQL, mStr);
    if mStr.Strings[0] = 'A' then ADSQL.Where.Add(CreateSQL(Self.ObjectSpace));
  mstr.Free;
end;

begin
end.

