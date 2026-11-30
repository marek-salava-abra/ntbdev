{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if afieldcode=self.getfieldcode('U_Osoba_do_NA') then self.SetFieldValueAsString('Person_ID',self.GetFieldValueAsString('U_Osoba_do_NA'));
end;

begin
end.