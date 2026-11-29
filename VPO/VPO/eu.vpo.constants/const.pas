const
 cRootPath01='\\dom.vpo.local\';
 cRootPath02='\\term00.vpo.local\';




{GetDir}

function GetDir(AReportHelper:TNxQRScriptHelper;cRootPath:String):String;
begin
  if cRootPath='01' then Result:=cRootPath01;
end;

begin
end.