uses '.API';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actCheckTransport';
  mAction.Caption := '## Dropshipping ##';
  mAction.Hint := 'Dohledá dopravu';
  mAction.Category := 'tabList';
  mAction.OnExecute := @SetTransport;
end;

Procedure SetTransport(Sender:Tcomponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 i,j:integer;
 mJSON:TJSONSuperObject;
 mJSONArray:TJSONSuperObjectArray;
 mCode, mString:String;
 mList:TStringList;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
    mOS:=mbo.ObjectSpace;
    mJSON:=TJSONSuperObject.Create;
    mJSONArray:=TJSONSuperObjectArray.Create;
    mJSON:=API_GET(mOS,'transportationtypes?select=code, name, ID&orderby=code');
    mJSONArray:=mJSON.AsArray;
    j:=mJSONArray.Length;
    mList:=TStringList.Create;
    for i:=0 to mJSONArray.Length-1 do begin
       mList.add(mJSONArray.O[i].S['code']+' - '+mJSONArray.O[i].S['name']+' - '+mJSONArray.O[i].S['ID']);
    end;
    if ValueDialog(msite,mlist,mString,'dopravy') then begin
      mCode:=NxRight(mString,10);
      mBO.SetFieldValueAsString('X_MQ_External_ID',mCode);
      mbo.save;
      TBusRollSiteForm(mSite).RefreshData;
      TBusRollSiteForm(mSite).DataSet.SeekID(mBO.OID);
      mbo.free;
    end;
 end;
end;

begin
end.