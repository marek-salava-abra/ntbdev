{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (osNew in self.state) and (self.GetFieldValueAsFloat('CorrectedQuantity')=0) then self.SetFieldValueAsFloat('correctedQuantity',self.GetFieldValueAsFloat('Quantity'));
  if self.GetFieldValueAsDateTime('Schedule$Date')=0 then self.SetFieldValueAsDateTime('Schedule$Date',trunc(date)+0.25);
  if osNew in self.State then begin
   if self.GetFieldValueAsDateTime('Schedule$Date')>0 then self.SetFieldValueAsDateTime('Schedule$Date',self.GetFieldValueAsDateTime('Schedule$Date')-3);
  end;
end;

begin
end.