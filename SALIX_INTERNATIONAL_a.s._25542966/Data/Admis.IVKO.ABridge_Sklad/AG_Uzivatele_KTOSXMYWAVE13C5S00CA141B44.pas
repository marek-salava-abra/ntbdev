
procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TNxAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actInstallABridge';
  mAction.Caption := 'Instalace ABridge';
  mAction.Hint := 'Instalace replikátoru';
  mAction.Category := 'tabList';
  mAction.OnExecute := @RunInstall;
end;

procedure RunInstall(Sender: TObject);
var
  mSite: TSiteForm;
  OS: TNxCustomObjectSpace;
begin
  if Sender is TComponent then begin
    mSite := NxFindSiteForm(TComponent(Sender));
    if Assigned(mSite) then begin
      if mSite is TBusRollSiteForm then begin
        if MessageDlg('Opravdu chcete provést instalaci?', mtConfirmation, mbOKCancel, 0) <> mrOk then exit;

        OS := TBusRollSiteForm(mSite).BaseObjectSpace;

        OS.SQLExecute('ALTER TABLE StoreDocuments ADD ABridgeState Integer');

        OS.SQLExecute('CREATE TRIGGER ABRIDGEUPDATER FOR StoreDocuments' +#13#10+
                   ' ACTIVE BEFORE UPDATE' +#13#10+
                   ' as' +#13#10+
                   ' begin' +#13#10+
                   ' if (new.ABridgeState = 2) then new.ABridgeState = 2;' +#13#10+
                   ' else new.ABridgeState = 1;' +#13#10+
                   ' if (old.ABridgeState = 2) then new.ABridgeState = 1;' + #13#10+
                   ' end');


        ShowMessage('Hotovo');
      end;
    end;
  end;
end;

begin
end.