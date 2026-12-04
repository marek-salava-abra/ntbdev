procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if ((Self.GetFieldValueAsString('X_ESHOP_GROUP_SC_ID') = '') or (Self.GetFieldValueAsString('X_ESHOP_GROUP_SC_ID') = '0000000000')) then
  begin
    Self.SetFieldValueAsString('X_ESHOP_GROUP_SC_ID', Self.GetFieldValueAsString('ID'));
  end;

  if (Self.GetFieldValueAsString('X_DOCUMENTSPATH') = ' ') then
  begin
    Self.SetFieldValueAsString('X_DOCUMENTSPATH', Self.GetFieldValueAsString('CODE'));
  end;
end;

begin
end.