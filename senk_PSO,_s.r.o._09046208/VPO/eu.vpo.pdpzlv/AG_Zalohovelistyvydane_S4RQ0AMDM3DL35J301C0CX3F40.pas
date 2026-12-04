procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Režim PDP';
  mAction.ShortCut := TextToShortCut('Ctrl+D'); //16450;
  mAction.Hint := 'Přepne režim PDP (ano/ne)';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ChangePDP;
    //mAction.OnUpdate := @ImportOnUpdate;

end;

Procedure ChangePDP(sender:TComponent);
Var
 mSite:TSiteForm;
 mCurrBO, mBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  mSite:=TComponent(sender).DynSite;
  mCurrBO:=TDynSiteForm(msite).CurrentObject;
  if Assigned(mCurrBO) then begin
     mRows:=mCurrBO.GetLoadedCollectionMonikerForFieldCode(mCurrBO.GetFieldCode('Rows'));
     if not(NxIsEmptyOID(mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID'))) then begin
       mBO:=msite.BaseObjectSpace.CreateObject(Class_BusOrder);
       mbo.load(mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID'),nil);
       mbo.SetFieldValueAsBoolean('X_DRC',not(mbo.GetFieldValueAsBoolean('X_DRC')));
       mbo.save;
       mbo.free;
       TDynSiteForm(mSite).CurrentObject.Refresh;

     end;
  end;
end;

begin
end.