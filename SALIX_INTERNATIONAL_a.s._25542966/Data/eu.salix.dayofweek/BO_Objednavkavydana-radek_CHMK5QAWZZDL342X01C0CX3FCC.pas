{
Vyvolává se bezprostředně před provedením softvalidace objektu.
}
procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin

  if (osNew in self.State) and not(self.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code')='POV') then begin
   if (DayOfTheWeek(self.GetFieldValueAsDateTime('DeliveryDate$date')))>5 then
   NxShowSimpleMessage('Pozor, datum dodání je o víkendu.',nil);
  end;
end;

begin
end.