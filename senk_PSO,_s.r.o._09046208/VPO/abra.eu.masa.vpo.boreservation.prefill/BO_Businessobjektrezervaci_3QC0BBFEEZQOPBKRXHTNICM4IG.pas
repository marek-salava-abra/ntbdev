{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
if AFieldCode=self.getFieldCode('X_dateFrom') then
begin
self.SetFieldValueAsString('Code',FormatDateTime('YYYYMMDD',Self.GetFieldValueasdatetime('X_datefrom')));
end;
end;
begin
end.