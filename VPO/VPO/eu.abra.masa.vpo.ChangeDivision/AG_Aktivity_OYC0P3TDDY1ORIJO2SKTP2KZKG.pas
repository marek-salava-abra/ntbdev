procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actChangeDiv';
  mAction.Caption := '##DIVI##';
  mAction.Hint := 'změna střediska';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ChangeDivision;
end;

Procedure ChangeDivision(Sender:TComponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
 mSite:=TComponent(sender).DynSite;
 mList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mList);
 if mList.count>0 then begin
    WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
     for i:=0 to mList.count-1 do begin
       mBO:=msite.BaseObjectSpace.CreateObject(Class_CRMActivity);
       mBO.Load(mlist.strings[i],nil);
       if not(NxIsEmptyOID(mbo.GetFieldValueAsString('BusOrder_ID'))) then begin
         if not(NxIsEmptyOID(mbo.GetFieldValueAsString('BusOrder_ID.Division_ID'))) then mbo.SetFieldValueAsString('Division_ID',mbo.GetFieldValueAsString('BusOrder_ID.Division_ID'));
       end;
       if mbo.needsave then mbo.Save;
       mbo.free;
       WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.Count));
       WaitWin.StepIt;
      end;
     WaitWin.Stop;
    NxShowSimpleMessage('Provedeno',msite);
  end;
end;

begin
end.