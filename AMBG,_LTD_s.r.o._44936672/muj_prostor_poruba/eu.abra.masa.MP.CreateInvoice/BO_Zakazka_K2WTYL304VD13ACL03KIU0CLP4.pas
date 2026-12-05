{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if osNew in self.state then self.SetFieldValueAsString('X_Createdby_ID',NxGetActualUserID_1(self));
end;

begin
end.