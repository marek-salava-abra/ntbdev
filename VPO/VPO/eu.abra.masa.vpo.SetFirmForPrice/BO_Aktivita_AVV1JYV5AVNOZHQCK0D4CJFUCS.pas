{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Division_ID')) and not(avalue.AsString=AOriginalValue.AsString) and not(self.GetFieldValueAsString('ActQueue_ID')='1100000101') then begin
     if not(NxIsEmptyOID(self.GetFieldValueAsString('Division_ID.U_Firm_ID')))
        then self.SetFieldValueAsString('X_PriceFirm_ID',self.GetFieldValueAsString('Division_ID.U_Firm_ID'));
  end;
end;

begin
end.