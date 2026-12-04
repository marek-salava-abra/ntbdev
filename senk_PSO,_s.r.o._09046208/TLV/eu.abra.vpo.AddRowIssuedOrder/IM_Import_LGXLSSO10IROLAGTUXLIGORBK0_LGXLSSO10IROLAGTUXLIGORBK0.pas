{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
var
 mFirstRowBO:TNxCustomBusinessObject;
 i:integer;
begin
  for i:=0 to self.InputDocument.GetLoadedCollectionMonikerForFieldCode(self.InputDocument.GetFieldCode('Rows')).Count-1 do begin
    mFirstRowBO:=self.inputDocument.GetLoadedCollectionMonikerForFieldCode(self.inputDocument.GetFieldCode('Rows')).BusinessObject[i];

  end;
  if Assigned(mFirstRowBO) then begin
     if mFirstRowBO.GetFieldValueAsBoolean('Division_ID.U_fransiza') then Self.OutputDocument.SetFieldValueAsString('Firm_id',mFirstRowBO.GetFieldValueAsString('Division_ID.U_firm_id'));
  end;
end;

begin
end.