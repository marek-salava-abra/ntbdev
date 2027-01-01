{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:Integer;
 mBool:Boolean;
begin
   if not(self.GetFieldValueAsBoolean('Closed')) then begin
   //mBool:=True;
   mRows:=self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
   for i:=0 to mrows.CountOfNotDeleted-1 do begin
    if mRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then begin
      if mrows.BusinessObject[i].GetFieldValueAsFloat('Quantity')>mrows.BusinessObject[i].GetFieldValueAsFloat('DeliveredQuantity') then mBool:=False;
    end;
   end;
   self.SetFieldValueAsBoolean('Closed',mBool);
   end;
end;

begin
end.