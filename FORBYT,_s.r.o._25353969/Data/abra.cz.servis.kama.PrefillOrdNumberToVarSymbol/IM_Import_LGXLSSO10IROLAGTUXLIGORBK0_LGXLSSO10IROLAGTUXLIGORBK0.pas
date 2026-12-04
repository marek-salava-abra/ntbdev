

{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  if Self.SelectedHeader.GetFieldValueAsString('DocQueue_ID')='E110000101' then
    Self.OutputDocument.SetFieldValueAsString('VarSymbol', (Self.SelectedHeader.GetFieldValueAsString('ExternalNumber')));
end;

begin
end.