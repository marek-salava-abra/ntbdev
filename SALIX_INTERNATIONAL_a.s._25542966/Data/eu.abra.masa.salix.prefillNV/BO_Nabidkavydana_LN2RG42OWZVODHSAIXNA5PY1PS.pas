procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsDateTime('DeadLineToSend$DATE',Date);
  self.SetFieldValueAsString('ResponsibleRole_ID','2F20000101');
  self.SetFieldValueAsString('ActualSolverRole_ID','2F20000101');
end;

begin
end.