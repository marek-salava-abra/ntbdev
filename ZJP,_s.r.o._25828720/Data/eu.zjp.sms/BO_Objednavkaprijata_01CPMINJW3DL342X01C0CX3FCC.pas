{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and NxIsBlank(self.GetFieldValueAsString('U_SMSNotifikace')) then
    self.SetFieldValueAsString('U_SMSNotifikace', self.GetFieldValueAsString('Firm_ID.X_SMSNotifikace'));
end;

begin
end.