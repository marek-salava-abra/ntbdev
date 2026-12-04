procedure InitSite_Hook(Self: TSiteForm);
var
  mBut : TBasicAction;
begin
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Změna minima';
mBut.Category := 'tabList';
mBut.OnExecute := @ChangeCode;

end;

Procedure ChangeCode(sender:Tcomponent);
var
 mList:TstringList;
 mSite:TsiteForm;
 i:integer;
 mOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
begin
 msite:=TComponent(sender).BusRollSite;
 mOS:=TBusRollSiteForm(mSite).CurrentObject.ObjectSpace;
 mList:=TStringList.Create;
 TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
 for i:=0 to mlist.count-1 do begin
  try
    mbo:=mOS.CreateObject(Class_Firm);
    mBO.Load(mList.Strings[i],nil);
    mbo.SetFieldValueAsString('Code','7'+NxRight('0000000'+IntToStr(i+1),5));
    mbo.SetFieldValueAsString('OrgIdentNumber',NxSearchReplace(mbo.GetFieldValueAsString('Orgidentnumber'),' ','',[srall]));
    mbo.save;
    mbo.free;
   finally
   end;
 end;
end;
begin
end.