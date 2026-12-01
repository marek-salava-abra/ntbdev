{
Vyvoláva sa po zmene každej položky. A to len, pokiaľ k tejto zmene nedochádza vďaka načítaniu objektu z databázy alebo vďaka vytváraniu kópie.
}

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
const
  cDOCQUEUE_ID_SPVM = 'H7N1000101';
  cDOCQUEUE_ID_SPPT = 'G7N1000101';
  cDELIVERY_TERMS_ID_DAP = 'G000000000';
begin
  if (AFieldCode = Self.GetFieldCode('DocQueue_ID')) and (AValue.AsString <> AOriginalValue.AsString) then
  begin
    if (Self.GetFieldValueAsString('DocQueue_ID') in [cDOCQUEUE_ID_SPVM, cDOCQUEUE_ID_SPPT]) and (Self.GetFieldValueAsInteger('TradeType') > 1) then
      Self.SetFieldValueAsString('IntrastatDeliveryTerm_ID', cDELIVERY_TERMS_ID_DAP);
  end;

  if (AFieldCode = Self.GetFieldCode('TradeType')) and (AValue.AsInteger <> AOriginalValue.AsInteger) and (Self.GetFieldValueAsInteger('TradeType') in [2,4,5]) then
  begin
    if Self.GetFieldValueAsString('DocQueue_ID') in [cDOCQUEUE_ID_SPVM, cDOCQUEUE_ID_SPPT] then
      Self.SetFieldValueAsString('IntrastatDeliveryTerm_ID', cDELIVERY_TERMS_ID_DAP);
  end;
end;


{
Umožňuje ovplyvniť validáciu.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
const
  cDOCQUEUE_ID_SPVM = 'H7N1000101';
  cDOCQUEUE_ID_SPPT = 'G7N1000101';
  cDELIVERY_TERMS_ID_DAP = 'G000000000';
begin
  if (Self.GetFieldValueAsInteger('TradeType') in [2, 4, 5]) then
  begin
    if Self.GetFieldValueAsString('DocQueue_ID') in [cDOCQUEUE_ID_SPVM, cDOCQUEUE_ID_SPPT] then
      Self.SetFieldValueAsString('IntrastatDeliveryTerm_ID', cDELIVERY_TERMS_ID_DAP);
  end;
end;

begin
end.