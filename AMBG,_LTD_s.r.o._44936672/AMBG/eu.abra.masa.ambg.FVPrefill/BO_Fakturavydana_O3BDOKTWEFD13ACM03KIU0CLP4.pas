{
Vyvolává se při předvyplňování hodnot daného objektu.
}
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mRows: TNxCustomBusinessMonikerCollection;
  i: Integer;
  mRow: TNxCustomBusinessObject;
  mCounter: Extended;
begin
  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('rows'));
  if mRows.Count > 0 then begin
    mCounter:=0;
    for i:=0 to mRows.Count - 1 do begin
      mRow:=mRows.BusinessObject[i];
      if mRow.GetFieldValueAsInteger('rowtype') = 3 then begin
        if not (mRow.GetFieldValueAsString('Store_ID') in ['1000000101','1U70000101']) then begin
          mCounter:=mCounter+mRow.GetFieldValueAsFloat('quantity');
        end;
      end;
    end;

    self.SetFieldValueAsFloat('U_OSPCS2', mCounter);
  end;
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.setfieldvalueasstring('DocQueue_ID','4000000101');
end;



begin
end.