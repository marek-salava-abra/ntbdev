uses 'eu.DT.eshop.fce';


procedure CheckPayment(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mOrderBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.Create;
  os.SQLSelect(format('SELECT a.receivedorder_id FROM IssuedDInvoices A '+
                      'left join receivedorders ro on ro.id=a.receivedorder_id '+
                      'WHERE (A.Amount  = A.PaidAmount) '+
                      'AND (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= %s) and (PFD.DocDate$DATE < %s) '+
                      'and PFD.PDocumentType = '+QuotedStr('10')+' and PFD.PDocument_ID = A.ID)) and ro.X_paid='+QuotedStr('N'),[IntToStr(Trunc(date-35)), IntToStr(trunc(date+1))]),mList);
  if mList.count>0 then begin
   for i:=0 to mlist.count-1 do begin
    mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
    mOrderBO.Load(mList.Strings[i],nil);
    mOrderBO.SetFieldValueAsBoolean('X_Paid',True);

    morderbo.save;
    mORderBO.free;
   end;
  end;

  Success := True;
  LogInfoStr := '';
end;

procedure ExportOrders(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mFileName1:string;
begin
  mList:=tstringlist.Create;
  os.SQLSelect(format('SELECT id FROM ReceivedOrders WHERE (CorrectedAt$DATE >= %s and CorrectedAt$DATE < %s ) OR (CreatedAt$DATE >= %s and CreatedAt$DATE < %s ) ',[IntToStr(Trunc(date)), IntToStr(trunc(date+1)),IntToStr(Trunc(date)), IntToStr(trunc(date+1))]),mList);
  if mList.count>0 then begin
     mFileName1:=NxGetTempDir+'orders.xml';
     CFxReportManager.ExportByIDs(NxCreateContext(os),mList,'40V53DORW3DL342X01C0CX3FCC','#000000102',0,'',mfileName1);
     NxCopyFile(mFileName1,'c:\abra_export\orders.xml');
  end;
end;

procedure SendInfoPayment (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mMessage:string;
 mSendMail:Boolean;
begin
  mList:=TStringList.Create;
  mMessage:='';
  mSendMail:=False;
  OS.SqlSelect('Select id from receivedorders where X_Paid=''A'' and X_MailSent=''N'' ',mList);
  if mList.count>0 then begin
    mSendMail:=True;
    for i:=0 to mList.count-1 do begin
      mBO:=OS.CreateObject(Class_ReceivedOrder);
      mBO.Load(mlist.strings[i],nil);
      mMessage:=mMessage+#13#10+mBO.DisplayName+' '+mbo.GetFieldValueAsString('ExternalNumber');
      mbo.SetFieldValueAsBoolean('X_MailSent',True);
      mbo.save;
      mbo.free;
    end;
  end;
  if mSendMail then
   SendInternalMail(OS,'deus@obb.cz','info@nadum.cz','',
                        'Byla uhrazena objednávka Deus Tectum',mMessage,
                        '','AAA1000000','#000000001','');
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure ExportIssuedOrder(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mExportList:TStringList;
 mFileName1:string;
 mBO:TNxCustomBusinessObject;
 i:integer;
begin
  mList:=tstringlist.Create;
  os.SQLSelect('SELECT id FROM IssuedOrders WHERE X_OBB=''A'' and X_Exported=''N'' ' ,mList);
  if mList.count>0 then begin
    for i:=0 to mlist.Count-1 do begin
     mBO:= OS.CreateObject(Class_IssuedOrder);
     mBO.Load(mList.strings[i],nil);
     mExportList:=TStringList.create;
     mExportList.add(mbo.oid);
     mFileName1:=NxGetTempDir+NxSearchReplace(mbo.DisplayName,'/','-',[srAll])+'.xml';
     CFxReportManager.ExportByIDs(NxCreateContext(os),mExportList,'W0NZQGROZZDL342X01C0CX3FCC','#000000002',0,'',mfileName1);
     NxCopyFile(mFileName1,'c:\abra_export\DT_OV\'+NxSearchReplace(mbo.DisplayName,'/','-',[srAll])+'.xml');
     mbo.SetFieldValueAsBoolean('X_Exported',true);
     mExportList.free;
     mbo.save;
     mbo.free;
    end;
  end;
end;

begin
end.