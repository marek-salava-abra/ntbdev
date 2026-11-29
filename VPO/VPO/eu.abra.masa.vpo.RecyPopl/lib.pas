procedure RemoveEmpty(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:tstringlist;
 mBO:TNxCustomBusinessObject;
 i:integer;
 mMessage:string;
begin
  mList:=TStringList.create;
  os.SQLSelect('select d.id from defrolldata d left join receivedorders2 ro2 on ro2.id=d.X_parent_id where d.clsid=''B4RUTE2AI5NOT343YRUXJEJ5PS'' and ro2.id is null',mList);
  if mList.Count>0 then begin
    mMessage:='Smazal jsem '+IntToStr(mlist.Count)+' záznamů';
    for i:=0 to mList.count-1 do begin
       mBO:=OS.CreateObject('B4RUTE2AI5NOT343YRUXJEJ5PS');
       mbo.Load(mlist.Strings[i],nil);
       mbo.delete;
    end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

begin
end.