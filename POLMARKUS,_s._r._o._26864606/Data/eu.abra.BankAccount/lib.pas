{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if afieldcode=self.getfieldcode('Currency_ID') then begin
    if self.GetFieldValueAsString('Currency_ID')='0000CZK000' then self.SetFieldValueAsString('BankAccount_ID','1000000101');
    if self.GetFieldValueAsString('Currency_ID')='0000EUR000' then self.SetFieldValueAsString('BankAccount_ID','2000000101');
    if self.GetFieldValueAsString('Currency_ID')='0000PLN000' then self.SetFieldValueAsString('BankAccount_ID','4000000101');
  end;
  if afieldcode=self.getfieldcode('Firm_ID') then begin
    self.SetFieldValueAsString('PaymentType_ID',self.GetFieldValueAsString('Firm_ID.PaymentType_ID'));
  end;
  if afieldcode=self.getfieldcode('FirmOffice_ID') then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('FirmOffice_ID.U_Payment_ID'))) then
    self.SetFieldValueAsString('PaymentType_ID',self.GetFieldValueAsString('FirmOffice_ID.U_Payment_ID'));
  end;

end;

begin
end.