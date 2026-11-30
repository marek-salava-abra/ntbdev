function CreateOrUpdateActivity(AOS:TNxCustomObjectSpace;aActQueue_ID, aBusOrder_ID, aFirm_ID, aRole_ID, aDivision_ID:String): Boolean;
Var
 mActivity:TNxCustomBusinessObject;
 mList:TStringList;
begin
 Result:=True;
 mList:=TStringList.create;
 AOS.SQLSelect(Format('Select id from CRMACTIVITIES where actqueue_id=''%s'' and BusOrder_ID=''%s'' ',[aActQueue_ID,aBusOrder_ID]),mList);
 Try
  if mList.count=0 then begin
     mActivity:=AOS.CreateObject(Class_CRMActivity);
     mActivity.New;
     mActivity.Prefill;
     mActivity.SetFieldValueAsString('ActivityArea_ID','1000000101');
     mActivity.SetFieldValueAsString('ActivityType_ID','1210000101');
     mActivity.SetFieldValueAsString('ActQueue_ID',aActQueue_ID);
     mActivity.SetFieldValueAsString('SolverRole_ID',aRole_ID);
     mActivity.SetFieldValueAsString('BusOrder_ID',aBusOrder_ID);
     mActivity.SetFieldValueAsString('Firm_ID',aFirm_ID);
     mActivity.SetFieldValueAsString('Division_ID',aDivision_ID);
     mActivity.Save;
     mActivity.free;
  end;
 Except
  Result:=False;
 end;
end;

begin
end.