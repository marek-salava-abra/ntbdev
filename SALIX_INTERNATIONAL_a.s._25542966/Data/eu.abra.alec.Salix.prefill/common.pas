procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (Self.HasField('StoreCard_ID')) and (Self.GetFieldValueAsBoolean('StoreCard_ID.X_Discontinued') = True) then begin
    Self.AddValidateError(Self.GetFieldCode('StoreCard_ID'),'Tato skladová karta je označena jako nepoužívaná!');
    AResult := False;
  end;
  if (Self.CLSID = 'QUKRMP2B4GN41IJGBQOQGY1GEC') or (Self.CLSID = '05CPMINJW3DL342X01C0CX3FCC') or (Self.CLSID = '0H0I5SAOS3DL3ACU03KIU0CLP4') or (Self.CLSID = 'OBBDOKTWEFD13ACM03KIU0CLP4') then begin //NV, OP, DL, FV
    if NxIsEmptyOID(Self.GetFieldValueAsString('BusOrder_ID')) and (not(NxIsEmptyOID(Self.GetFieldValueAsString('Parent_ID.Firm_ID.X_BusOrder_ID')))) then begin
      Self.SetFieldValueAsString('BusOrder_ID', Self.GetFieldValueAsString('Parent_ID.Firm_ID.X_BusOrder_ID'));
    end;
  end;
end;

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode = Self.GetFieldCode('StoreCard_ID')) and (Avalue.AsString <> AOriginalValue.AsString) and (Self.GetFieldValueAsBoolean('StoreCard_ID.X_Discontinued') = true) then begin
    Self.AddValidateError(Self.GetFieldCode('StoreCard_ID'),'Tato skladová karta je označena jako nepoužívaná!');
  end;
end;


{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  if (Self.CLSID = 'QUKRMP2B4GN41IJGBQOQGY1GEC') or (Self.CLSID = '05CPMINJW3DL342X01C0CX3FCC') or (Self.CLSID = '0H0I5SAOS3DL3ACU03KIU0CLP4') or (Self.CLSID = 'OBBDOKTWEFD13ACM03KIU0CLP4') then begin //NV, OP, DL, FV
    Self.SetFieldValueAsString('BusOrder_ID', Self.GetFieldValueAsString('Parent_ID.Firm_ID.X_BusOrder_ID'));
  end;
end;


begin
end.