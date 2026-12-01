{
Vyvolává se po vyplnění výstupního řádku dokladu z vstupního řádku dokladu importovacím managerem
}
procedure AfterFillOutputRowFromInputRow_Hook(Self: TNxDocumentImportManager; AnInputRow: TNxCustomBusinessObject; aOutputRow: TNxCustomBusinessObject);
begin
     if NxIsEmptyOID(AnInputRow.getFieldValueAsString('X_ProvideRow_ID')) then begin
             aOutputRow.SetFieldValueAsString('X_ProvideRow_ID',AnInputRow.oid);
     end else begin
             aOutputRow.SetFieldValueAsString('X_ProvideRow_ID',AnInputRow.getFieldValueAsString('X_ProvideRow_ID'));
     end;
end;

begin
end.