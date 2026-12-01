uses '.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportPic';
  mAction.Caption := 'Import PICS';
  mAction.Hint := 'Naimportuje obrázek z Gen CZ dle ID kde je prázdný obrázek';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportPic;
end;

Procedure ImportPic(sender:TComponent);
var
  mSite:TSiteForm;
  mID:string;
  mList:TStringList;
  i:integer;
begin
  mSite:=TComponent(sender).BusRollSite;
  mList:=TStringList.create;
  TBusRollSiteForm(mSite).List.GetSelectedId(mList);
  if mList.count>0 then begin
     WaitWin.StartProgress('Stahuji z ČR ...', '', mList.Count);
      for i:=0 to mlist.count-1 do begin
        ImportImage(mSite.BaseObjectSpace,mlist.Strings[i]);
        WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.count));
        WaitWin.StepIt;
      end;
    WaitWin.Stop;
  end;
end;

begin
end.