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
    mAction.Caption := '## Změní OZ ##';
    mAction.Hint := 'Na označených záznamech aktualizuje obchodní případ';
    mAction.Category := 'tabList';
    mAction.OnExecute := @UpdateBT;
end;

Procedure UpdateBT(Sender:TComponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i,j:integer;
 mOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=tstringlist.create;
 TDynSiteForm(mSite).List.GetSelectedId(mList);
 if mlist.Count>0 then begin
    if NxMessageBox('Dotaz', 'Přejete si aktualizovat OZ na '+inttostr(mlist.Count)+' dokladech?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
      WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=0 to mlist.count-1 do begin
         mBO:=mOS.CreateObject(Class_IssuedCreditNote);
         mBO.load(mList.strings[i],nil);
         mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
         for j:=0 to mRows.count-1 do begin
           mRows.BusinessObject[j].SetFieldValueAsString('BusTransaction_ID',mbo.GetFieldValueAsString('Firm_ID.X_BusTransaction_ID'));
         end;
         mbo.save;
         mbo.free;
         WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.Count));
         WaitWin.StepIt;
      end;
     WaitWin.Stop;
     NxShowSimpleMessage('Aktualizováno '+IntToStr(mlist.count)+' dokladů.',mSite);
    end;
 end;
end;

begin
end.

begin
end.