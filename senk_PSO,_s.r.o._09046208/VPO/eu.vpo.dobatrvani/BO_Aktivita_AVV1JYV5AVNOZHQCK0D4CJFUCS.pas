{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  self.SetFieldValueAsFloat('X_Doba_trvani',self.GetFieldValueAsFloat('ScheduledTotalWorkingTime'));
  if self.GetFieldValueAsString('ActQueue_ID.Code') in ['M','PS'] then begin
    self.SetFieldValueAsDateTime('RealStart$DATE', self.GetFieldValueAsDateTime('SheduledStart$DATE'));
    self.SetFieldValueAsDateTime('RealEnd$DATE', self.GetFieldValueAsDateTime('SheduledEnd$DATE'));
  end;
end;

begin
end.