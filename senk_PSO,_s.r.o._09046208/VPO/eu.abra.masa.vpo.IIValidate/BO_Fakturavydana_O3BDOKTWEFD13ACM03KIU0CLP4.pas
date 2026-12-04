{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows:TNxCustomBusinessMonikerCollection;
 mBOCount:integer;
begin
  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
  if not(NxIsEmptyOID(mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID'))) then begin
   if not(NxIsBlank(mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID.X_Cislo_smlouvy'))) then begin
    mBOCount:=self.ObjectSpace.SQLSelectFirstAsInteger(format('select count(distinct(b.ID)) from busorders b where b.X_Cislo_smlouvy=''%s'' ',[mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID.X_Cislo_smlouvy')]));
    if mBOCount>1 then begin
     NxShowSimpleMessage('Existuje více jak jedna zakázka ke smlouvě '+ mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID.X_Cislo_smlouvy'),nil);
    end;
   end;
  end;
end;

begin
end.