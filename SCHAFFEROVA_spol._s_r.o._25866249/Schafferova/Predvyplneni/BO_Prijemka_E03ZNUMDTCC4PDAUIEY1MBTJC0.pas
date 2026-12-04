{
Vyvolává se při předvyplňování hodnot daného objektu.
}
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsBoolean('ActualizeSuppliers',true);
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
   self.SetFieldValueAsBoolean('ActualizeSuppliers',true);
end;

begin
end.