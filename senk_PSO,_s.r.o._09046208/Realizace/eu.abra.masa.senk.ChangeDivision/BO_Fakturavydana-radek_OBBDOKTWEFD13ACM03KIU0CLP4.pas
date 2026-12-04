{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
{
Vyvolává se po změně každé položky. A to vždy.
}
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
   if (afieldcode=self.GetFieldCode('BusTransaction_ID')) and not(aValue.AsString=AOriginalValue.AsString) then begin
   if not(NxIsEmptyOID(self.GetFieldValueAsString('BusTransaction_ID'))) then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('BusTransaction_ID.Division_ID'))) then self.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('BusTransaction_ID.Division_ID'));
   end;
  end;
  if (afieldcode=self.GetFieldCode('BusProject_ID')) and not(aValue.AsString=AOriginalValue.AsString) then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('BusProject_ID'))) then begin
     if not(NxIsEmptyOID(self.GetFieldValueAsString('BusProject_ID.Division_ID'))) then
     self.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('BusProject_ID.Division_ID'));
    end;
  end;
end;


begin
end.