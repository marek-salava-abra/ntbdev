{
Vyvolává se při předvyplňování hodnot daného objektu.
}
{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID')))  and (self.GetFieldValueAsInteger('Firm_ID.U_delka_platnosti_NV')>0) then self.SetFieldValueAsDateTime('ValidTill$Date',date+self.GetFieldValueAsInteger('Firm_ID.U_delka_platnosti_NV'));


  end;
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsDateTime('DeadLineToSend$DATE',Date);
  self.SetFieldValueAsDateTime('SentDate$DATE',Date);
  self.SetFieldValueAsString('ActualSolverRole_ID','5000000101');
end;




begin
end.