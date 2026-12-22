{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mFirm_ID:string;
begin
  if osNew in self.State then begin
    if (AFieldCode=self.GetFieldCode('X_GDPR_OSOBA')) and (AOriginalValue.AsString='') and (self.GetFieldValueAsString('Firm_ID')='AAA1000000') then begin
       mFirm_ID:=self.ObjectSpace.SQLSelectFirstAsString(format('select f.id from firms f left join firmpersons fp on f.id=fp.parent_id where fp.person_id=''%s'' ',[self.GetFieldValueAsString('X_GDPR_OSOBA')]));
       if not(NxIsEmptyOID(mFirm_ID)) then begin
         self.SetFieldValueAsString('Firm_ID',mFirm_ID);
         self.SetFieldValueAsString('Person_ID',self.GetFieldValueAsString('X_GDPR_OSOBA'));
       end;
    end;
  end;
end;

begin
end.