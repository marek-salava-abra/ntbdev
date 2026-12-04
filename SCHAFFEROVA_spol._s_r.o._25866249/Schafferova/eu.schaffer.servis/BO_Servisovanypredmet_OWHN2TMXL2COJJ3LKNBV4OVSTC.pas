{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  if osNew in Self.State then begin
    self.SetFieldValueAsString('X_BTKForm_ID', '3YK1000101');
  end;
end;

{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if osNew in Self.State then
    Self.SetFieldValueAsDateTime('X_CreatedAt$DATE', now);
end;

begin
end.