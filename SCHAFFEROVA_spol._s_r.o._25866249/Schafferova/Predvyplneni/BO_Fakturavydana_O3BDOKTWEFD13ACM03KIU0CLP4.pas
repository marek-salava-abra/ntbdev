{
Vyvolává se při předvyplňování hodnot daného objektu.
}

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  if (osNew in Self.State) and (Self.GetFieldValueAsString('DocQueue_ID') = 'BF90000101') then begin
    Self.SetFieldValueAsString('ConstSymbol_ID', '0000308000'); //308
    Self.SetFieldValueAsString('TransportationType_ID', '3000000102'); // D - dodavatelem
  end;
end;


{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (osNew in Self.State) and (AFieldCode = Self.GetFieldCode('DocQueue_ID')) and (AValue.AsString <> AOriginalValue.AsString) then begin
    if Self.GetFieldValueAsString('DocQueue_ID') = 'BF90000101' then begin
      Self.SetFieldValueAsString('ConstSymbol_ID', '0000308000'); //308
      Self.SetFieldValueAsString('TransportationType_ID', '3000000102'); // D - dodavatelem
    end;
  end;
end;

begin
end.