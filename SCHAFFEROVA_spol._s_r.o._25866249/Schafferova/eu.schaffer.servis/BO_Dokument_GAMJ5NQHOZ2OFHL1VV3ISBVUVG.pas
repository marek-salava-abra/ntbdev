{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsString('Description', NxLeft(Self.GetFieldValueAsString('Description'), 150));
end;

begin
end.