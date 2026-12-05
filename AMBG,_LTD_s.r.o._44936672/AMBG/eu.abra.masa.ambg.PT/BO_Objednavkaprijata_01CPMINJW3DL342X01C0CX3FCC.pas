{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.Paymenttype_ID'))) then
     self.SetFieldValueAsString('PaymentType_ID',self.GetFieldValueAsString('Firm_ID.Paymenttype_ID')) else
     self.SetFieldValueAsString('PAymentType_ID','00000U1000');
  end;
end;

begin
end.