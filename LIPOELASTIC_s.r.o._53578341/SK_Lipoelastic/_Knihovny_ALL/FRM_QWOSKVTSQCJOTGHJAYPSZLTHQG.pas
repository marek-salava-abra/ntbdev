

{
Vyvolává se v průběhu vytváření shell-okna. Context je již k dispozici.
}
procedure OnCreate_Hook(AShellForm: TShellForm);
var
  mpnTop: TPanel;
  mpnUser: TPanel;
  mWidth: Integer;
  mBtnOk: TControl;
  mParentForm: TForm;
  mUserName: string;
  mFormName: string;
  mFirmName:string;
  mConnectionName:string;
begin
  { *** Přidáme na formulář panel se jménem přihlášeného uživatele a názvem formuláře }
  { - jméno přihlášeného uživatele získáme přes context shellformu }
  mUserName := AShellForm.Context.GetCompanyCache.GetUserName;
  //mFirmName:= AShellForm.Context.GetCompanyCache.Get;
  mConnectionName:= AShellForm.context.GetObjectSpace.GetConnectionName;
  { - název formuláře získáme přes tlačítko BtnOK, metodou TControl.FindParentForm }
  mFormName := '';
  mBtnOK := TControl(AShellForm.FindComponent('btnOK'));
  if Assigned(mBtnOk) then
  begin
    mParentForm := mBtnOk.FindParentForm;
    if Assigned(mParentForm) then
    begin
      mFormName := mParentForm.Name;
    end;
  end;


  { - vyrobíme panel }
  mpnTop := TPanel(AShellForm.FindComponent('pnTop'));
  mWidth := 0;
  if Assigned(mpnTop) then
  begin
    mWidth := mpnTop.Width;
  end;
  mpnUser := TPanel.Create(AShellForm);
  mpnUser.Parent := AShellForm;
  mpnUser.Name := 'mpnUser';
  mpnUser.Left := 0;
  mpnUser.Top := 25;
  mpnUser.Width := mWidth;
  mpnUser.Height := 40;
  mpnUser.Align := alTop;
  mpnUser.BorderStyle := 1;
  mpnUser.BorderWidth := 2;
  mpnUser.Caption := 'Uživatel: ' + mUserName + ' ( v databázi: ' + mConnectionName + ')';
  mpnUser.PanelColor := pcCustom;
  mpnUser.Color := clYellow;
  mpnUser.ParentColor := False;
  mpnUser.ParentFont := False;
  mpnUser.Font.Height := -25;
  mpnUser.Font.Style := [fsBold];

  { *** Okno agend zobrazíme maximalizované }
  AShellForm.WindowState := wsMaximized;
end;

{
Vyvolává se před zobrazením shell-okna, na konci obsluhy události OnShow.
}
procedure OnShow_Hook(AShellForm: TShellForm);
var
  mpnTreeTop: TPanel;
begin
  { *** Změníme barvu panelu s titulkem stromu složek }
  mpnTreeTop := TPanel(AShellForm.FindComponent('pnTreeTop'));
  if Assigned(mpnTreeTop) then
  begin
    mpnTreeTop.Color := clPurple;
  end;
end;

begin
end.