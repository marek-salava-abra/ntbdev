{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mRows: TNxCustomBusinessMonikerCollection;
  mOrderedRows: TObjectList;
  mRow: TNxCustomBusinessObject;
  mStoreID, mNotAllowedStoreIDs, mWarnings: string;
  i: Integer;
begin
  if CFxNxRuntime.NxGetEnvironmentType <> reRuntimeExe then
    Exit;

  mRows := Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
  mOrderedRows := TObjectList.Create;
  try
    mOrderedRows.OwnsObjects := False;
    mRows.FillBusinesObjectListByPosition(mOrderedRows, False);

    mWarnings := '';
    for i := 0 to mOrderedRows.Count - 1 do begin
      mRow := TNxCustomBusinessObject(mOrderedRows.Items[i]);
      mStoreID := mRow.GetFieldValueAsString('Store_ID');
      if NxIsEmptyOID(mStoreID) or NxIsEmptyOID(mRow.GetFieldValueAsString('StoreCard_ID')) then
        Continue;

      mNotAllowedStoreIDs := mRow.GetFieldValueAsString('StoreCard_ID.X_NotAllowedStoresIDs');
      while mNotAllowedStoreIDs <> '' do begin
        if SameText(Trim(NxToken(mNotAllowedStoreIDs, ';')), mStoreID) then begin
          mWarnings := mWarnings + #13#10 + 'Řádek ' + IntToStr(i + 1) +
            ', karta ' + mRow.GetFieldValueAsString('StoreCard_ID.Code') +
            ', sklad ' + mRow.GetFieldValueAsString('Store_ID.Code');
          Break;
        end;
      end;
    end;
  finally
    mOrderedRows.Free;
  end;

  if mWarnings <> '' then
    NxShowMessage('Nepovolené kombinace karet a skladů',
      'Doklad obsahuje tyto nepovolené kombinace karet a skladů.' + #13#10 + mWarnings,
      mdWarning, False, nil);
end;

begin
end.
