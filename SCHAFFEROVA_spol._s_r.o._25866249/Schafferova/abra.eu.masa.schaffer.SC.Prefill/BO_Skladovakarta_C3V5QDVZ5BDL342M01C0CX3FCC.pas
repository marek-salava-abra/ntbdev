{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode=Self.GetFieldCode('Name') then
  begin
  Self.SetFieldValueAsString('X_Nazev_CS',Self.GetFieldValueAsString('Name'));
  Self.SetFieldValueAsString('X_Nazev_ENUS',Self.GetFieldValueAsString('Name'));
  end

end;

begin
end.