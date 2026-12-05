procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  // Eshop  v dotazu pouziva mala pismena
  Self.SetFieldValueAsString('Code', LowerCase(Self.GetFieldValueAsString('Code')));
end;

begin
end.