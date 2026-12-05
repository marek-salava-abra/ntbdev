{
Vyvolává se po vyplnění řádků výstupního dokladu importovacím managerem
}
procedure AfterFillOptputRows_Hook(Self: TNxDocumentImportManager);
var
  i : integer;
  mRows : TNxCustomBusinessMonikerCollection;
  mRow : TNxCustomBusinessObject;
begin
    mRows := Self.OutputDocument.GetLoadedCollectionMonikerForFieldCode(Self.OutputDocument.GetFieldCode('ROws'));
    for i := mRows.Count-1 downto 0 do begin
      mRow := mRows.BusinessObject[i];
      if mRow.GetFieldValueAsBoolean('U_Container') then
        mRow.MarkForDelete;
    end;
end;

begin
end.