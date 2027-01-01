{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  self.SetFieldValueAsFloat('U_r1',self.GetFieldValueAsFloat('X_r1'));
  self.SetFieldValueAsFloat('U_r2',self.GetFieldValueAsFloat('X_r2'));
  self.SetFieldValueAsFloat('U_r3',self.GetFieldValueAsFloat('X_r3'));
  self.SetFieldValueAsFloat('U_r4',self.GetFieldValueAsFloat('X_r4'));

end;

begin
end.