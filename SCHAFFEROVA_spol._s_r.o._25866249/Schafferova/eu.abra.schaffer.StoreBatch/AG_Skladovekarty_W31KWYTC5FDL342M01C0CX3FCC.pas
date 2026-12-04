Uses 'eu.abra.schaffer.StoreBatch.Dialog';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
    mUser:=self.BaseObjectSpace.CreateObject(Class_SecurityUser);
    mUser.load(NxGetActualUserID(self.BaseObjectSpace),nil);
    if (mUser.OID='4W00000101') or (mUser.OID='4Q00000101') or (mUser.OID='SUPER00000') then begin
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Šarže';
    mAction.Hint := 'Doplní šarže';
    mAction.Category := 'tabList';
    mAction.OnExecute := @CreateStoreBatch;
    mAction.OnUpdate := @ImportOnUpdate;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'NEŠarže';
    mAction.Hint := 'Odstraní šaržovost';
    mAction.Category := 'tabList';
    mAction.OnExecute := @DeleteStoreBatch;
    mAction.OnUpdate := @ImportOnUpdate;
   end;
  end;


procedure ImportOnUpdate(Sender: TObject);
begin
  TBasicAction(Sender).Enabled := True;
end;




procedure CreateStoreBatch(Sender: TObject);
var
 msite: TSiteForm;
 mOS:TNxCustomObjectSpace;
 mStoreBatch, mStoreSubBatch, mStoreCard: TNxCustomBusinessObject;
 mStoreCard_ID, mStore_ID, mStoreBatch_ID, mStoreCard_Name:String;
 mDescription:String;
 mDialog:Boolean;
 mQuantity, mDate: Extended;
 mRows:TNxCustomBusinessMonikerCollection;
 mStringList:TStringList;

begin
 mSite := NxFindSiteForm(TComponent(Sender));
 mOs:=msite.CompanyObjectSpace;
 mStoreCard_ID:='';
 mDialog:=false;
 mQuantity:=1;
    try

    mStoreCard:= TBusRollSiteForm(msite).DataSet.CurrentObject;
    
    StoreBatchData(msite,mStore_id,mStoreCard.GetFieldValueAsString('Name'),mDescription,mDialog, mQuantity,mDate);


    if not(mDialog) then begin
       NxShowSimpleMessage('Ruším založení šarží',msite);
       exit;
    end;
    if NxIsEmptyOID(mStore_ID) then begin
       NxShowSimpleMessage('Nevyplnili jste sklad.',msite);
       exit;
    end;


    if NxMessageBox('Dotaz', 'Chcete přidat šarži '+mDescription+' ke kartě '+mStoreCard.GetFieldValueAsString('Name')+' v počtu '+FloatToStr(mQuantity)+' ?', mdConfirm, mdbYesNo, 0, 0, False, msite)=mrYes then begin
        if mStoreCard.GetFieldValueAsInteger('Category')=0 then mstorecard.SetFieldValueAsInteger('Category',2);
        mStoreCard.save;
        mStoreCard_ID:=mStoreCard.OID;
         mStoreBatch:=mOS.CreateObject(Class_StoreBatch);
         mStoreBatch.New;
         mStoreBatch.Prefill;
         mStoreBatch.SetFieldValueAsString('Name',mDescription);
         mStoreBatch.SetFieldValueAsString('Specification',mDescription);
         mStoreBatch.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
         mStoreBatch.SetFieldValueAsDateTime('ExpirationDate$DATE',mDate);
         mStoreBatch.SetFieldValueAsString('Name',mDescription);
         mStoreBatch.save;
         mStoreBatch_ID:=mStoreBatch.OID;
         mStoreSubBatch:=mos.CreateObject(Class_StoreSubBatch);
         mStoreSubBatch.New;
         mStoreSubBatch.SetFieldValueAsString('StoreBatch_ID',mStoreBatch_ID);
         mStoreSubBatch.SetFieldValueAsString('Store_ID',mStore_ID);
         mStoreSubBatch.SetFieldValueAsFloat('Quantity',mQuantity);
         mStoreSubBatch.save;
         mStoreSubBatch.free;
         mStoreBatch.free;
         mstorecard.free;
         



        NxShowSimpleMessage('Šarže byla přidána',msite);
    end;
    finally

     mos.Free;

    end;

end;


procedure DeleteStoreBatch(Sender: TObject);
var
 msite: TSiteForm;
 mOS:TNxCustomObjectSpace;
 mStoreBatch, mStoreSubBatch, mStoreCard: TNxCustomBusinessObject;
 mStoreCard_ID, mStore_ID, mStoreBatch_ID, mStoreCard_Name:String;
 mDescription:String;
 mDialog:Boolean;
 mQuantity, mDate: Extended;
 mRows:TNxCustomBusinessMonikerCollection;
 mStringList:TStringList;
 i:integer;
begin
 mSite := NxFindSiteForm(TComponent(Sender));
 mOs:=msite.CompanyObjectSpace;
 mStoreCard_ID:='';
 mDialog:=false;
 mQuantity:=1;
 mStringList:=TStringList.Create;
 TBusRollSiteForm(msite).List.GetSelectedId(mStringList);
  if NxMessageBox('Dotaz', 'Chcete přidat odstranit šarže?', mdConfirm, mdbYesNo, 0, 0, False, msite)=mrYes then begin
   if mStringList.Count>0 then begin
    try
       for i:=0 to mStringList.count-1 do begin
         mStoreCard:=mOS.CreateObject(Class_StoreCard);
         mStoreCard.Load(mStringList.Strings[i],nil);
         if mStoreCard.GetFieldValueAsInteger('Category')=2 then mstorecard.SetFieldValueAsInteger('Category',0);
         mStoreCard.save;

         mstorecard.free;





       end;
    finally

     mos.Free;

    end;
  end;
 end;
end;





begin
end.