procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsDateTime('X_date',date);
  self.SetFieldValueAsString('Code',GetCode(self.ObjectSpace,date));
end;

{
Vyvolává se po fyzickém vymazání vlastního objektu z databáze.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i:integer;
begin
 mList:=TStringList.create;
 self.ObjectSpace.SQLSelect(format('select id from receivedorders2 where X_Davka_ID=''%s'' ',[self.OID]),mList);
 if mList.Count>0 then begin
   for i:=0 to mlist.Count-1 do begin
     mBO:=self.ObjectSpace.CreateObject(Class_ReceivedOrderRow);
     mBO.Load(mlist.strings[i],nil);
     mbo.SetFieldValueAsString('X_davka_ID','');
     mbo.SetFieldValueAsString('BusOrder_ID','');
     mbo.save;
     mbo.free;
   end;
 end;
end;

function GetCode(var mOS:TNxCustomObjectSpace;var mDate:TDate):string;
var
 mList:tstringlist;
 mYear, mMonth,mDay:Word;
 mCode:string;
begin
  decodedate(mdate,mYear,mMonth, mDay);
  mList:=TStringList.create;
  mOS.SQLSelect(format('Select code from defrolldata where clsid=''2OW0D2JQZH441AE0FA0A0GKZ4K'' and code like ''%s'' order by code desc', [AnsiRightStr(inttostr(mYear),2)+'_____']), mlist);
  if mlist.count>0 then begin
   mCode:=inttostr(StrToInt(mlist.strings[0])+1);
  end;
  if mList.count=0 then mCode:=AnsiRightStr(inttostr(mYear),2)+'00001';
  Result:=mCode;
end;



begin
end.