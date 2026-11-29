procedure DeleteHidden (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i:integer;
begin
  mList:=TStringList.Create;
  OS.SQLSelect('Select id from storecards where hidden=''A'' ', mList);
  if mlist.count>0 then begin
    //try delete
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.