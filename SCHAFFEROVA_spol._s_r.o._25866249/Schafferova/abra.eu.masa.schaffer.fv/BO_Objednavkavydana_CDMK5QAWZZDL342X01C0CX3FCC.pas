

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=Self.GetFieldCode('DocQueue_ID')) then begin
  if self.GetFieldValueAsString('Docqueue_ID')='AR00000101' then
  begin
  self.SetFieldValueasInteger('tradetype',6);
  {self.SetFieldValueAsString('country_id','00000SK000');}
  end;
  end;
  if (AFieldCode=Self.GetFieldCode('Firm_ID')) and (self.GetFieldValueAsString('DocQueue_ID')='AR00000101') then
  self.SetFieldValueAsString('country_id',self.GetMonikerForFieldCode(self.getfieldcode('firm_id')).BusinessObject.GetFieldValueAsString('VATCountry_ID'));
  
end;




{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
 if self.GetFieldValueAsString('Docqueue_ID')='AR00000101' then
  begin
  self.SetFieldValueasInteger('tradetype',6);
  self.SetFieldValueAsString('country_id',self.GetMonikerForFieldCode(self.getfieldcode('firm_id')).BusinessObject.GetFieldValueAsString('VATCountry_ID'));
  end;
end;

begin
end.
