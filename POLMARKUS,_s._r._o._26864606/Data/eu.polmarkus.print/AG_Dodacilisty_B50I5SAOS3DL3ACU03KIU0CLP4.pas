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
    mAction.Caption := 'Tisk';
    mAction.Hint := 'Vytiskne aktuální doklad';
    mAction.Category := 'tabList';
    mAction.OnExecute := @PrintDL;


end;
Procedure PrintDL(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mList:TStringList;
begin
 mlist:=TStringList.create;
 mSite:=TComponent(Sender).DynSite;
 mbo:=TDynSiteForm(msite).CurrentObject;
 if Assigned(mbo) then begin
 mlist.Add(mbo.oid);
 CFxReportManager.PrintByIDs(NxCreateContext_1(mbo),mlist,'05DOXDMCSZDL3FUD00C5OG4NF4','1300000101',rtoPrint,pekPDF,'KONICA MINOLTA PS Color Laser Class Driver','');
 end;
 mlist.free;
end;


begin
end.