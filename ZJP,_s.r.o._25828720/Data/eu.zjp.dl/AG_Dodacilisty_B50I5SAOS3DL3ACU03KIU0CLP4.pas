procedure _AfterCloneRec_Hook(Self: TDynSiteForm);
begin
  //TDynSiteForm(Self).CurrentObject.SetFieldValueAsString('TransportationType_ID','0000000000');
  TDynSiteForm(Self).ActiveDataSet.UpdateFields;
end;

procedure _PrefillObject_Hook(Self: TDynSiteForm; AObject: TNxCustomBusinessObject);
begin
  //AObject.SetFieldValueAsString('TransportationType_ID','0000000000');
end;

begin
end.