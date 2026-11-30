procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAct := Self.GetNewAction;
  mAct.Caption := '## Vyřízeno ##';
  mAct.Category := 'tabList';
  mAct.OnExecute := @MassCorrect;

end;

Procedure MassCorrect(Sender:tcomponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i, mResult:integer;
 mOS:TNxCustomObjectSpace;
 mBusOrder_ID, mDivision_ID:string;
 mOrderBO:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=TStringList.Create;
 TDynSiteForm(mSite).list.GetSelectedId(mList);
   if mList.Count>0 then begin
     if NxMessageBox('Dotaz', 'Přejete si nastavit příznak vyřízeno na '+IntToStr(mlist.Count)+' záznamech?', mdConfirm, mdbYesNo, 1, nil, False, mSite.GetSiteAppForm) = mrYes then begin
           for i:=0 to mList.count-1 do begin
             mOrderBO:=mOS.CreateObject(Class_IssuedOrder);
             mOrderBO.Load(mlist.Strings[i],nil);
             mOrderBO.SetFieldValueAsBoolean('Closed',not(mOrderBO.GetFieldValueAsBoolean('Closed')));
             mOrderBO.save;
             mOrderBO.free;
           end;
         TDynSiteForm(mSite).RefreshData;
     end;
   end;
 mlist.free;
end;

begin
end.