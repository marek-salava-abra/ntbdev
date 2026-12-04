{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if self.GetFieldValueAsString('Currency_ID')='0000CZK000' then begin
     self.SetFieldValueAsFloat('LocalAmount',self.GetFieldValueAsFloat('Amount'));
     self.SetFieldValueAsFloat('LocalAmountWithoutVAT',self.GetFieldValueAsFloat('AmountWithoutVAT'));
     self.SetFieldValueAsFloat('LocalRoundingAmount',self.GetFieldValueAsFloat('RoundingAmount'));
  end;
end;

begin
end.