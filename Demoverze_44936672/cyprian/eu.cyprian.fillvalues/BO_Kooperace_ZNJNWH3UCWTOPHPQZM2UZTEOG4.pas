{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode=self.GetFieldCode('Firm_ID') then begin
    if NxIsEmptyOID(self.GetFieldValueAsString('Division_ID')) then self.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('JobOrder_ID.Division_ID'));
    if NxIsEmptyOID(self.GetFieldValueAsString('BusOrder_ID')) then self.SetFieldValueAsString('BusOrder_ID',self.GetFieldValueAsString('JobOrder_ID.BusOrder_ID'));
    if NxIsEmptyOID(self.GetFieldValueAsString('BusTransaction_ID')) then self.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('JobOrder_ID.BusTransaction_ID'));

  end;
end;

begin
end.