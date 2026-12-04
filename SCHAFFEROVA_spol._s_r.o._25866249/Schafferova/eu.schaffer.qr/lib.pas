
{GetRights}

function GetRights(var AReportHelper:TNxQRScriptHelper;var mUser_ID:string):Boolean;
var
 mUser:TNxCustomBusinessObject;
begin
  Result:=false;
  try
  mUser:=AReportHelper.ObjectSpace.CreateObject(Class_SecurityUser);
  mUser.Load(mUser_ID,nil);
  if muser.GetFieldValueAsBoolean('U_NC') then Result:=true;
  mUser.Free;
  except
  end;
end;

begin
end.