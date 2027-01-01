procedure GenVyp(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);

var
 aWar, aErr:string;
 mPOZBO, mJoborder:TNxCustomBusinessObject;
 mPLMJobOrder_ID:string;
 mList:TStringList;
 i:integer;
begin
     mList:=TStringList.create;
     OS.SqlSelect('Select id from plmproducerequests where JobOrder_id is null and docqueue_id=''RN00000101'' and CorrectedQuantity>0 ',mList);
     if mlist.count>0 then begin
       for i:=0 to mlist.count-1 do begin
                      mPOZBO:=OS.CreateObject(Class_PLMProduceRequest);
                      mPOZBO.Load(mlist.strings[i],nil);
                      TNxPLMProduceRequest(mPOZBO).GenerateJobOrderByParams(aWar, aErr);
                      mPOZBO.free;
                      mPOZBO:=OS.CreateObject(Class_PLMProduceRequest);
                      mPOZBO.Load(mlist.strings[i],nil);
                      mPLMJobOrder_ID:=mpozbo.GetFieldValueAsString('JobOrder_ID');
                      mPOZBO.free;
                      if not(NxIsEmptyOID(mPLMJobOrder_ID)) then begin
                        mJobOrder:=OS.CreateObject(Class_PLMJobOrder);
                        mJobOrder.Load(mPLMJobOrder_ID,nil);
                        TNxPLMJobOrder(mJobOrder).Start(aWar,aErr);
                        mJobOrder.save;
                        mjoborder.Free
                      end;
      end;
   end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.