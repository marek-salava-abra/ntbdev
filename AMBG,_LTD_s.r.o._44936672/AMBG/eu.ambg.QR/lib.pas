function GetPath(AReportHelper:TNxQRScriptHelper):String;
begin
  Result:='datamax';
  if NxGetComputerName in ['NB14','NB15','NB17','NB19','PC07','PC10','PC12','PC14','PC15','PC17','PC18','PC19'] then Result:='zebra';
end;

function GetTime(AReportHelper:TNxQRScriptHelper;mActivity_ID:String):Extended;
var
 mBO:TNxCustomBusinessObject;
begin
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_CRMActivity);
  mbo.load(mActivity_ID,nil);
  Result:=mbo.GetFieldValueAsFloat('U_WorkTime');
  mbo.free;
end;



begin
end.