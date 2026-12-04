procedure FormCreate_Hook(Self: TSiteForm);
var
  mMAction: TBasicAction;
  mAction:TAction;
begin
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Pohyby OP';
    mAction.Hint := 'Pohyby OP';
    mAction.Category := 'tabList, tabDetail';
    mAction.ShortCut := TextToShortCut('Ctrl+W');
    mAction.OnExecute := @ShowRomovements;

  // Tlacitko pro zobrazeni pohybu&#xD;
  {mMAction := Self.GetNewAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Pohyby OP';
  mMAction.Hint := 'Pohyby OP';
  mMAction.txt
  mMAction.Category := 'tabList,tabDetail';
  mMAction.OnExecuteItem := @ShowRomovements;
  mMAction.Items.Add('Pohyby objednávek - otevřít samostatně'); }
end;

procedure ShowROmovements(Sender: TObject);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
  mParams, mTemplates, P: TNxParameters;
  mRoot,mParam, mPar: TNxParameter;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  if Assigned(mBO) then begin
       mSiteForm.ShowSite('T2FWDKF0NSSOBC2KLELLUBPBXW', True, 'QueryByUserDynSQLCondition;A.Parent_ID='+QuotedStr(mBO.OID)+';Omezení za položky');

  end
end;

begin
end.

begin
end.