{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.VatCountry_ID'))) and not(self.GetFieldValueAsString('Firm_ID.VatCountry_ID')='00000CZ000')then begin
     self.SetFieldValueAsInteger('TradeType',2);
     self.SetFieldValueAsString('Country_ID',self.GetFieldValueAsString('Firm_ID.VatCountry_ID'));
     self.SetFieldValueAsString('IntrastatDeliveryTerm_ID','2001000000');
     self.SetFieldValueAsString('IntrastatTransactionType_ID','1001000000');
     self.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');
    end;
  end;
end;

begin
end.