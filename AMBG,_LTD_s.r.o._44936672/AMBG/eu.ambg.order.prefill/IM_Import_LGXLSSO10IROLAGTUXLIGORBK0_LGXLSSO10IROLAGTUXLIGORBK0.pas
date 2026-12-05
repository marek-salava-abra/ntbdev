procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  Self.OutputDocument.SetFieldValueAsString(
    'X_Note',Self.OutputDocument.GetFieldValueAsString('firm_id.note'));
end;

begin
end.