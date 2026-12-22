procedure AutoExDiff(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mBO:TNxCustomBusinessObject;
 mDivision_ID, mBusOrder_ID, mBusTransaction_ID, mBusProject_ID, mAccPreset_ID:string;
 mBugList, mInvoiceList, mLogs:TStringList;
 mNewList:TObjectList;
 i:integer;
begin
  mInvoiceList:=TStringList.Create;
  mLogs:=TStringList.Create;
  OS.SQLSelect('SELECT a.id FROM issuedInvoices A where NOT (A.Currency_ID = ''0000CZK000'') '+
               'AND (A.LastRealPaymentDate$DATE >= 46113) AND (not((a.localamount-a.localpaidamount)=0) and ((a.amount-a.paidamount)=0))', mInvoiceList);
  mLogs.Add(DateTimeToStr(now)+'________________________');
  mLogs.Add(DateTimeToStr(now)+' začátek');
  if mInvoiceList.count>0 then begin
   mLogs.Add(DateTimeToStr(now)+' Počet dokladů '+IntToStr(mInvoiceList.count));
   for i:=0 to mInvoiceList.count-1 do begin
      mBO:=OS.CreateObject(Class_IssuedInvoice);
      mBO.Load(mInvoiceList.strings[i],nil);
      mDivision_ID:=OS.SQLSelectFirstAsString('Select max(division_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
      mBusOrder_ID:=OS.SQLSelectFirstAsString('Select max(BusOrder_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
      mBusTransaction_ID:=OS.SQLSelectFirstAsString('Select max(BusTransaction_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
      mBusProject_ID:=OS.SQLSelectFirstAsString('Select max(BusProject_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
      mNewList:=TObjectList.Create;
      mBugList:=TStringList.Create;
      CFxExchangeDifferences.CreateDiff(mbo,Date,'E000000101',mDivision_ID,
                 mBusOrder_ID, mBusTransaction_ID, mBusProject_ID, mAccPreset_ID, True,False,False, mBugList, mNewList);
      mLogs.Add(DateTimeToStr(Now)+' Faktura '+mBO.DisplayName+' rozdíl '+TNxCustomBusinessObject(mNewList.Items[0]).DisplayName);
      mbo.free;
      mNewList.Free;
      mBugList.free;
   end;
  end;
  mLogs.Add(DateTimeToStr(now)+' konec');
  mLogs.Add(DateTimeToStr(now)+'________________________');
  Success := True;
  LogInfoStr := ''+NxCrLf+mLogs.text;
end;

begin
end.