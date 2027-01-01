procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Schválít  ';
  mAction.Hint := 'Schválení objednávky';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ConfirmOrder;

end;

procedure ConfirmOrder(sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
begin
  mSite:=TComponent(sender).DynSite;
  mBO:=TDynSiteForm(mSite).CurrentObject;
  if Assigned(mBO) then begin
    if NxIsEmptyOID(mbo.GetFieldValueAsString('U_OP_SCHVALIL'))  and not(NxGetActualUserID_1(mBO)=mbo.GetFieldValueAsString('U_OP_SCHVALIL')) then begin
      mbo.SetFieldValueAsString('U_OP_SCHVALIL',NxGetActualUserID_1(mBO));
      mbo.SetFieldValueAsDateTime('U_OP_DATUM_SCHVALENI',date);
      mbo.Save;
    TDynSiteForm(mSite).RefreshData;
    NxShowSimpleMessage('Schváleno', mSite);
    end;
  end;
end;

begin
end.