{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  if self.InputDocuments[0].GetFieldValueAsString('DocQueue_ID.Code')='OPE' then begin
    self.OutputDocument.SetFieldValueAsString('VarSymbol',self.InputDocuments[0].GetFieldValueAsString('ExternalNumber'));
  end;
end;

begin
end.