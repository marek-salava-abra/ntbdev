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
    mAction.Caption := '## Odblokovat ze čtečky ##';
    mAction.Hint := 'Vymaže zaseknutý doklad ze čtečky';
    mAction.Category := 'tabList';
    mAction.OnExecute := @DeleteFromPDA;
end;

Procedure DeleteFromPDA(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
begin
  mSite:=TComponent(Sender).DynSite;
  mBO:=TDynSiteForm(mSite).CurrentObject;
  if assigned(mBO) then begin
     if NxMessageBox('Dotaz', 'Přejete si odblokovat '+mBO.DisplayName+' ze čtečky?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mSite.BaseObjectSpace.SQLExecute('Delete from rest_teMPORARYSTORAGE where Document_ID='+QuotedStr(mbo.OID));
      NxShowSimpleMessage('Odblokováno',mSite);
     end;
  end;
end;


begin
end.