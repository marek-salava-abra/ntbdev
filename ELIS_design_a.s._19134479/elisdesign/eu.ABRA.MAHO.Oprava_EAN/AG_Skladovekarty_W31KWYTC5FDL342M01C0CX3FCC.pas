uses 'eu.ABRA.MAHO.Oprava_EAN.U_Func';

////////////////////////////////////////////////////////////////////////////////
procedure main_DoExecute(Sender: TObject; AIndex: integer);
var
  SiteForm: TSiteForm;
  //mDynSiteForm: TDynSiteForm;
  OS      : TNxCustomObjectSpace;
  slID    : TStringList;
  i       : integer;
begin
  //Zjistim si Form
  if(not (Sender is TComponent))then exit;
  //mDynSiteForm := TDynSiteForm(NxFindSiteForm(TComponent(Sender)));
  SiteForm := TSiteForm(NxFindSiteForm(TComponent(Sender)));
  if(not Assigned(SiteForm))then exit;

  slID:=TStringList.create;


  //nastavim ObjectSpace a aktualni doklad
  //SiteForm := TSiteForm(mDynSiteForm);
  SiteForm.List.GetSelectedId(slId);
  OS := SiteForm.BaseObjectSpace;

  case AIndex of
    0:  Table_Update_EAN(OS, slID);
  end;

  NxShowSimpleMessage('EANy opraveny',SiteForm);
  //mDynSiteForm.RefreshData;
  //SiteForm.Refreshdata;
  slID.free;
end;//main_DoExecute


// prida tlacitko na agendu
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl  := True;
  mAction.ShowMenuItem := True;
  mAction.Category     := 'tabList,tabDetail';
  mAction.Caption      := 'Oprava EAN';
  mAction.Hint         := 'Oprava EAN';
  mAction.Name         := '_' + CFxGuid.CreateNew;
  mAction.Items.Add('Oprava EAN');
  mAction.onExecuteItem:= @main_DoExecute;
end;//FormCreate_Hook
////////////////////////////////////////////////////////////////////////////////



begin
end.