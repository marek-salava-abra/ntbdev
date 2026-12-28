{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:Integer;
begin
  if osNew in self.State then begin
   mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
   for i:=0 to mRows.Count-1 do begin
     mrows.BusinessObject[i].SetFieldValueAsDateTime('DeliveryDate$Date', self.GetFieldValueAsDateTime('U_datum_dodani'));

   end;

  end;
end;

begin
end.