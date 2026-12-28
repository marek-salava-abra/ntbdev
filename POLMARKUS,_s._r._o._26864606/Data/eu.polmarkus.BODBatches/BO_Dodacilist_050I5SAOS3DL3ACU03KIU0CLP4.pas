uses 'eu.polmarkus.BODBatches.fce';

{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  ComplementAfterImport(TNxHeaderBusinessObject(self));
end;}




{
Vyvolává se bezprostředně před provedením softvalidace objektu.
}
procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
  ComplementAfterImport(TNxHeaderBusinessObject(self));
end;

begin
end.