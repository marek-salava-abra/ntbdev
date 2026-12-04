
{
Umožňuje ovlivnit validaci.
}
{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode=self.getfieldcode('RowType') then begin
      if (self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1F30000101')
       or (self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1130000101')
      then
      self.SetFieldValueAsString('IncomeType_ID','DC10000101');
  
  end;
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if not(AnsiRightStr(self.GetFieldValueAsString('BusOrder_ID.Code'),1)='J') then begin
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1Z20000101' then self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='2Z20000101' then self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='3Z20000101' then self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1230000101' then self.setfieldvalueasstring('Division_id','V000000101');
  end;
end;

begin
end.