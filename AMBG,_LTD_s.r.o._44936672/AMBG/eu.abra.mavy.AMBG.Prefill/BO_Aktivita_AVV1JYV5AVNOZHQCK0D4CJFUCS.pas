{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode = Self.GetFieldCode('Firm_ID')) and (AValue.AsString <> AOriginalValue.AsString) then begin
    if not NxIsEmptyOID(Self.GetFieldValueAsString('Firm_ID.Currency_ID')) then
      Self.SetFieldValueAsString('X_CODCurrency_ID', Self.GetFieldValueAsString('Firm_ID.Currency_ID'));
  end;
end;

begin
end.