{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
var
mRows:TNxCustomBusinessMonikerCollection;
mRow:TNxCustomBusinessObject;
begin
  if NxGetActualUserID_1(Self)='1Q00000101' then begin
   mrows:=self.GetCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
   mrow:=mrows.AddNewObject;
   mrow.SetFieldValueAsInteger('RowType',3);
   mrow.SetFieldValueAsString('Store_ID','1000000101');
   end;
end;

begin
end.