uses 'eu.ambg.GetMorel.progress';

procedure InsertSubscriber(Sender:Tcomponent);
var
 mSite:TSiteForm;
 mFirmList, mStoreCardList:TStringList;
 i,j:Integer;
 mList,mGx, mRoll: Variant;
 mOS:TNxCustomObjectSpace;
 mSubscriber:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mStoreCardList:=TStringList.Create;
 mFirmList:=TStringList.Create;
 mOS:=TBusRollSiteForm(mSite).CurrentObject.ObjectSpace;
 TBusRollSiteForm(mSite).FillListWithSelectedRows(mStoreCardList);
        mGx := GetAbraOLEApplication;

        mRoll := mGx.GetRoll('O3OWQQYWYJCL3J0B01K0LEIOE0', 0);
        mList := GetAbraOLEStrings;
          if mRoll.MultiSelectDialog(True, mList) then begin


          end;
          if mStoreCardList.count>0 then ProgressInit(mSite, 'Přidávám odběratele...', mStoreCardList.Count);
        for j:=0 to mStoreCardList.count-1 do begin
         for i:=0 to mList.count-1 do begin
            mSubscriber:=mOS.CreateObject(Class_Subscriber);
            mSubscriber.New;
            mSubscriber.SetFieldValueAsString('StoreCard_ID',mStoreCardList.Strings[j]);
            mSubscriber.SetFieldValueAsString('Firm_ID',mlist.strings[i]);
            mSubscriber.save;
            mSubscriber.Free;

         end;
         ProgressSetPos(j+1);
        end;
     ProgressDispose();
    NxShowSimpleMessage('Hotovo',mSite);

end;

procedure RemoveSubscriber(Sender:Tcomponent);
var
 mSite:TSiteForm;
 mFirmList, mStoreCardList:TStringList;
 i,j:Integer;
 mList,mGx, mRoll: Variant;
 mOS:TNxCustomObjectSpace;
 mSubscriber:TNxCustomBusinessObject;
 mFirm_ID, mSQL:String;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mStoreCardList:=TStringList.Create;
 mFirmList:=TStringList.Create;
 mOS:=TBusRollSiteForm(mSite).CurrentObject.ObjectSpace;
 TBusRollSiteForm(mSite).FillListWithSelectedRows(mStoreCardList);
       if mStoreCardList.count>1 then begin
         ProgressInit(mSite, 'Odebírám odběratele...', mStoreCardList.Count);
         for i:=0 to mStoreCardList.count-1 do begin
           mFirmList.Clear;
           mSQL:='Select id from Subscribers where StoreCard_ID=''%s'' ';
           mos.SQLSelect(Format(mSQL,[mStoreCardList.strings[i]]),mFirmList);

           for j:=0 to mFirmList.count-1 do begin

            mSubscriber:=mOS.CreateObject(Class_Subscriber);
            mSubscriber.Load(mFirmList.strings[j],nil);
            mSubscriber.Delete;

         end;
         ProgressSetPos(i+1);
        end;
     ProgressDispose();
     end;
    NxShowSimpleMessage('Hotovo',mSite);

end;

begin
end.