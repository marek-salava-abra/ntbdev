{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mOutputItems, mRoutines:TNxCustomBusinessMonikerCollection;
 mOIBO, mROBO:TNxCustomBusinessObject;
begin
 // if NxIsEmptyOID(self.GetFieldValueAsString('X_Workplace_ID')) then begin
     mOutputItems:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Outputs'));
     if mOutputItems.count>0 then begin
       mOIBO:=mOutputItems.BusinessObject[0];
       mRoutines:=mOIBO.GetLoadedCollectionMonikerForFieldCode(mOIBO.GetFieldCode('PLMJobOrdersRoutines'));
       if mRoutines.count>0 then begin
          self.SetFieldValueAsString('X_Workplace_ID',mRoutines.BusinessObject[0].GetFieldValueAsString('Workplace_ID'));
       end;
     end;
 // end;
end;

begin
end.