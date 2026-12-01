uses 'eu.abra.Lipoelastic.MessageQueue.const';



procedure SetOPDSPaid(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mLogs:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mHorizontalSplitter:string;
begin
  mList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mHorizontalSplitter:=GetHorizontalSplitter(50);
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now)+' Begin');
  mLogs.Add(mHorizontalSplitter);
  os.SQLSelect(format('SELECT a.receivedorder_id FROM IssuedDInvoices A '+
                      'left join receivedorders ro on ro.id=a.receivedorder_id '+
                      'WHERE (A.Amount  <= A.PaidAmount) '+
                      'AND (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= %s) and (PFD.DocDate$DATE < %s) '+
                      'and PFD.PDocumentType = '+QuotedStr('10')+' and PFD.PDocument_ID = A.ID)) and ro.X_PaymentState=0  and ro.docqueue_id='+Quotedstr(cMQ_RO_DocQueue_ID_OPDS),
                      [IntToStr(Trunc(date-15)), IntToStr(trunc(date+1))]),mList);
  mLogs.Add(mHorizontalSplitter);
  mLogs.add(DateTimeToStr(Now)+' count of records: '+IntToStr(mlist.Count));
  if mlist.count>0 then begin
     try
      mBO:=OS.CreateObject(Class_ReceivedOrder);
      mBO.Load(mlist.Strings[i],nil);
      mbo.SetFieldValueAsInteger('X_PaymentState',1);
      mBO.Save;
      mLogs.add(DateTimeToStr(Now)+'  '+mbo.DisplayName);
      mBO.free;
     except

     end;
  end;
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now)+' End');
  mLogs.Add(mHorizontalSplitter);
  Success := True;
  LogInfoStr := ''+mList.text;
end;

function GetHorizontalSplitter(aLength: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to aLength do
    Result := Result + '─';
end;


begin
end.