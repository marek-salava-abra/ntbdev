

{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:Integer;
begin
  if (osNew in self.State) and (NxGetActualUserID_1(self)='AUTO000000') then begin
   mRows:=self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
   if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.X_BusTransaction_ID'))) then begin
     for i:=0 to mRows.count-1 do begin
      mRows.BusinessObject[i].SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('Firm_ID.X_BusTransaction_ID'));
     end;
   end;
   if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.DealerCategory_ID.X_BusOrder_ID'))) then begin
     for i:=0 to mRows.count-1 do begin
       // if mRows.BusinessObject[i].GetFieldValueAsString('BusOrder_ID')='1000000101' then
          mRows.BusinessObject[i].SetFieldValueAsString('BusOrder_ID',self.GetFieldValueAsString('Firm_ID.DealerCategory_ID.X_BusOrder_ID'));
     end;
   end;
  end;
end;

begin
end.