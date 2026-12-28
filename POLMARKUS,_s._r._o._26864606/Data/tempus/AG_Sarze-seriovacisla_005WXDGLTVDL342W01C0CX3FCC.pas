{procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Smaže šarže';
    mAction.Hint := 'Smaže šarže';
    mAction.Category := 'tabList';
    mAction.OnExecute := @DeleteStoreBatches;

end;        }

Procedure DeleteStoreBatches(Sender:TComponent);
var
 mList, mListSubBatches:TStringList;
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 j,k:integer;
 mStoreSubBatch:TNxCustomBusinessObject;
begin
 msite:=TComponent(Sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
 mList:=TStringList.Create;
 TBusRollSiteForm(msite).list.GetSelectedId(mList);
 if mList.Count>0 then begin
  for j:=0 to mList.count-1 do begin
    mListSubBatches:=TStringList.create;
     mOS.SQLSelect(format('Select id from storesubbatches where storebatch_id=''%s'' ', [mList.strings[j]]),mListSubBatches);
     if mListSubBatches.count>0 then begin
       for k:=0 to mListSubBatches.count-1 do begin
          mStoreSubBatch:=mOS.CreateObject(Class_StoreSubBatch);
          mStoreSubBatch.load(mListSubBatches.strings[k],nil);
          mStoreSubBatch.SetFieldValueAsFloat('Quantity',0);
          mStoreSubBatch.save;
          mStoreSubBatch.free;
       end;
     end;
  end;
 end;
end;

begin
end.