{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  self.OutputDocument.SetFieldValueAsDateTime('DocDate$Date',self.InputDocuments[0].GetFieldValueAsDateTime('U_Datum_dodani'));
  self.OutputDocument.SetFieldValueAsString('FirmOffice_ID',self.InputDocuments[0].GetFieldValueAsString('FirmOffice_ID'));
end;

begin
end.