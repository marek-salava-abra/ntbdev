{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows, mAddCosts:TNxCustomBusinessMonikerCollection;
 mRowBO, mAddCostsBO:TNxCustomBusinessObject;
 i, j:Integer;
 mChange:Boolean;
begin
  mChange:=False;
  if self.GetFieldValueAsDateTime('DocDate$Date')>42886 then begin
     mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
     for i:=0 to mRows.CountOfNotDeleted-1 do begin
       mRowBO:=mRows.BusinessObject[i];
           if mRowBO.GetFieldValueAsFloat('AdditionalCosts_ID.SpendingTaxTariff')>0 then mChange:=True;


     end;

  end;
  if mChange then self.SetFieldValueAsString('AccPresetDef_ID','2N00000101');
end;

begin
end.