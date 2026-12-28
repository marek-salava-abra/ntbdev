procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  // Eshop pouziva v dotazech velka pismena
  Self.SetFieldValueAsString('X_User', UpperCase(Self.GetFieldValueAsString('X_User')))
end;

begin
end.