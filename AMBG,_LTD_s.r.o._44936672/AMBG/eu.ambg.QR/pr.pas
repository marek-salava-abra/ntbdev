

{DN}

function DN(AReportHelper:TNxQRScriptHelper;Target_ID:String;TargetHeader_ID:String):String;
var
 mBO:TNxCustomBusinessObject;
 mList:TStringList;

begin
 Result:='';
 mList:= TStringList.create;
 AReportHelper.ObjectSpace.SQLSelect(Format('Select sourceheader_id from ReceivedOrdersToIssuedOrders where TargetHeader_id=''%s'' and Target_id=''%s'' ', [TargetHeader_ID,Target_ID]),mList);
 if mlist.Count>0 then begin
   mBO:=AReportHelper.ObjectSpace.CreateObject(Class_ReceivedOrder);
   mBO.load(mlist.Strings[0],nil);
   Result:=mbo.DisplayName;
   mbo.Free;


 end;
end;

function GetOTNumber(AReportHelper:TNxQRScriptHelper;OT_ID:String;):String;
Var
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
 if not(NxIsEmptyOID(OT_ID)) then begin
    mBO:=AReportHelper.ObjectSpace.CreateObject(Class_OutgoingTransfer);
    mbo.Load(OT_ID,nil);
    Result:=mbo.DisplayName;
    mbo.free;


 end;
end;




{GetFieldSC}

function GetFieldSC(AReportHelper:TNxQRScriptHelper;StoreCard_ID:String):String;
var
 mBO:TNxCustomBusinessObject;
begin
 if not(NxIsEmptyOID(StoreCard_ID)) then begin


 end;
end;

function GetIONumber(AReportHelper:TNxQRScriptHelper;DocNumber:String;):String;
Var
 mZL:TNxCustomBusinessObject;
 mSQL:String;
 mList, mList2, mNumList:TStringList;
 i:integer;
begin
 if not(NxIsEmptyOID(DocNumber)) then begin
   mSQL:='select ID from receiveddinvoices where X_OVNumber=''%s'' ';
   mList:=TStringList.Create;
   mList2:=TStringList.Create;
   mNumlist:=TStringList.Create;
   mlist.Duplicates:=dupAccept;
   AReportHelper.ObjectSpace.SQLSelect(Format(mSQL,[DocNumber]),mList);
   Result:='';
   if mlist.Count>0 then begin
   for i:=0 to mlist.count-1 do begin
      if mlist2.IndexOf(mlist.strings[i])<0 then mlist2.Add(mlist.strings[i]);
   end;
   for i:=0 to mList2.count-1 do begin
    if not(NxIsEmptyOID(mlist2.strings[i])) then begin
     mZL:=AReportHelper.objectspace.CreateObject(Class_ReceivedDepositInvoice);
     mZL.load(mlist2.strings[i],nil);
     mNumList.Add(mZL.DisplayName+', '+NxFormatNumeric('0.00,',mzl.GetFieldValueAsFloat('Amount'))+' '+mZL.GetFieldValueAsString('Currency_ID.Code'));
     mZL.free;
    end;
   end;
   Result:=mNumList.DelimitedText;
   end;
 end;
end;


{GetState}

function GetState(AReportHelper:TNxQRScriptHelper;Activity_ID:String):String;
var
 mBO:TNxCustomBusinessObject;
begin
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_CRMActivity);
  mbo.Load(Activity_ID,nil);
  Result:=mbo.GetFieldValueAsString('U_ReclamationState_ID.Name');
  mbo.Free
end;

begin
end.