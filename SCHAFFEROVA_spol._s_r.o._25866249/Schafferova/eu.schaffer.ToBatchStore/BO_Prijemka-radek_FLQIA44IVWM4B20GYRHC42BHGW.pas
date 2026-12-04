

procedure _BeforeSave_PreHook(Self: TNxCustomBusinessObject);
begin
  if (osNew in self.state) and NxIsEmptyOID(self.GetFieldValueAsString('BusTransaction_ID')) then self.SetFieldValueAsString('BusTransaction_ID','9000000102');
end;


{
Vyvolává se při předvyplňování hodnot daného objektu.
}
{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Store_ID')) and (AValue.AsString='6510000101') then self.SetFieldValueAsString('BusTransaction_ID','9000000102');
  if (AFieldCode=self.GetFieldCode('Store_ID')) and (AValue.AsString='6540000101') then self.SetFieldValueAsString('BusTransaction_ID','9000000102');
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  if self.GetFieldValueAsString('Parent_ID.DocQueue_ID.code')='PRLCT' then self.SetFieldValueAsString('BusTransaction_ID','9000000102');
  if self.GetFieldValueAsString('Parent_ID.DocQueue_ID.code')='PRSCT' then self.SetFieldValueAsString('BusTransaction_ID','9000000102');
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (osNew in self.state) and NxIsEmptyOID(self.GetFieldValueAsString('BusTransaction_ID')) then self.SetFieldValueAsString('BusTransaction_ID','9000000102');
end;

begin
end.