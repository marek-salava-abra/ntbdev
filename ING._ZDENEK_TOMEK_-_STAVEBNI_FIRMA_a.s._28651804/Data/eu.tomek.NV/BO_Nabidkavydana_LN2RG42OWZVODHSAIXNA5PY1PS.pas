{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
 if NxGetActualUserID_1(self)='1100000101' then begin
  self.SetFieldValueAsString('ResponsibleRole_ID','2400000101');
  self.SetFieldValueAsString('ActualSolverRole_ID','2730000101');
 end;
end;

begin
end.