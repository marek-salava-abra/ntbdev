procedure GenJobOrder(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mWorkerList:TStringList;
 i,k,n:Integer;
 mJobOrder_ID, mPOZ_ID:string;
 mMonth, mYear:Integer;
 mProduceRequestBO, mProductRow, mOutputRow, mOperationRow, mJobOrderBO:TNxCustomBusinessObject;
 mRows, mOutputs, mInputs, mOperationRows:TNxCustomBusinessMonikerCollection;
 aWar,aErr:string;
begin
  mWorkerList:=TStringList.create;
  OS.SQLSelect('Select id from plmworkers where X_GenerateTariffJO='+QuotedStr('A'),mWorkerList);
  if mWorkerList.count>0 then begin
    mMonth:=NxExtractMonth(date);
    mYear:=NxExtractYear(date);
    for i:=0 to mWorkerList.count-1 do begin
       mJobOrder_ID:=OS.SQLSelectFirstAsString('select id from plmjoborders where docqueue_id=''~S0000020A'' and x_worker_ID='+QuotedStr(mWorkerList.strings[i])+' and month(docdate$date)='+IntToStr(mMonth)+' and year(docdate$date)='+IntToStr(mYear),'');
       if NxIsEmptyOID(mJobOrder_ID) then begin
               mProduceRequestBO:=OS.CreateObject(Class_PLMProduceRequest);
               mProduceRequestBO.new;
               mProduceRequestBO.Prefill;
               mProduceRequestBO.SetFieldValueAsString('DocQueue_ID','~S00000209');
               mProduceRequestBO.SetFieldValueAsString('StoreCard_ID','~S000005OE');
               mProduceRequestBO.SetFieldValueAsString('Firm_ID','#300000701');
               mProduceRequestBO.SetFieldValueAsFloat('Quantity',1);
               mProduceRequestBO.SetFieldValueAsFloat('CorrectedQuantity',1);
               mProduceRequestBO.SetFieldValueAsString('Division_ID','5O10000101');
               mProduceRequestBO.SetFieldValueAsString('Store_ID','5131000101');
               mProduceRequestBO.SetFieldValueAsString('X_Worker_ID',mWorkerList.strings[i]);
               mRows:=mProduceRequestBO.GetLoadedCollectionMonikerForFieldCode(mProduceRequestBO.GetFieldCode('Rows'));
               mOutputs:=mProduceRequestBO.GetLoadedCollectionMonikerForFieldCode(mProduceRequestBO.GetFieldCode('OutPuts'));
               mInputs:=mProduceRequestBO.GetLoadedCollectionMonikerForFieldCode(mProduceRequestBO.GetFieldCode('Inputs'));
               mrows.BusinessObject[0].SetFieldValueAsString('StoreCard_ID','~S000005OE');
               for k:=0 to mrows.count-1 do begin
               mProductRow:=mRows.BusinessObject[k];
                if k=0 then begin
                 mInputs:=mProductRow.GetLoadedCollectionMonikerForFieldCode(mProductRow.GetFieldCode('Rows'));
                 if mInputs.count>0 then begin
                  for n:=0 to mInputs.count-1 do begin
                    mInputs.BusinessObject[n].MarkForDelete;
                  end;
                 end;
                end;

               end;
               mOutputRow:=mOutputs.BusinessObject[0];
               mOutputRow.SetFieldValueAsString('RoutineType_ID','1300000101');
               mOperationRows:=mOutputRow.GetLoadedCollectionMonikerForFieldCode(mOutputRow.GetFieldCode('PLMReqRoutines'));
               for k:=0 to mOperationRows.count-1 do begin
                 mOperationRows.BusinessObject[k].MarkForDelete;
               end;
               mOperationRow:=mOperationRows.AddNewObject;
               mOperationRow.prefill;
               mOperationRow.SetFieldValueAsString('Title','Čištění stroje');
               mOperationRow.SetFieldValueAsString('WorkPlace_ID', '~000000010');
               mOperationRow.SetFieldValueAsString('SalaryClass_ID','1000000101');
               mOperationRow.SetFieldValueAsFloat('TAC',0);
               mOperationRow.SetFieldValueAsInteger('TACUnit',0);
               //mOperationRow.SetFieldValueAsInteger('SynergyRate',1);
               mOperationRow.SetFieldValueAsBoolean('Batch',true);
               mOperationRow.SetFieldValueAsBoolean('Finished',false);

               mOperationRow:=mOperationRows.AddNewObject;
               mOperationRow.prefill;
               mOperationRow.SetFieldValueAsString('Title','Seřízení stroje');
               mOperationRow.SetFieldValueAsString('WorkPlace_ID', '~000000010');
               mOperationRow.SetFieldValueAsString('SalaryClass_ID','1000000101');
               mOperationRow.SetFieldValueAsFloat('TAC',0);
               mOperationRow.SetFieldValueAsInteger('TACUnit',0);
               //mOperationRow.SetFieldValueAsInteger('SynergyRate',1);
               mOperationRow.SetFieldValueAsBoolean('Batch',true);
               mOperationRow.SetFieldValueAsBoolean('Finished',false);

               mOperationRow:=mOperationRows.AddNewObject;
               mOperationRow.prefill;
               mOperationRow.SetFieldValueAsString('Title','Oprava stroje');
               mOperationRow.SetFieldValueAsString('WorkPlace_ID', '~000000010');
               mOperationRow.SetFieldValueAsString('SalaryClass_ID','1000000101');
               mOperationRow.SetFieldValueAsFloat('TAC',0);
               mOperationRow.SetFieldValueAsInteger('TACUnit',0);
               //mOperationRow.SetFieldValueAsInteger('SynergyRate',1);
               mOperationRow.SetFieldValueAsBoolean('Batch',true);
               mOperationRow.SetFieldValueAsBoolean('Finished',false);

               mOperationRow:=mOperationRows.AddNewObject;
               mOperationRow.prefill;
               mOperationRow.SetFieldValueAsString('Title','Výměna jehly');
               mOperationRow.SetFieldValueAsString('WorkPlace_ID', '~000000010');
               mOperationRow.SetFieldValueAsString('SalaryClass_ID','1000000101');
               mOperationRow.SetFieldValueAsFloat('TAC',0);
               mOperationRow.SetFieldValueAsInteger('TACUnit',0);
               //mOperationRow.SetFieldValueAsInteger('SynergyRate',1);
               mOperationRow.SetFieldValueAsBoolean('Batch',true);
               mOperationRow.SetFieldValueAsBoolean('Finished',false);

               mOperationRow:=mOperationRows.AddNewObject;
               mOperationRow.prefill;
               mOperationRow.SetFieldValueAsString('Title','Konec');
               mOperationRow.SetFieldValueAsString('WorkPlace_ID', '~000000010');
               mOperationRow.SetFieldValueAsString('SalaryClass_ID','1000000101');
               mOperationRow.SetFieldValueAsFloat('TAC',0);
               mOperationRow.SetFieldValueAsInteger('TACUnit',0);
               //mOperationRow.SetFieldValueAsInteger('SynergyRate',1);
               mOperationRow.SetFieldValueAsBoolean('Batch',true);
               mOperationRow.SetFieldValueAsBoolean('Finished',true);

               mProduceRequestBO.save;
               mPOZ_ID:=mProduceRequestBO.OID;
               mProduceRequestBO.free;

               mProduceRequestBO:=OS.CreateObject(Class_PLMProduceRequest);
               mProduceRequestBO.Load(mPOZ_ID,nil);
               TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S0000020A',mProduceRequestBO.GetFieldValueAsString('Period_ID'),'3000000101','~S00000208','9000000101',aWar,aErr);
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
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.