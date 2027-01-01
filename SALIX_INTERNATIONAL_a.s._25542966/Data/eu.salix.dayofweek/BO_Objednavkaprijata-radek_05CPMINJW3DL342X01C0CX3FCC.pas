{
Vyvolává se bezprostředně před provedením softvalidace objektu.
}
procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
  {if (DayOfTheWeek(self.GetFieldValueAsDateTime('DeliveryDate$date')))>5 then
  NxShowSimpleMessage('Pozor, datum dodání je o víkendu.',nil);  }
end;

begin
end.