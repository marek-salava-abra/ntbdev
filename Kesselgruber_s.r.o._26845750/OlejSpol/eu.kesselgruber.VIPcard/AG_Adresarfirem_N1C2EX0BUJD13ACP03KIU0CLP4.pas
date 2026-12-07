uses
  'eu.kesselgruber.VIPcard.TabVIPCard', 'eu.kesselgruber.VIPcard.insert';


{
  Zahájení editace
}
procedure _StartEdit_PostHook(Self: TBusRollSiteForm);
var
  mListBox: TListBox;
  mComponent: TComponent;
  s: string;
begin
  mComponent:= Self.FindComponent('lbxComponents');
  if mComponent = nil then exit;

  mListBox:= TListBox(mComponent);

  SetVIPCardEnabled(TWinControl(mListBox.Items.Objects(mListBox.Items.IndexOf('tabVIPCard'))), True);
end;

{
  Ukončení editace
}
procedure _StopEdit_PostHook(Self: TBusRollSiteForm);
var
  mListBox: TListBox;
  mComponent: TComponent;
  s: string;
begin
  OutputDebugString(' ********************************* _StopEdit_PostHook');
  mComponent:= Self.FindComponent('lbxComponents');
  if mComponent = nil then exit;

  mListBox:= TListBox(mComponent);

  try
    SetVIPCardEnabled(TWinControl(mListBox.Items.Objects(mListBox.Items.IndexOf('tabVIPCard'))), False);
  except
  end;

  try
    OutputDebugString('Refresh tab');

    if Self.CurrentObject <> nil then
      RefreshContainers(Self);

    OutputDebugString('Refresh tab done');
  except
  end;
end;

{
  Uložení objektu
}
procedure _AfterFilterChange_PreHook(Self: TBusRollSiteForm);
begin

end;

procedure _AfterSave_PostHook(Self: TBusRollSiteForm);
var
  s: string;
begin
  OutputDebugString(' ********************************* _AfterSave_PostHook');
  SaveVIPCardRelations(Self, Self.CurrentObject.OID, self.CurrentObject);
  //self.CurrentObject.Refresh;
  //PrintDocs(self.CurrentObject);
end;

{
  Vyvolá se po pohybu na hlavním datasetu.
}
procedure _LoadingProperties_PreHook(Self: TSiteForm; AParams: TNxParameters);
begin

end;

procedure _FormClose_PostHook(Self: TSiteForm);
begin

end;

procedure _MainDatasetAfterScroll_Hook(Self: TBusRollSiteForm);
begin
  if Self.CurrentObject <> nil then
    RefreshContainers(Self);
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TBusRollSiteForm);
var
  mControl: TControl;
  s: string;
  mAction:TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.ShortCut:=TextToShortCut('Ctrl+B');
    mAction.Caption := 'VIP Card';
    mAction.Hint := 'Založí kartu';
    mAction.Category := 'tabList';
    mAction.OnExecute := @InsertCard;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'VIP výběr';
    mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
    mAction.Hint := 'Označí firmu dle karty';
    mAction.Category := 'tabList';
    mAction.OnExecute := @BarCodeOnExecute;

  mControl:= Self.FindChildControl('pgcDetails');
  if mControl <> nil then
  begin
    AddVIPCardTabSheet(TPageControl(mControl));
  end;
end;




begin
end.