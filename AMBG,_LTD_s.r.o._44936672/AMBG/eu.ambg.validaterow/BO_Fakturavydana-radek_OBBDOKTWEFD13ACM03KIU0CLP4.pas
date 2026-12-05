{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if NxIsEmptyOID(self.GetFieldValueAsString('BusTransaction_ID')) and (self.GetFieldValueAsInteger('RowType')>0) then begin
     self.AddValidateError(self.GetFieldCode('BusTransaction_ID'),'Není vyplněn obchodní případ.');
     AResult:=False;
  end;
end;

begin
end.