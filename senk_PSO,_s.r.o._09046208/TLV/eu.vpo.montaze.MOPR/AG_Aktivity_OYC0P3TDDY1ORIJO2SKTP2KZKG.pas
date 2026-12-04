uses
  'eu.vpo.montaze.MOPR.tabMOPR';

{
  Zahájení editace
}
procedure _StartEdit_PostHook(Self: TDynSiteForm);
var
  mListBox: TListBox;
  mComponent: TComponent;
  s: string;
begin
  mComponent:= Self.FindComponent('lbxComponents');
  if mComponent = nil then exit;

  mListBox:= TListBox(mComponent);

  SetPrislusenstviEnabled(TWinControl(mListBox.Items.Objects(mListBox.Items.IndexOf('tabPrislusenstvi'))), True);
end;

{
  Ukončení editace
}
procedure _StopEdit_PostHook(Self: TDynSiteForm);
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
    SetPrislusenstviEnabled(TWinControl(mListBox.Items.Objects(mListBox.Items.IndexOf('tabPrislusenstvi'))), False);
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
procedure _AfterSave_PostHook(Self: TDynSiteForm);
var
  s: string;
begin
  OutputDebugString(' ********************************* _AfterSave_PostHook');
  SavePrislusenstviRelations(Self, Self.CurrentObject.OID, self.CurrentObject);
end;

{
  Vyvolá se po pohybu na hlavním datasetu.
}
procedure _MainDatasetAfterScroll_Hook(Self: TDynSiteForm);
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
begin
  mControl:= Self.FindChildControl('pgcDetail');
  if mControl <> nil then
  begin
    AddPrislusenstviTabSheet(TPageControl(mControl));
  end;
end;




begin
end.