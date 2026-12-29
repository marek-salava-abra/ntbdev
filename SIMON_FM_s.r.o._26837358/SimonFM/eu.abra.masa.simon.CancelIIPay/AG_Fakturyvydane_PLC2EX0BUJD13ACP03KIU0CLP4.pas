procedure InitSite_Hook(Self: TSiteForm);
var
 mAction:TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Zruš EET ##';
  mAction.ShortCut := TextToShortCut('Ctrl+K'); //16450;
  mAction.Hint := 'Zruší u zaplaceného dokladu aktivní platbu';
  mAction.Category := 'tabPays';
  mAction.OnExecute := @CancelEET;
end;

Procedure CancelEET(Sender:Tcomponent);
var
 mSite:TSiteForm;
begin

end;

begin
end.