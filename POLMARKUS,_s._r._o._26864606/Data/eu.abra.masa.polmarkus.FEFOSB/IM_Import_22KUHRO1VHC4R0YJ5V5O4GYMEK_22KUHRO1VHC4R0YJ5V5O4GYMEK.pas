uses 'eu.abra.masa.polmarkus.FEFOSB.lib';

procedure AfterFillOptputRows_Hook(Self: TNxDocumentImportManager);

begin
  ComplementAfterImport(TNxHeaderBusinessObject(Self.OutputDocument));
end;

begin
end.