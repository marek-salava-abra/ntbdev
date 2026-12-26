procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XLS';
  mAction.Hint := 'XLS';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportXLS;
end;

procedure ImportXLS(Sender: TComponent);
var
 mSite:tsiteForm;
begin
end;


begin
end.