
{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
 Self.OutputDocument.SetFieldValueAsString('VarSymbol', Self.SelectedHeader.GetFieldValueAsString('ExternalNumber'));
end;

begin
end.