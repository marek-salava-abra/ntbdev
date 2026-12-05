{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode=self.GetFieldCode('StoreCard_ID') then self.SetFieldValueAsString('U_Spec',self.GetFieldValueAsString('StoreCard_ID.Specification'));
end;

begin
end.