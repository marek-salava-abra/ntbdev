procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.U_bankAccount_ID'))) then begin
        self.SetFieldValueAsString('BankAccount_ID',self.GetFieldValueAsString('Firm_ID.U_bankAccount_ID'));
    end;
    self.SetFieldValueAsString('X_Note', self.GetFieldValueAsString('firm_id.note')); //MATL přidáno
  end;
end;

begin
end.