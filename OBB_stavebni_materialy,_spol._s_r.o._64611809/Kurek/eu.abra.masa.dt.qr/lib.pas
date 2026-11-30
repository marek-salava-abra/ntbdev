function DZVNumber(AReportHelper:TNxQRScriptHelper;Doc_ID:String):String;
var
 mDZV:TNxCustomBusinessObject;
 mSQL1,mSQL2:string;
 mList, mlist2:tstringList;
begin
   mList:=TStringList.Create;
   mSQL1:='Select PDocumentType from IssuedDepositUsages where DepositDocument_ID=''%s'' ';
   AReportHelper.ObjectSpace.SQLSelect(format(mSQL1,[Doc_ID]),mList);
   if mlist.Count>0 then begin
      if mList.strings[0]='62' then begin
         mlist2:=TStringList.create;
         mSQL2:= 'Select PDocument_ID from IssuedDepositUsages where DepositDocument_ID=''%s'' ';
         AReportHelper.ObjectSpace.SQLSelect(format(mSQL2,[Doc_ID]),mList2);
         mDZV:=AReportHelper.ObjectSpace.CreateObject(Class_VATIssuedDepositInvoice);
         mdzv.Load(mlist2.strings[0],nil);
         Result:=mDZV.DisplayName;
         mDZV.free;
         mlist2.free;
      end;
      if mList.strings[0]='03' then begin
         mlist2:=TStringList.create;
         mSQL2:= 'Select PDocument_ID from IssuedDepositUsages where DepositDocument_ID=''%s'' ';
         AReportHelper.ObjectSpace.SQLSelect(format(mSQL2,[Doc_ID]),mList2);
         mDZV:=AReportHelper.ObjectSpace.CreateObject(Class_IssuedInvoice);
         mdzv.Load(mlist2.strings[0],nil);
         Result:=mDZV.DisplayName;
         mDZV.free;
         mlist2.free;
      end;
   end;
   mlist.free;
end;

begin
end.