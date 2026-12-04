{
Vyvolává se po vyplnění výstupního řádku dokladu z vstupního řádku dokladu importovacím managerem
}
procedure AfterFillOutputRowFromInputRow_Hook(Self: TNxDocumentImportManager; AInputRow: TNxCustomBusinessObject; aOutputRow: TNxCustomBusinessObject);
begin
  if aOutputRow.GetFieldValueAsString('Parent_ID.DocQueue_ID')='2H30000101' then begin
      aOutputRow.SetFieldValueAsFloat('UnitPrice',AInputRow.GetFieldValueAsFloat('U_CostPrice'));

  end;
end;

begin
end.