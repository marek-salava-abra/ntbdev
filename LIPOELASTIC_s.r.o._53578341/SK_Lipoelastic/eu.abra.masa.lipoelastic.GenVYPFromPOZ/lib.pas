procedure GenVYP (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:tstringlist;
 i:Integer;
 mProduceRequestBO, mOrderBO:TNxCustomBusinessObject;
 aWar,aErr, mPeriod_ID, mDocQueueCode, mOrder_ID:string;
begin
  mList:=TStringList.Create;
  OS.SQLSelect('Select id from plmproducerequests where plmjoborder_id is null', mList);
  if mList.count>0 then begin
   for i:=0 to mList.count-1 do begin
                 mDocQueueCode:='';
                 mProduceRequestBO:=OS.CreateObject(Class_PLMProduceRequest);
                 mProduceRequestBO.Load(mList.Strings[i],nil);
                 mPeriod_ID:=mProduceRequestBO.GetFieldValueAsString('Period_ID');
                 mOrder_ID:=OS.SQLSelectFirstAsString('Select rightside_id from relations where rel_def=1621 and leftside_id='+QuotedStr(mProduceRequestBO.OID),'');
                 if not(NxIsEmptyOID(mOrder_ID)) then begin
                   mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
                   mOrderBO.load(mOrder_ID,nil);
                   mDocQueueCode:=mOrderBO.GetFieldValueAsString('DocQueue_ID.Code');
                   mOrderBO.free;
                 end;
                 if (mDocQueueCode='SOPMP') or NxIsBlank(mDocQueueCode) then
                  TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S00000207' ,mPeriod_ID,'1000000101','~S00000208','9000000101',aWar,aErr);
                 if mDocQueueCode='SOPMPI' then
                  TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S00000802' ,mPeriod_ID,'1000000101','~S00000208','9000000101',aWar,aErr);
   end;
  end;
  Success := True;
  LogInfoStr := 'Počet záznamů '+IntToStr(mList.Count);
  mList.Free;
end;

begin
end.