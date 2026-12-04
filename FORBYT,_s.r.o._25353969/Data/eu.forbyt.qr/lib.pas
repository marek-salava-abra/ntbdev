
{GetDate}

function GetDate(AReportHelper:TNxQRScriptHelper;BOD_ID:String):Extended;
var
 mList: TStringList;
 mBO:TNxCustomBusinessObject;
begin
  Result:=0;
  if not(NxIsEmptyOID(BOD_ID)) then begin
     mList:=TStringList.Create;
     AReportHelper.ObjectSpace.SQLSelect(format('Select parent_id from issuedinvoices2 where provide_id=''%s'' ',[BOD_ID]),mList);
     if mList.count>0 then begin
      mbo:=AReportHelper.ObjectSpace.CreateObject(Class_IssuedInvoice);
      mBo.Load(mlist.Strings[0],nil);
      Result:=mbo.GetFieldValueAsFloat('U_datum_objednavky');
      mbo.free;
     end;
  end;
end;

begin
end.