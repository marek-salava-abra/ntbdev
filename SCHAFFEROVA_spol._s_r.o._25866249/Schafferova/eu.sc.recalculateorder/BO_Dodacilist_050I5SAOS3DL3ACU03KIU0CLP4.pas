uses '.lib';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mResult:string;
begin
 mList:=TStringList.Create;
 self.ObjectSpace.SQLSelect('Select distinct provide_id from storedocuments2 where parent_id='+QuotedStr(self.OID),mList);
 if mlist.count>0 then begin
   try
    for i:=0 to mList.count-1 do begin
      mBO:=self.ObjectSpace.CreateObject(Class_ReceivedOrder);
      mBO.Load(mlist.strings[i],nil);
      mResult:=RecalculateObject(mBO);
      mBO.Free;
    end;
   except

   end;
 end;
end;

begin
end.