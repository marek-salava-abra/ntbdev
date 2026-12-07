{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if osNew in self.State then begin
    if (NxGetActualUserID_1(Self)='1400000101') then self.SetFieldValueAsBoolean('X_bruntal',true);

  end;
end;

begin
end.