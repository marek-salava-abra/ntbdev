procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  self.OutputDocument.SetFieldValueAsString('FirmOffice_ID',self.InputDocuments[0].GetFieldValueAsString('FirmOffice_ID'));
end;

begin
end.