
{
Umožňuje ovlivnit validaci.
}
{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode=self.getfieldcode('RowType') then begin
      if {(self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1F30000101')
       or} (self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1130000101')
      then
      self.SetFieldValueAsString('IncomeType_ID','DC10000101');
  
  end;
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  {if not(AnsiRightStr(self.GetFieldValueAsString('BusOrder_ID.Code'),1)='J') then begin
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1Z20000101' then self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='2Z20000101' then self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='3Z20000101' then self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1230000101' then self.setfieldvalueasstring('Division_id','V000000101');
  end;}

  // nové nastavení
  {
  •	podzakázka A, B, C = středisko 100
  •	podzakázka D = středisko 101
  •	podzakázka E = středisko 102}
   if AnsiRightStr(self.GetFieldValueAsString('BusOrder_ID.Code'),1) in ['A','B','C'] then self.setfieldvalueasstring('Division_id','2Z80000101');
   if AnsiRightStr(self.GetFieldValueAsString('BusOrder_ID.Code'),1) in ['D'] then self.setfieldvalueasstring('Division_id','3Z80000101');
   if AnsiRightStr(self.GetFieldValueAsString('BusOrder_ID.Code'),1) in ['E'] then self.setfieldvalueasstring('Division_id','4Z80000101');


end;

begin
end.