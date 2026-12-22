{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
 if NxIsBlank(self.OutputDocument.GetFieldValueAsString('U_SMSNotifikace')) then
  self.OutputDocument.SetFieldValueAsString('U_SMSNotifikace', self.outputdocument.GetFieldValueAsString('Firm_ID.X_SMSNotifikace'));
end;

begin
end.