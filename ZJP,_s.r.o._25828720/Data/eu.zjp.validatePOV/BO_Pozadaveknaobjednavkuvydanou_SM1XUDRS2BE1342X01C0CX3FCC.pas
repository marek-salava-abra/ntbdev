{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  self.SetFieldValueAsString('U_CreatedBy_ID',NxGetActualUserID_1(self));
end;

begin
end.