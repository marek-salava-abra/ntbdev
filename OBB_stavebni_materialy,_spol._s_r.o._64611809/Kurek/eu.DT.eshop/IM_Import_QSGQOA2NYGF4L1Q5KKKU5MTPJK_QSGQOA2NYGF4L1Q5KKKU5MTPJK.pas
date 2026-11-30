{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  self.OutputDocument.SetFieldValueAsString('VarSymbol',IntToStr(self.inputdocument.GetFieldValueAsInteger('Ordnumber'))+self.InputDocument.GetFieldValueAsString('Period_ID.Code'));
end;

begin
end.