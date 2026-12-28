procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := '## Zobrazí pozice ##';
    mAction.Hint := 'Zobrazí pozice se skladovou kartou';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ShowContent;

end;

Procedure ShowContent(Sender:TComponent);
var
 mList, mQuotedList:TStringList;
 i:integer;
 mSite:TSiteForm;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mList:=TStringList.Create;
 TBusRollSiteForm(mSite).List.GetSelectedId(mList);
 if mlist.count>0 then begin
    mQuotedList:=TStringList.Create;
    for i:=0 to mList.count-1 do begin
     mQuotedList.add(QuotedStr(mList.Strings[i]));
    end;
    mSite.ShowSite(Site_LogStoreContents,true,'QueryByUserDynSQLCondition;a.Storecard_ID in ('+mQuotedList.CommaText+');omezení');
 end;
end;

begin
end.