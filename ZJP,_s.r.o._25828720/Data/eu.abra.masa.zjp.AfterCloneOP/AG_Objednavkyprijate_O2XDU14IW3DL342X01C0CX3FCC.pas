procedure _AfterCloneRec_Hook(Self: TDynSiteForm);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  if Assigned(TDynSiteForm(self).CurrentObject) then begin
    mBO:= TDynSiteForm(self).CurrentObject;
    mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
    for i:=0 to mrows.Count-1 do begin
       mrows.BusinessObject[i].SetFieldValueAsString('BusOrder_ID','');
       mrows.BusinessObject[i].SetFieldValueAsString('X_Davka_ID','');
    end;
    TDynSiteForm(Self).ActiveDataSet.UpdateFields;
  end;
end;

begin
end.