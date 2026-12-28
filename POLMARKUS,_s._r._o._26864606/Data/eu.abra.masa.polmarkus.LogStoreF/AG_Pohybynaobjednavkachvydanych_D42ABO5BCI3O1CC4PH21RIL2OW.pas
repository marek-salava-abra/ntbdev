
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
  mUser:TNxCustomBusinessObject;
begin
  mUser:=Self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.load(NxGetActualUserID(self.BaseObjectSpace),nil);

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'sklad 10';
  mAction.Hint := 'změní sklad na 10';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ChangeStore;
end;


procedure changestore(sender:tcomponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
 mSite:=TComponent(sender).DynSite;
 mList:=TStringList.create;
 TDynSiteForm(mSite).list.GetSelectedId(mList);
 for i:=0 to mlist.count-1 do begin
   mBO:=msite.BaseObjectSpace.CreateObject(Class_IssuedOrderRow);
   mbo.Load(mlist.Strings[i],nil);
   mbo.SetFieldValueAsString('Store_ID','1410000101');
   mbo.save;
   mbo.free;
 end;
end;

begin
end.