// Vytvoří multitlačítko na pravém panelu Abry, v AItems je seznam nadpisů tlačítek oddělených CRLF
procedure CreateMultiAction(ASite: TSiteForm; AItems: string; AOnExecute, AOnUpdate: Pointer;
  ACategory: string = 'tabList;tabDetail'; ACaption: string = ''; AHint: string = ''; AShortCut: string = '');
var
  mMAction: TMultiAction;
begin
  mMAction := ASite.GetNewMultiAction;
  // Nastavime, aby se tato akce zobrazovala jako tlacitko
  mMAction.ShowControl := True;
  // Nastavime, aby se tato akce zobrazila v menu
  mMAction.ShowMenuItem := True;
  // Nastavime nadpisy tlačítek
  mMAction.Items.Text := AItems;
  if ACaption = '' then
    ACaption := mMAction.Items[0];
  mMAction.Caption := ACaption;
  // Nastavime hint
  mMAction.Hint := AHint;
  // Nastavime, aby se tato akce nabizela na zalozkach
  mMAction.Category := ACategory;
  // Nastavime udalost, ktera se vykona pri spusteni těchto akcí
  mMAction.OnExecuteItem := AOnExecute;
  // Nastavime udalost, v niz muzeme nastavovat dostupnost těchto akcí
  mMAction.OnUpdate := AOnUpdate;
  mMAction.ShortCutCtrlNumber := True;
  if AShortCut <> '' then mMAction.ShortCut := TextToShortCut(AShortCut);
end;

procedure CreateSeparatorAction(ASite: TSiteForm; ACategory: string = 'tabList;tabDetail');
var
  mMAction: TSeparatorAction;
begin
  mMAction := ASite.GetNewSeparatorAction;
  mMAction.ShowControl := True;
  mMAction.Category := ACategory;
end;

begin
end.