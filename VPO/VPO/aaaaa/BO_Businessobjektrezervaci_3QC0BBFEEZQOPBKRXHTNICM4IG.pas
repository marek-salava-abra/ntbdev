{
Vyvolává se po změně každé položky. A to vždy.
}

{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  ShowMessage(self.GetExtraFieldsCLSID);
end;

begin
end.