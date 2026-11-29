
{GetQ}

function GetQ(AReportHelper:TNxQRScriptHelper;BusOrderID:String;MOPRCategory:String):Extended;
var
 mList:TstringList;
 mQuantity:Extended;
 mBO:TNxCustomBusinessObject;
 mSQL:String;
 i:Integer;
begin
  Result:=0;
  mQuantity:=0;
  mSQL:='Select d.id from defrolldata d left join defrolldata d2 on d2.id=d.x_mopr_id where d.x_busorder_id=''%s'' and d.clsid=''PQQWVZ0ZBST455PE3KQYYZRDCG'' and d2.x_category=''%s'' ';
  mList:=TStringList.Create;
  AReportHelper.ObjectSpace.SQLSelect(Format(mSQL,[BusOrderID,MOPRCategory]),mList);
  if mList.Count>0 then begin
     for i:=0 to mList.count-1 do begin
       mBO:=AReportHelper.ObjectSpace.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
       mBO.Load(mList.strings[i],nil);
       mQuantity:=mQuantity+mbo.GetFieldValueAsFloat('U_Quantity');
       mBO.Free

     end;
  end;
  mlist.Free;
  Result:=mQuantity;
end;

begin
end.