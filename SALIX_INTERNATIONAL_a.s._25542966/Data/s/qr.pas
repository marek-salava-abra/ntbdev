
{KHDPH}

function KHDPH(AReportHelper:TNxQRScriptHelper;var VarSymbol:String;var mDate:TDate):String;
Var
 mList:TStringList;
begin
 Result:='';
 mList:=TstringList.create;
 //NxShowSimpleMessage(inttostr(trunc(mdate)),nil);
 AReportHelper.ObjectSpace.SQLSelect(Format('select x_kendrioncislo from issuedinvoices where varsymbol=''%s'' and vatdate$date=''%s'' ',[VarSymbol,inttostr(trunc(mdate)) ]),mList);
 //NxShowSimpleMessage(Format('select x_kendrioncislo from issuedinvoices where varsymbol=''%s'' and vatdate$date=''%s'' ',[VarSymbol,inttostr(trunc(mdate)) ]),nil);
 if mList.count>0 then Result:=NxSearchReplace(mList.strings[0],'"','',[srall]);
 mlist.Free;

end;
function KHDPH2(AReportHelper:TNxQRScriptHelper;var VarSymbol:String;var mDate:TDate):String;
Var
 mList:TStringList;
begin
 Result:='';
 mList:=TstringList.create;
 //NxShowSimpleMessage(inttostr(trunc(mdate)),nil);
 AReportHelper.ObjectSpace.SQLSelect(Format('select x_kendrioncislo from issuedinvoices where ordnumber=%s and vatdate$date=''%s'' ',[VarSymbol,inttostr(trunc(mdate)) ]),mList);
 //NxShowSimpleMessage(Format('select x_kendrioncislo from issuedinvoices where varsymbol=''%s'' and vatdate$date=''%s'' ',[VarSymbol,inttostr(trunc(mdate)) ]),nil);
 if mList.count>0 then Result:=NxSearchReplace(mList.strings[0],'"','',[srall]);
 mlist.Free;

end;

function Ord(AReportHelper:TNxQRScriptHelper;var Order_ID:String):String;
Var
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
  if not(NxIsEmptyOID(Order_ID)) then begin
    mbo:=AReportHelper.ObjectSpace.CreateObject(Class_IssuedOrder);
    mbo.Load(Order_ID,nil);
    Result:=mbo.DisplayName;
  end;
end;

begin
end.