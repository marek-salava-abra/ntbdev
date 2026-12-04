uses '.lib';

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
    mAction.Caption := '## Změna dat na ML ##';
    mAction.Hint := 'Změní datum zahájení a ukončení';
    mAction.Category := 'tabAssemblyForms';
    mAction.OnExecute := @ChangeDataOnML;
end;


begin
end.