{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
begin
 if not(nxisemptyoid(self.GetFieldValueAsString('IntrastatDeliveryTerm_ID'))) then begin
   mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
   for i:=0 to mrows.count-1 do begin
     if mRows.BusinessObject[i].GetFieldValueAsFloat('TAmount')=0 then begin
       mRows.BusinessObject[i].SetFieldValueAsInteger('IntrastatStatus',0);

     end;
   end;
 end;
end;

begin
end.