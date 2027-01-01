{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode=self.GetFieldCode('DocQueue_ID') then begin
     if self.GetFieldValueAsString('DocQueue_ID.Code')='OPK' then self.SetFieldValueAsBoolean('Closed',true);

  end;
end;

begin
end.