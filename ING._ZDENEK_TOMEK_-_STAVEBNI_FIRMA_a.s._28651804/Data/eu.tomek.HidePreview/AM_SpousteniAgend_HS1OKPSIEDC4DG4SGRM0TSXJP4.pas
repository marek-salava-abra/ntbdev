procedure InitSite_Hook(Self: TSiteForm);
var
  mActionList: TActionList;
  mAction: TBasicAction;
  mControl: TControl;
  i: Integer;
begin
  mActionList := Self.GetMainActionList;

  if not Assigned(mActionList) then
    Exit;

  for i := 0 to mActionList.ActionCount - 1 do
  begin
    mAction := TBasicAction(mActionList.Actions[i]);

    if Assigned(mAction) then
    begin
      mControl := mAction.ToolControl;

      if Assigned(mControl) then
      begin
        if mControl.Name = 'CactDocumentsViewerList' then
        begin
          TWinControl(mControl).TabStop := False;
          mControl.Visible := False;
          mAction.ShowControl := False;
          Exit;
        end;
      end;

      if mAction.Name = 'actDocumentsViewerList' then
      begin
        mAction.ShowControl := False;
        Exit;
      end;
    end;
  end;
end;

begin
end.