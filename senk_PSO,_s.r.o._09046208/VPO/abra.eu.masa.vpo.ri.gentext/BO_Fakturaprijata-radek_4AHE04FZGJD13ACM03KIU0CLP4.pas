{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
if AFieldCode=self.getFieldCode('ExpenseType_id') then
begin
if (self.GetFieldValueAsString('text')='') and not (NxIsSystemOID(self.GetFieldValueAsString('ExpenseType_id'))) then self.SetFieldValueAsString('Text',self.GetMonikerForFieldCode(self.GetFieldCode('ExpenseType_id')).BusinessObject.GetFieldValueAsString('U_text'));
end;
end;

begin
end.