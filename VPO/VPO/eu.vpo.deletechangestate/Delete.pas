procedure RemoveState (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var
 mSQL:String;
 mList:TStringList;
 i, mListcount:Integer;
 mBO:TNxCustomBusinessObject;
begin
  try
   mSQL:='Select id from defrolldata where clsid=''B2RSLK5ZTMVO5GMYNB3V1NURHC'' and (x_busorder_id not in (select id from busorders where hidden=''N'')) ';
   mList:=TStringList.create;
   os.SQLSelect(mSQL,mList);
    mListcount:=mList.count;
     for i:=0 to mList.Count-1 do begin
       mBO:=os.CreateObject('B2RSLK5ZTMVO5GMYNB3V1NURHC');
       mbo.Load(mList.strings[i],nil);
       mbo.Delete;
       mbo.Free;

     end;
  finally
   mlist.Free;
  end;

  Success := True;
  LogInfoStr := 'Smazáno '+IntToStr(mListcount)+' záznamů';
end;

begin
end.