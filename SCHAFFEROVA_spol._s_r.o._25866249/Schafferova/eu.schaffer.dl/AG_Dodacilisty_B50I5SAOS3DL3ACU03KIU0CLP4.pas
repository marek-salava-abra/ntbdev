
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin

    if not Assigned(Self.BaseObjectSpace) then
    exit;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Ignorovat';
    mAction.Hint := 'Ignorovat';
    mAction.Category := 'tabList, tabDetail';
    mAction.OnExecute := @IgnoreDL;
  end;

Procedure IgnoreDL(Sender: TObject);
var
mSite: TSiteForm;
mBO:TNxCustomBusinessObject;

begin
  msite:=TComponent(Sender).DynSite;
  if Assigned(mSite) then begin
     Try
       mBO:=TDynSiteForm(mSite).CurrentObject;
       mbo.SetFieldValueAsBoolean('X_ignore',not(mBO.GetFieldValueAsBoolean('X_ignore')));
       mbo.Save;
       if mBO.GetFieldValueAsBoolean('X_ignore') then NxShowSimpleMessage('Hodnota "Ignorovat automatickou fakturaci" byla nastavena na: ANO',msite);
       if not(mBO.GetFieldValueAsBoolean('X_ignore')) then NxShowSimpleMessage('Hodnota "Ignorovat automatickou fakturaci" byla nastavena na: NE',msite);
     finally
       mbo.Free;
       TDynSiteForm(mSite).RefreshData
     end;
  end;
end;
begin
end.