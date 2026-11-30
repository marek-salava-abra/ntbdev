
{GetActName}

function GetActName(AReportHelper:TNxQRScriptHelper;Revision_ID:String):String;
var
 mBO:TNxCustomBusinessObject;
 mList:TStringList;
begin
  Result:='';
  try
    mList:=TStringList.create;
    if not(NxIsEmptyOID(Revision_ID)) then begin
       AReportHelper.ObjectSpace.SQLSelect(format('select id from crmactivities where x_revision_id=''%s'' and status=1 ',[Revision_ID]),mList);
       if mList.count>0 then begin
         mBO:=AReportHelper.ObjectSpace.CreateObject(Class_CRMActivity);
         mBO.load(mlist.strings[0],nil);
         Result:=mbo.DisplayName;
         mbo.Free;
       end;
    end;
  finally
   mList.free;
  end;
end;

begin
end.