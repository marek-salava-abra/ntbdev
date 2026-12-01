

{
Vyvolává se po vyplnění výstupního řádku dokladu z vstupního řádku dokladu importovacím managerem
}
{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
   // if (self.InputDocument.GetFieldValueAsString('U_PrintLink')<>'') then self.OutputDocument.SetFieldValueAsString('U_PrintLink',self.InputDocument.GetFieldValueAsString('U_PrintLink'));
   // if (self.InputDocument.GetFieldValueAsString('X_poznamka')<>'') then self.OutputDocument.SetFieldValueAsString('X_poznamka',self.InputDocument.GetFieldValueAsString('X_poznamka'));
    //self.OutputDocument.SetFieldValueAsBoolean('WithPrices',false);

end;

procedure AfterFillOutputRowFromInputRow_Hook(Self: TNxDocumentImportManager; AnInputRow: TNxCustomBusinessObject; aOutputRow: TNxCustomBusinessObject);
begin
   if aOutputRow.GetFieldValueAsString('Parent_id.Docqueue_ID')='7B10000101' then begin
      aOutputRow.SetFieldValueAsString('Store_ID','1120000101');
      aOutputRow.SetFieldValueAsString('Division_ID','6700000101');
   end;


   if not NxIsEmptyOID(aOutputRow.GetFieldValueAsString('Parent_id.Docqueue_ID.X_Store_ID')) then aOutputRow.SetFieldValueAsString('Store_ID',aOutputRow.GetFieldValueAsString('Parent_id.Docqueue_ID.X_Store_ID'));
   if not NxIsEmptyOID(aOutputRow.GetFieldValueAsString('Parent_id.Docqueue_ID.X_STREDISKO')) then aOutputRow.SetFieldValueAsString('Division_ID',aOutputRow.GetFieldValueAsString('Parent_id.Docqueue_ID.X_STREDISKO'));

  // if not NxIsBlank(aOutputRow.GetFieldValueAsString('Parent_id.U_PrintLink')) then
  //           aOutputRow.SetFieldValueAsString('Parent_id.U_PrintLink',AnInputRow.GetFieldValueAsString('Parent_id.U_PrintLink'));




end;

begin
end.