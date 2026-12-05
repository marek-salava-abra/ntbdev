
procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TAction;
begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Morel';
    mAction.Hint := 'Nahraje data z FTP';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ImportData;

  //end;
end;

Procedure importdata(sender:TComponent);
var
 msite:TSiteForm;
begin
  mSite:=TComponent(Sender).BusRollSite;
  NxShowSimpleMessage(IntToStr(NxExtractYear(Date)),msite);
end;


begin
end.