{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  if self.InputDocument.GetFieldValueAsString('DocQueue_ID.Code')='OP' then
  self.OutputDocument.SetFieldValueAsDateTime('DueDate$Date',Date+7);
end;

begin
end.