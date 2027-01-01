{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  if osNew in Self.State then Self.SetFieldValueAsInteger('CostPriceSourceType',1);
end;

begin
end.