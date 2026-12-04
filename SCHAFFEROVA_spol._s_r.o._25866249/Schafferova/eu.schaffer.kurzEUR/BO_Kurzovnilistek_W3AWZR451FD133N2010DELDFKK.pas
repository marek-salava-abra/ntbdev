{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if self.GetFieldValueAsString('Currency_ID.Code')='EUR' then
  self.SetFieldValueAsFloat('X_ESHOP_CURRRATE',self.GetFieldValueAsFloat('CurrRate')*0.96);
end;

begin
end.