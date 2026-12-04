{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsDateTime('X_DATUM_AKT', Now());
end;

begin
end.