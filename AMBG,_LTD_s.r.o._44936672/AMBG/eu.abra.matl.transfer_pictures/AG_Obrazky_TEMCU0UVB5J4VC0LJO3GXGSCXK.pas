procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction:=self.GetNewAction;
  mAction.Category:='tablist';
  mAction.Caption:='Rychlé mazání';
  mAction.Name:='quickDelete';
  mAction.OnExecute:=@DeleteFast;
end;

procedure DeleteFast(sender:TComponent);
var
  msite: TSiteForm;
  i: Integer;
  mBO: TNxCustomBusinessObject;
  mList: TStringList;
begin
  msite:=sender.Site;
  mList:=TStringList.Create;

  msite.List.GetSelectedId(mList);

  WaitWin.StartProgress('Mažu','',mList.Count);

  for i:=0 to mList.Count - 1 do begin
    mBO:=msite.BaseObjectSpace.CreateObject(Class_Picture);
    mBO.Load(mList[i], nil);
    mBO.MarkForDelete;
    mBO.Save;
    mBO.Free;
    WaitWin.StepIt;
  end;

  WaitWin.Stop;

  NxShowSimpleMessage('Konec', msite);
  mList.Free;

  TBusRollSiteForm(msite).RefreshData;

end;

begin
end.