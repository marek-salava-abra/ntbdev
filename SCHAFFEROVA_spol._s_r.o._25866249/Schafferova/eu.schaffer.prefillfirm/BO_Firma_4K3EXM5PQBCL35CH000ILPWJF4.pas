{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsBoolean('AfterDueTermEnabled',true);
  self.SetFieldValueAsInteger('AfterDueTerm',365);
end;

begin
end.