uses '.fce';

procedure CreateTransfer(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mOTBO, mOTRowBO, mRORowBO:TNxCustomBusinessObject;
 mOTRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mQuantityH, mQSum:Extended;
 mStoreCardList, mRowList:TStringList;
 mMessage:string;
begin
     mStoreCardList:=TStringList.Create;
     mRowList:=TStringList.create;
     OS.SQLSelect('Select distinct sc.id from receivedorders2 ro2 left join storecards sc on sc.id=ro2.storecard_id where ro2.X_ToTransfer=''A'' and ro2.X_Transfered=''N'' and sc.X_Skylube=''N'' ',mStoreCardList);
     OS.SQLSelect('Select ro2.id from receivedorders2 ro2 left join storecards sc on sc.id=ro2.storecard_id where ro2.X_ToTransfer=''A'' and ro2.X_Transfered=''N'' and sc.X_Skylube=''N'' ',mRowList);
      if mStoreCardList.count>0 then begin
          try
            mOTBO:=OS.CreateObject(Class_OutgoingTransfer);
            mOTBO.New;
            mOTBO.Prefill;
            mOTBO.SetFieldValueAsString('DocQueue_ID','3FE0000101');
            mOTBO.SetFieldValueAsString('Firm_ID','1QG0000101');
            mOTBO.SetFieldValueAsString('Description','Převod');
            mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
            for i:=0 to mStoreCardList.count-1 do begin
              mQuantityH:= GetAvailableQuantity(OS,'1200000101',mStoreCardList.strings[i]);
              mOTRowBO:=mOTRows.AddNewObject;
              mOTRowBO.Prefill;
              mOTRowBO.SetFieldValueAsString('Store_ID','1200000101');
              mOTRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCardList.strings[i]);
              mQSum:=OS.SQLSelectFirstAsExtended('Select sum(quantity) from receivedorders2 where storecard_id='+QuotedStr(mStoreCardList.strings[i])+' and X_ToTransfer=''A'' and X_Transfered=''N'' ',0);
              if mQuantityH>=mQSum then begin
              mOTRowBO.SetFieldValueAsFloat('Quantity',mQSum)
              end else begin
               mOTRowBO.SetFieldValueAsFloat('Quantity',mQuantityH);
              end;
              mOTRowBO.SetFieldValueAsString('Division_ID','2100000101');
            end;
            if mOTBO.NeedSave then mOTBO.save;
            mOTBO.free;
            for i:=0 to mRowList.count-1 do begin
               mRORowBO:=OS.CreateObject(Class_ReceivedOrderRow);
               mRORowBO.Load(mRowList.strings[i],nil);
               mrorowbo.SetFieldValueAsBoolean('X_transfered',true);
               mRORowBO.save;
               mRORowBO.free;
            end;
          except

          end;
        end;

  Success := True;
  LogInfoStr := '';
end;

begin
end.