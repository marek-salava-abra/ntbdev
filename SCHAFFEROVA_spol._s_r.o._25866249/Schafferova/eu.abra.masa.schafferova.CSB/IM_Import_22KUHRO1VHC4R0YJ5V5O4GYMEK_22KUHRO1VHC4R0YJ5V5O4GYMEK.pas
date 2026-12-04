uses 'eu.abra.masa.schafferova.CSB.lib';

procedure AfterFillOptputRows_Hook(Self: TNxDocumentImportManager);

begin
  if self.InputDocuments[0].GetFieldValueAsString('DocQueue_ID.Code')='OPL' then ComplementAfterImport(TNxHeaderBusinessObject(Self.OutputDocument));
end;

begin
end.