procedure CheckPayment (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mList:TStringList;
  mOrderBO:TNxCustomBusinessObject;
  i,j:integer;
  mRows:TNxCustomBusinessMonikerCollection;
  mBool:Boolean;
  mTO:string;
begin
  mList:=TStringList.Create;
  os.SQLSelect(format('SELECT a.receivedorder_id FROM IssuedDInvoices A '+
                      'left join receivedorders ro on ro.id=a.receivedorder_id '+
                      'WHERE (A.Amount  = A.PaidAmount) '+
                      'AND (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= %s) and (PFD.DocDate$DATE < %s) '+
                      'and PFD.PDocumentType = '+QuotedStr('10')+' and PFD.PDocument_ID = A.ID)) ',[IntToStr(Trunc(date-1)), IntToStr(trunc(date+1))]),mList);
  if mList.count>0 then begin
     for i:=0 to mlist.count-1 do begin
      mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
      mOrderBO.Load(mlist.Strings[i],nil);
      mTO:=mORderBO.GetFieldValueAsString('CreatedBy_ID.Address_ID.Email');
      mOrderBO.Free;
     end;
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.