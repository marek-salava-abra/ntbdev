procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '###Smaže Rezervace###';
  mAction.Hint := 'Smaže nepřipojené rezervace';
  mAction.Category := 'tabList';
  mAction.OnExecute := @DelRes;
end;

Procedure DelRes(sender:TComponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 mOS:TNxCustomObjectSpace;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=TStringList.Create;
 mOS.SQLSelect('select ID from reservations where not(owner_id in (select id from receivedorders2)) and ownerkind=0 and datefrom$date>45000', mList);
 if mList.Count=0 then NxShowSimpleMessage('Nejsou volné rezrevace',mSite);
 if mlist.Count>0 then begin
    mOS.SQLExecute('Delete from reservations where not(owner_id in (select id from receivedorders2)) and ownerkind=0 and datefrom$date>45000');
    NxShowSimpleMessage('Odstranil jsem '+IntToStr(mList.count)+' rezervací',msite);
 end;
end;

begin
end.