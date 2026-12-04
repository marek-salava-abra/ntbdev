procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsBoolean('Confirmed',True);
  //self.SetFieldValueAsBoolean('IsRowDiscount',True);
end;

begin
end.