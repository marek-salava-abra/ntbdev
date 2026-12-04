{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 mOrderBO:TNxCustomBusinessObject;
 i:Integer;
begin
  if not(NxIsEmptyOID(self.GetFieldValueAsString('ReceivedOrder_ID'))) then begin
    mOrderBO:=self.ObjectSpace.CreateObject(Class_ReceivedOrder);
    mOrderBO.Load(self.GetFieldValueAsString('ReceivedOrder_ID'),nil);
    if mOrderBO.GetFieldValueAsString('DocQueue_ID.Code')='OP' then begin
      mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
      for i:=0 to mRows.Count-1 do begin
         if mrows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then mrows.BusinessObject[i].MarkForDelete;
         if mrows.BusinessObject[i].GetFieldValueAsInteger('RowType')=2 then mrows.BusinessObject[i].MarkForDelete;
         if mrows.BusinessObject[i].GetFieldValueAsInteger('RowType')=1 then mrows.BusinessObject[i].MarkForDelete;
      end;
    end;
  end;
end;

begin
end.