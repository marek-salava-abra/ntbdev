{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsString('ActualSolverRole_ID','5000000102');
  self.SetFieldValueAsString('ResponsibleRole_ID','6GQ0000101');
end;

begin
end.