{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsDateTime('ExpirationDate$DATE', StrToDate('01.01.2100'));
end;

begin
end.