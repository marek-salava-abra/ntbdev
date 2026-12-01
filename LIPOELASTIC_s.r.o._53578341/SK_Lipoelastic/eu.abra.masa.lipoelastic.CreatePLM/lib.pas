procedure CreateSemiFinishedProducts(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mProduceRequestBO, mJobOrderBO:TNxCustomBusinessObject;
 mJobOrder_ID, mOldJobOrder_ID, mPOZ_ID,aWar,aErr, mMessage:string;
begin
  mList:=TStringList.Create;
  OS.SQLSelect('select SSC.StoreCard_ID from storesubcards SSC '+
               'left join storecards sc on sc.id=ssc.storecard_id '+
               'where SSC.Quantity<SSC.LowLimitQuantity and sc.isproduct=''A'' '+
               'and sc.X_davka_sici>0 and ssc.store_id=''~S00000002'' ',mList);
  if mList.count>0 then begin
    for i:=0 to mlist.count-1 do begin
           try
              mOldJobOrder_ID:=OS.SQLSelectFirstAsString('select id from plmjoborders where StoreCard_ID='+QuotedStr(mList.strings[i])+' and finishedAt=0 ','');
              if NxIsEmptyOID(mOldJobOrder_ID) then begin
               mProduceRequestBO:=OS.CreateObject(Class_PLMProduceRequest);
               mProduceRequestBO.new;
               mProduceRequestBO.Prefill;
               mProduceRequestBO.SetFieldValueAsString('DocQueue_ID','~S00000206');
               mProduceRequestBO.SetFieldValueAsString('StoreCard_ID',mlist.strings[i]);
               mProduceRequestBO.SetFieldValueAsString('Store_ID','~S00000002');
               mProduceRequestBO.SetFieldValueAsString('Firm_ID','#300000701');
               mProduceRequestBO.SetFieldValueAsString('Division_ID','5O10000101');
               mProduceRequestBO.SetFieldValueAsFloat('Quantity',mProduceRequestBO.GetFieldValueAsFloat('StoreCard_ID.X_Davka_Sici'));
               mProduceRequestBO.SetFieldValueAsFloat('CorrectedQuantity',mProduceRequestBO.GetFieldValueAsFloat('StoreCard_ID.X_Davka_Sici'));
               mProduceRequestBO.save;
               mPOZ_ID:=mProduceRequestBO.OID;
               mProduceRequestBO.free;

               mProduceRequestBO:=OS.CreateObject(Class_PLMProduceRequest);
               mProduceRequestBO.Load(mPOZ_ID,nil);
               TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S00000207',mProduceRequestBO.GetFieldValueAsString('Period_ID'),'3000000101','~S00000208','9000000101',aWar,aErr);
               mProduceRequestBO.Free;

               mProduceRequestBO:=OS.CreateObject(Class_PLMProduceRequest);
               mProduceRequestBO.Load(mPOZ_ID,nil);
               mJobOrder_ID:=mProduceRequestBO.GetFieldValueAsString('JobOrder_ID');
               mProduceRequestBO.free;

               mJobOrderBO:=OS.CreateObject(Class_PLMJobOrder);
               mJobOrderBO.Load(mJobOrder_ID,nil);
               TNxPLMJobOrder(mJobOrderBO).Start(aWar,aErr);
               mJobOrderBO.save;
              end;
           except
            mMessage:=mMessage+#13#10+ExceptionMessage;
           end;
    end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure DIMPHV (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mMessage:string;
 mManager:TNxDocumentImportManager;
 mParams:TNxParameters;
 mParam:TNxParameter;
 i:integer;
begin
  try
    mList:=TStringList.Create;
    OS.SQLSelect('SELECT a.id FROM PLMFinishedProducts2 A '+
                 'JOIN PLMFinishedProducts FP ON A.Parent_ID = FP.ID '+
                 'JOIN PLMJOOutputItems MI ON MI.ID = A.JOOutputItem_ID '+
                 'JOIN PLMJONodes N ON N.ID = MI.Owner_ID '+
                 'JOIN PLMJobOrders JO ON JO.ID = N.Parent_ID '+
                 'WHERE A.ReceivedBy_ID is null '+
                 'AND JO.DocQueue_ID in (''~S00000207'',''~S00000802'') '+
                 'AND EXISTS (SELECT ID FROM StoreDocuments2 WHERE FlowType = ''27'' AND ProductionTask_ID = JO.ProductionTask_ID) ',mList);
    if mList.count>0 then begin
      for i:=0 to mList.count-1 do begin
        mManager := NxCreateDocumentImportManager(OS,Class_PLMFinishedProductRow,Class_ProductReception);
      	mParams := TNxParameters.Create;
        mManager.AddInputDocument(mList.strings[i]);
      	mManager.ForcedParams := True;
      	mManager.SelectedHeader := mManager.InputHeaders(0);
      	mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := 'C772000101';
        mParams.GetOrCreateParam(dtString, 'Firm_ID').AsString := mManager.SelectedHeader.GetFieldValueAsString('Parent_ID.JobOrder_ID.Firm_ID');
        mParams.GetOrCreateParam(dtString, 'Store_ID').AsString:= mManager.SelectedHeader.GetFieldValueAsString('Parent_ID.JobOrder_ID.Store_ID');
      	mManager.LoadParams(mParams);
      	mManager.Execute;

      	mManager.OutputDocument.Save;
        mManager.free;
      end;
    end;
    mList.Free;
  except
   mMessage:=ExceptionMessage;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;




{GetVMVNumber}

function GetVMVNumber(AReportHelper:TNxQRScriptHelper;Operation_ID:String):String;
var
 mVMV_ID:string;
 mVMVBO:TNxCustomBusinessObject;
begin
  Result:='';
  try
   mVMV_ID:=AReportHelper.ObjectSpace.SQLSelectFirstAsString('Select Source_ID from userxlinks where Destination_ID='+
                    QuotedStr(Operation_ID)+' and SourceCLSID='+QuotedStr(Class_MaterialDistribution)+' and DestinationCLSID='+
                    QuotedStr(Class_PLMOperation),'');
    if not(NxIsEmptyOID(mVMV_ID)) then begin
      mVMVBO:=AReportHelper.ObjectSpace.CreateObject(Class_MaterialDistribution);
      mVMVBO.load(mVMV_ID,nil);
      Result:=mVMVBO.DisplayName;
      mVMVBO.free;
    end;
  except

  end;
end;

begin
end.