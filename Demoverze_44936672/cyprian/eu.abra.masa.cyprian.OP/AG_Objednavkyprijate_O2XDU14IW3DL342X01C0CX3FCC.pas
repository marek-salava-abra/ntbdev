procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.name := 'actInsertRows';
  mAction.Caption := '## XLS import ##';
  mAction.Hint := 'naimportuje řádky do živého dokladu';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @XLSImport;
  mAction.OnUpdate := @OnUpdate;
  mAction.ShortCut:= TextToShortCut('Ctrl+Q');
end;

procedure OnUpdate(Sender: TObject);
var
  mSite: TDynSiteForm;
begin
  mSite := TDynSiteForm(TComponent(Sender).Site);
  TBasicAction(Sender).Enabled := mSite.Edit;
end;

Procedure XLSImport(Sender:tcomponent);
var
 mSite:tsiteform;
begin
end;


begin
end.