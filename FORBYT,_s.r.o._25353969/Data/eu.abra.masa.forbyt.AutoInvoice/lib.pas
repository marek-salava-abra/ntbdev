procedure AutoSendInvoiceReminder(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mBO, mTextBO:TNxCustomBusinessObject;
 mList, mLogs, mPrintList:TStringList;
 i:integer;
 mSubject, mMailText, mFileName, mForm_ID, mTO:String;
 mContext:TNxContext;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  mList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mPrintList:=TStringList.Create;
  mContext:=NxCreateContext(OS);
  mTextBO:=OS.CreateObject(Class_BO_MailText);
  mTextBO.load('2120000101',nil);
  mForm_ID:=mTextBO.GetFieldValueAsString('X_Form_ID');
  mMailText:=mTextBO.GetFieldValueAsString('X_Note');
  mLogs.add(' ');
  mLogs.add(DateTimeToStr(now)+' ________________________');
  mLogs.add(DateTimeToStr(now)+' začátek');
  mLogs.add('SELECT A.ID FROM IssuedInvoices A left join firms f on f.id=a.firm_id '+
               'WHERE (A.DOCQUEUE_ID IN (''4000000101'',''FX00000101'',''E210000101'',''2000000103'')) AND '+
               '(((((A.Amount>=0) and ((A.PaidAmount<=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount>=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0))) ) '+
               'OR  ( ((A.Amount>=0) and ((A.PaidAmount >0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount <0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))))) '+
               'AND (A.DueDate$DATE >='+
               NxFloatToIBStr(date-5)+' and A.DueDate$DATE < '+NxFloatToIBStr(date-4)+') and (f.X_ExcludeReminder=''N'') ');
  OS.SQLSelect('SELECT A.ID FROM IssuedInvoices A left join firms f on f.id=a.firm_id '+
               'WHERE (A.DOCQUEUE_ID IN (''4000000101'',''FX00000101'',''E210000101'',''2000000103'')) AND '+
               '(((((A.Amount>=0) and ((A.PaidAmount<=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount>=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0))) ) '+
               'OR  ( ((A.Amount>=0) and ((A.PaidAmount >0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount <0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))))) '+
               'AND (A.DueDate$DATE >='+
               NxFloatToIBStr(date-5)+' and A.DueDate$DATE < '+NxFloatToIBStr(date-4)+') and (f.X_ExcludeReminder=''N'') ' ,mList);
  if mList.count>0 then begin
    try
      mLogs.add(DateTimeToStr(now)+' počet '+IntToStr(mList.count));
      for i := 0 to (mList.Count - 1) do begin
        try
         mPrintList.Clear;
         mBO:=OS.CreateObject(Class_IssuedInvoice);
         mBO.load(mlist.Strings[i],nil);
         mFileName:=NxSearchReplace(mBO.DisplayName,'/','-',[srAll]);
         mPrintList.add(mbo.OID);
         mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
         mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#VARSYMBOL#', mbo.GetFieldValueAsString('VarSymbol'), [srAll]);
         CFxReportManager.PrintByIDs(mContext,mPrintList,GetDynSource(OS,mForm_ID),mForm_ID,rtoFile,pekPDF,NxGetTempDir,mFileName+'.pdf');
         CFxReportManager.B2BExportByIDs(mContext,mPrintList,GetDynSourceE(OS,'1300000101'),'1300000101',0,'',NxGetTempDir+mFileName+'.isdoc');
         mTO:=mBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
         if not(NxIsValidEMail(mTO,false)) then mTO:=mBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
         if NxIsValidEMail(mto,False) then
          SendInternalMail(OS, mTO,'','', mSubject, mMailText,NxGetTempDir+mFileName+'.pdf',NxGetTempDir+mFileName+'.isdoc',mBO.GetFieldValueAsString('Firm_ID'),
                           mRows.BusinessObject[0].GetFieldValueAsString('Division_ID'),mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID'),'',mbo.oid, '1200000101');
         DeleteFile(NxGetTempDir+mFileName+'.pdf');
         DeleteFile(NxGetTempDir+mFileName+'.isdoc');
         mLogs.add(DateTimeToStr(now)+' doklad '+mBO.DisplayName+' cílový email '+mTO);
         mBO.free;
        except
         mLogs.add(DateTimeToStr(now)+' '+ExceptionMessage);
        end;
      end;
    except

    end;
  end;
  mTextBO.free;
  //mLogs.Add(NxGetTempDir);
  mLogs.add(DateTimeToStr(now)+' konec');
  mLogs.add(DateTimeToStr(now)+' ________________________');
  Success := True;
  LogInfoStr := mLogs.text;
end;


procedure AutoSendInvoice(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mBO, mTextBO:TNxCustomBusinessObject;
 mList, mLogs, mPrintList:TStringList;
 i:integer;
 mSubject, mMailText, mFileName, mForm_ID, mTO:String;
 mContext:TNxContext;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  mList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mPrintList:=TStringList.Create;
  mContext:=NxCreateContext(OS);
  mTextBO:=OS.CreateObject(Class_BO_MailText);
  mTextBO.load('1120000101',nil);
  mForm_ID:=mTextBO.GetFieldValueAsString('X_Form_ID');
  mMailText:=mTextBO.GetFieldValueAsString('X_Note');
  mLogs.add(' ');
  mLogs.add(DateTimeToStr(now)+' ________________________');
  mLogs.add(DateTimeToStr(now)+' začátek');
  mLogs.add('SELECT A.ID FROM IssuedInvoices A left join firms f on f.id=a.firm_id '+
               'WHERE (A.DOCQUEUE_ID IN (''4000000101'',''FX00000101'',''E210000101'',''2000000103'')) AND (((A.DocDate$DATE >='+
               NxFloatToIBStr(date)+' and A.DocDate$DATE < '+NxFloatToIBStr(date+1)+')) or ((A.CreatedAt$DATE >='+
               NxFloatToIBStr(date-1+0.6361111)+' and A.CreatedAt$DATE < '+NxFloatToIBStr(date)+'))) and (f.X_DoNotSendInvoice=''N'') ');
  OS.SQLSelect('SELECT A.ID FROM IssuedInvoices A left join firms f on f.id=a.firm_id '+
               'WHERE (A.DOCQUEUE_ID IN (''4000000101'',''FX00000101'',''E210000101'',''2000000103'')) AND (((A.DocDate$DATE >='+
               NxFloatToIBStr(date)+' and A.DocDate$DATE < '+NxFloatToIBStr(date+1)+')) or ((A.CreatedAt$DATE >='+
               NxFloatToIBStr(date-1+0.6361111)+' and A.CreatedAt$DATE < '+NxFloatToIBStr(date)+'))) and (f.X_DoNotSendInvoice=''N'') ' ,mList);
  if mList.count>0 then begin
    try
      mLogs.add(DateTimeToStr(now)+' počet '+IntToStr(mList.count));
      for i := 0 to (mList.Count - 1) do begin
        try
         mPrintList.Clear;
         mBO:=OS.CreateObject(Class_IssuedInvoice);
         mBO.load(mlist.Strings[i],nil);
         mFileName:=NxSearchReplace(mBO.DisplayName,'/','-',[srAll]);
         mPrintList.add(mbo.OID);
         mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
         mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#VARSYMBOL#', mbo.GetFieldValueAsString('VarSymbol'), [srAll]);
         CFxReportManager.PrintByIDs(mContext,mPrintList,GetDynSource(OS,mForm_ID),mForm_ID,rtoFile,pekPDF,NxGetTempDir,mFileName+'.pdf');
         CFxReportManager.B2BExportByIDs(mContext,mPrintList,GetDynSourceE(OS,'1300000101'),'1300000101',0,'',NxGetTempDir+mFileName+'.isdoc');
         mTO:=mBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
         if not(NxIsValidEMail(mTO,false)) then mTO:=mBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
         if NxIsValidEMail(mto,False) then
          SendInternalMail(OS, mTO,'','', mSubject, mMailText,NxGetTempDir+mFileName+'.pdf',NxGetTempDir+mFileName+'.isdoc',mBO.GetFieldValueAsString('Firm_ID'),
                           mRows.BusinessObject[0].GetFieldValueAsString('Division_ID'),mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID'),'',mbo.oid, '1520000101');
         DeleteFile(NxGetTempDir+mFileName+'.pdf');
         DeleteFile(NxGetTempDir+mFileName+'.isdoc');
         mLogs.add(DateTimeToStr(now)+' doklad '+mBO.DisplayName+' cílový email '+mTO);
         mBO.free;
        except
         mLogs.add(DateTimeToStr(now)+' '+ExceptionMessage);
        end;
      end;
    except

    end;
  end;
  mTextBO.free;
  //mLogs.Add(NxGetTempDir);
  mLogs.add(DateTimeToStr(now)+' konec');
  mLogs.add(DateTimeToStr(now)+' ________________________');
  Success := True;
  LogInfoStr := mLogs.text;
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
                           ABody:String; AAtachement, AAtachementISDOC:String; AFirm_ID:String;
                           ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string; aDocumentID, aAccount_ID:string;);
Var
  mMailBO,mUserXLink:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID',aAccount_ID);
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsInteger('BodySavedAs',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMailBO.SetFieldValueAsString('ReplyTo',AReplyTo);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);
     end;
     if not(AAtachementISDOC='') then begin
      if FileExists(AAtachementISDOC) then TNxEmailSent(mMailBO).AttachFile(AAtachementISDOC);
     end;



     mMailBO.Save;
     if not(NxIsEmptyOID(aDocumentID)) then begin
     mUserXLink := aOS.CreateObject(Class_UserXLink);
      try
        mUserXLink.New;
        mUserXLink.Prefill;
        mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedInvoice);
        mUserXLink.SetFieldValueAsString('Source_ID', aDocumentID);
        mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_EmailSent);
        mUserXLink.SetFieldValueAsString('Destination_ID', mMailBO.OID);
        mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
        mUserXLink.SetFieldValueAsString('Description',ASubject);
        mUserXLink.Save;
      finally
        mUserXLink.Free;
        mMailBO.free;
      end;
    end else begin
     mMailBO.free;
    end;
  end;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function GetDynSourceE (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM B2BEXPORTS WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.