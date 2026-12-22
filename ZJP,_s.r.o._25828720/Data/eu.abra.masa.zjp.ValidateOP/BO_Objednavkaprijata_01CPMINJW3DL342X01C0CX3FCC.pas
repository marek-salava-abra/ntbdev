{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if osNew in self.State then begin
    if self.GetFieldValueAsString('DocQueue_ID.Code')='OP' then begin
      if NxIsBlank(self.GetFieldValueAsString('ExternalNumber')) then
       self.SetFieldValueAsString('ExternalNumber',FormatDateTime('HHMMYYDDMM',Now));
    end;
  end;
end;

begin
end.