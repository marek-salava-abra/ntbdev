

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('UnitPrice')) and (self.GetFieldValueAsFloat('UnitPrice')=0) then begin
    self.SetFieldValueAsFloat('TotalPrice',0);
  end;
end;

begin
end.