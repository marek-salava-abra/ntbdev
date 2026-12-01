{
Vyvoláva sa po vyplnení hlavičky výstupného dokladu importovacím managerom
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  self.OutputDocument.SetFieldValueAsString('Description', self.InputDocuments[0].getFieldValueAsString('Description'));
end;

begin
end.