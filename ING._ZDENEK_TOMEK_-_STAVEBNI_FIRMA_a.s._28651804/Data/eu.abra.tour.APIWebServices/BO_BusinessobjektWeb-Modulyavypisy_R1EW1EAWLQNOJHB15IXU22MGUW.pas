
{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var mList : TStringList;
begin
  mList := TStringList.Create();
  try
    if Self.GetFieldValueAsString('X_ModulWarnEmailSQL')<> '' then
    try
      Self.ObjectSpace.SQLSelect(Self.GetFieldValueAsString('X_ModulWarnEmailSQL'),mList);
    except
      Self.AddValidateError(self.GetFieldCode('X_ModulWarnEmailSQL'),'Neplatné SQL ' + EXceptionMessage);
    end;
  finally
    mList.Free;
  end;

end;

begin
end.