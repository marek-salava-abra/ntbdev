{
Vyvolává se při předvyplňování hodnot daného objektu.

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  if DayOfWeek(Now)<6 then self.SetFieldValueAsDateTime('DocDate$Date',(Now+1));
  if not(DayOfWeek(Now)<6) then self.SetFieldValueAsDateTime('DocDate$Date',(Now+3));
 //NxShowSimpleMessage(inttostr(DayOfWeek(Now+1))+'     '+DateTimeToStr(Now+1),nil);
end;}

begin
end.