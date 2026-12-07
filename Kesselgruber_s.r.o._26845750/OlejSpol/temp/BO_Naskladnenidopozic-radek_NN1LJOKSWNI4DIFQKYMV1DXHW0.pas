{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
 // if AFieldCode=self.GetFieldCode('StorePosition_ID') then begin
 //   self.SetFieldValueAsFloat('InPositionQuantity',self.GetFieldValueAsFloat('RestQuantity'));
 // end;
end;

begin
end.