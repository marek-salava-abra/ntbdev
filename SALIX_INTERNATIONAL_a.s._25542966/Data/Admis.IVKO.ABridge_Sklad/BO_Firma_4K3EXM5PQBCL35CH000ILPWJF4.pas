
{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  Self.SetFieldValueAsInteger('X_ABridge_State', 1);
end;

begin
end.