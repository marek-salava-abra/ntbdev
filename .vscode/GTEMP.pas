procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XLS Exel';
  mAction.Hint := 'XLS';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportXLSStorecards;
end;
procedure ImportXLSStorecards(Sender: TComponent);
var
  mSite: TSiteForm;
begin

end;

begin
end.