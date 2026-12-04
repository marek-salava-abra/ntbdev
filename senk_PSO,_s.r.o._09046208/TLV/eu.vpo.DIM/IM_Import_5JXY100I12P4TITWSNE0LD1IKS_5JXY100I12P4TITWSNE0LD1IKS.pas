{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  if NxLeft(self.OutputDocument.GetFieldValueAsString('Description'),14)='smlouva obchod' then
     self.OutputDocument.SetFieldValueAsString('Description','');
end;

begin
end.