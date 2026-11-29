uses 'abra.cz.servis.pepr.VYP.CreateKoop.Lib_CreateCOOP';

procedure FormCreate_Hook(Self: TSiteForm);
var mAction1: TBasicAction;
  mActList: TActionList;
begin
  mAction1 := Self.GetNewAction;
  mAction1.Name := 'btnGenerujKOOP';
  mAction1.Caption := 'Generuj &KOOP';
  mAction1.Hint := 'Generuj KOOP(Alt+K)';
  mAction1.OnExecute := @mGenerujKOOP;
  mAction1.ShowControl := True;
  mAction1.Enabled := True;
  mAction1.Visible := True;
  mAction1.Category := 'tabList';
  mActList := Self.GetMainActionList;
  mActList.OnUpdate := @mdisablebutton; // případně uprav spouštění funkce a kontrolou práva s hlášením, že nemá práva
end;

procedure mdisablebutton(Action: TBasicAction; var Handled: Boolean);
var mSiteForm: TSiteForm;
begin
  if Action.Name = 'btnGenerujKOOP' then
  begin
    mSiteForm := TSiteForm(Action.Owner);
    if TDynSiteForm(mSiteForm).Edit then
    begin
      TBasicAction(Action).enabled := False;
    end else
    begin
      TBasicAction(Action).Enabled := True; // smazat - pokud budou práva
      { // práva - pokud budou tak nastav číslo a zapni
      if GetSecurityStartech(mSiteForm.CompanyObjectSpace, 5) then
        begin
          TBasicAction(Action).Enabled := True;
        end else begin
          TBasicAction(Action).Enabled := False;
          TBasicAction(Action).Visible := False;
        end;
      }
    end;
  end;
end;


begin
end.
