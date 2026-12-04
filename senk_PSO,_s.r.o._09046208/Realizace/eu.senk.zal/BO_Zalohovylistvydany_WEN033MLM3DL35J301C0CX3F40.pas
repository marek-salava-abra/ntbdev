{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (afieldcode=self.getfieldcode('DocDate$Date')) then begin
    self.SetFieldValueAsDateTime('DueDate$Date',self.GetFieldValueAsDateTime('DocDate$Date')+5);
  end;
  if (afieldcode=self.getfieldcode('Firm_ID')) then begin
    self.SetFieldValueAsDateTime('DueDate$Date',self.GetFieldValueAsDateTime('DocDate$Date')+5);
  end;
end;

begin
end.