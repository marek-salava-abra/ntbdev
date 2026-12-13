

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; ACode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (ACode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
   self.SetFieldValueAsBoolean('Confirmed',True);
   if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID'))) then begin
     if self.GetFieldValueAsString('Firm_ID.OrgIdentNumber')='15503623' then
      self.SetFieldValueAsBoolean('Confirmed',False) else self.SetFieldValueAsBoolean('Confirmed',True);
   end;
  end;
end;

begin
end.