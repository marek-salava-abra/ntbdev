
procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;

  i: integer;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;


  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Pohyby objednávky';
  mMAction.Caption := 'Pohyby OP';
  mMAction.Items.Add('Pohyby OP');
  mMAction.Category := 'tabList, tabDetail';
  mMAction.OnExecuteItem := @ShowRO;

end;

procedure ShowRO(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := (TComponent(Sender).DynSite);
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  if Assigned(mBO) then begin
   If AIndex = 0 then
     mSiteForm.ShowSite('T2FWDKF0NSSOBC2KLELLUBPBXW', True, 'QueryByUserDynSQLCondition;A.Parent_ID='+QuotedStr(mBO.OID)+';Omezení za doklad');
  end;
end;

begin
end.