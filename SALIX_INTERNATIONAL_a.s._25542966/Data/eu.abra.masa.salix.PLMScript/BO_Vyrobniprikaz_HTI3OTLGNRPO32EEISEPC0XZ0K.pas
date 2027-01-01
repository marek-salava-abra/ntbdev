{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if osNew in self.state then self.SetFieldValueAsDateTime('X_CreatedAt$Date', Now);
end;

begin
end.