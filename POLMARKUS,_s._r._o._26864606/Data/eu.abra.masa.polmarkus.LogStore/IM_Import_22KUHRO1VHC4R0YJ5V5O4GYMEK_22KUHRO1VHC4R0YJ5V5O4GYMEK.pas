uses '.lib';

procedure AfterFillOptputRows_Hook(Self: TNxDocumentImportManager);

begin
  if self.InputDocuments[0].GetFieldValueAsString('DocQueue_ID.Code')='OP' then ComplementAfterImport(TNxHeaderBusinessObject(Self.OutputDocument));
end;

begin
end.