procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mUser:TNxCustomBusinessObject;
begin

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'EET2';
mBut.Category := 'tabList';
mBut.OnExecute := @EET2;
//end;
end;

Procedure EET2(sender:tcomponent);
var
 mSite:TSiteForm;
 mList:tstringlist;
 mBO:TNxCustomBusinessObject;
 i:integer;
begin
  msite:=TComponent(sender).DynSite;
  mList:=TStringList.create;
  TDynSiteForm(mSite).list.GetSelectedId(mList);
  for i:=0 to mlist.count-1 do begin
    mBO:=msite.BaseObjectSpace.CreateObject(Class_POSDocument);
    mbo.load(mlist.Strings[i],nil);
    mbo.SetFieldValueAsBoolean('EET',true);
    mbo.save;
    mbo.free;

  end;
end;


begin
end.