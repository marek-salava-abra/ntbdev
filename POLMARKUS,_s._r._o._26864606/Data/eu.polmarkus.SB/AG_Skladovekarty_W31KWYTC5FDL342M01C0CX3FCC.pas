Uses 'eu.polmarkus.SB.Dialog';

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
    mAction.Caption := 'Šarže';
    mAction.Hint := 'Doplní šarže';
    mAction.Category := 'tabList';
    mAction.OnExecute := @CreateStoreBatch;
    mAction.OnUpdate := @ImportOnUpdate;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Smaže šarže';
    mAction.Hint := 'Smaže šarže';
    mAction.Category := 'tabList';
    mAction.OnExecute := @DeleteStoreBatches;
    mAction.OnUpdate := @ImportOnUpdate;

  end;
}

procedure ImportOnUpdate(Sender: TObject);
begin
  TBasicAction(Sender).Enabled := True;
end;

procedure DeleteSToreBatches(Sender: TObject);
var
 mSite:TSiteForm;
 mListCard, mListSubBatches, mListBatches:TStringList;
 i,j,k:Integer;
 mOS:TNxCustomObjectSpace;
 mStoreBatch, mStoreSubBatch:TNxCustomBusinessObject;
begin
 msite:=TComponent(Sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
 mListCard:=TStringList.Create;
 TBusRollSiteForm(msite).list.GetSelectedId(mListCard);
 if mListCard.Count>0 then begin
    if NxMessageBox('Dotaz', 'Přejete si smazat všechny šarže?', mdConfirm, mdbYesNo, 0, 0, False, msite)=mrYes then begin
      for i:=0 to mListCard.Count-1 do begin
         mListBatches:=TStringList.create;
          mOS.SQLSelect(format('Select id from storebatches where storecard_id=''%s'' and hidden=''N'' ', [mListCard.strings[i]]),mListBatches);
          if mListBatches.count>0 then begin
            for j:=0 to mListBatches.count-1 do begin
              mListSubBatches:=TStringList.create;
               mOS.SQLSelect(format('Select id from storesubbatches where storebatch_id=''%s'' ', [mListBatches.strings[j]]),mListSubBatches);
               if mListSubBatches.count>0 then begin
                 for k:=0 to mListSubBatches.count-1 do begin
                    mStoreSubBatch:=mOS.CreateObject(Class_StoreSubBatch);
                    mStoreSubBatch.load(mListSubBatches.strings[k],nil);
                    mStoreSubBatch.SetFieldValueAsFloat('Quantity',0);
                    mStoreSubBatch.save;
                    mStoreSubBatch.free;

                 end;
               end;
              mListSubBatches.free;
              mStoreBatch:=mOS.CreateObject(Class_StoreBatch);
              mStoreBatch.Load(mListBatches.strings[j],nil);
              mStoreBatch.SetFieldValueAsString('Name', '#'+mStoreBatch.GetFieldValueAsString('Name')+FormatDateTime('YYYYMMDDHHSS',Now));
              mstorebatch.SetFieldValueAsBoolean('Hidden',True);
              mstorebatch.save;
              mstorebatch.free;
            end;
          end;
         mlistbatches.Free;
      end;
    end;
 end;
 mListCard.Free;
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
 mSite := TComponent(Sender).BusRollSite;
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




        NxShowSimpleMessage('Šarže byla přidána',msite);
    end;
    finally
     mstorecard.free;
    end;

end;







begin
end.