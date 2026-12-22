procedure CreditNoteCandidate(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mIIList, mLogs, mVRList:TStringList;
 i:integer;
 mVR_ID:string;
 mImportMan: TNxDocumentImportManager;
 mBO, mTextBO, mOrderBO:TNxCustomBusinessObject;
 mFName, mExternalNumber, mDivision_ID, mBusOrder_ID, mMailText, mSubject, mFirmMail, mMessage, mOrder_ID, mTO:string;
begin
  mIIList:=TStringList.Create;
  mLogs:=TStringList.Create;
  OS.SQLSelect('SELECT A.ID FROM IssuedInvoices A WHERE (A.DocQueue_ID = ''5EE0000101'' ) AND (A.PaymentType_ID = ''00000H1000'' ) AND '+
               '(((((A.Amount>=0) and ((A.PaidAmount=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) or '+
               '((A.Amount <0) and ((A.PaidAmount>=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))))) and a.docdate$date<'+IntToStr(Trunc(Date-6)),mIIList);
  if mIIList.Count>0 then begin
    mLogs.Add(DateTimeToStr(now)+ '   Kandidáti na dobropisy: ');
    for i:=0 to mIIList.count-1 do begin
     try
      mBO:=OS.CreateObject(Class_IssuedInvoice);
      mBO.Load(mIIList.Strings[i],nil);
      mOrder_ID:=OS.SQLSelectFirstAsString('select distinct (ro.ID) from issuedinvoices2 ii2 '+
                                                   'left join storedocuments2 sd2 on (ii2.providerow_id = sd2.id) '+
                                                   'left join receivedorders2 ro2 on (sd2.providerow_id = ro2.id) '+
                                                   'left join receivedorders ro on (ro.id = ro2.parent_id) '+
                                                   'where ii2.parent_id='+QuotedStr(mBO.OID),'');
      mDivision_ID:=OS.SQLSelectFirstAsString('Select max(division_id) from issuedinvoices2 where parent_id='+QuotedStr(mbo.oid),'');
      mBusOrder_ID:=OS.SQLSelectFirstAsString('Select max(BusOrder_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.oid),'');
      mTO:='';
       if not(NxIsEmptyOID(mOrder_ID)) then begin
         mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
         mOrderBO.Load(mOrder_ID,nil);
         mLogs.Add(DateTimeToStr(now)+ ' '+mbo.DisplayName);
         try
          mTO:=mOrderBO.GetFieldValueAsString('CorrectedBy_ID.Address_ID.Email');
         except

         end;
         if not NxIsValidEMail(mTO,false) then
          mTO:=mOrderBO.GetFieldValueAsString('CreatedBy_ID.Address_ID.Email');
         mOrderBO.free;
       end;
       if not(NxIsValidEMail(mTO,false)) then mTO:='obchod@zjp.cz';
       //cílový email martin.janku@zjp.cz změnit na pokud existuje OP, tak emailo z opravil, pak vytvořil když není OP obchod@zjp.cz ostranit i sleou kopii
       SendInternalMail(OS,mTO,'','',
                           'Kandidát na dobropis '+mBO.DisplayName,'',
                           '',mBO.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'obchod@zjp.cz',mbo.oid);
     finally
      mBO.free;
    end;
   end;
  end;
  Success := True;
  LogInfoStr := ''+NxCrLf+mLogs.text;
end;

procedure  CreateICN(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mIIList, mICNList, mVRList:TStringList;
 i:integer;
 mVR_ID:string;
 mImportMan: TNxDocumentImportManager;
 mBO, mTextBO, mOrderBO:TNxCustomBusinessObject;
 mFName, mExternalNumber, mDivision_ID, mBusOrder_ID, mMailText, mSubject, mFirmMail, mMessage, mOrder_ID, mTO:string;
begin
  mIIList:=TStringList.Create;
  OS.SQLSelect('SELECT A.ID FROM IssuedInvoices A WHERE (A.DocQueue_ID = ''5EE0000101'' ) AND (A.PaymentType_ID = ''00000H1000'' ) AND '+
               '(((((A.Amount>=0) and ((A.PaidAmount<=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) or '+
               '((A.Amount <0) and ((A.PaidAmount>=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))))) and a.docdate$date<'+IntToStr(Trunc(Date-10)),mIIList);
  if mIIList.Count>0 then begin
    mMessage:='Vytvořené dobropisy: ';
    for i:=0 to mIIList.count-1 do begin
     try
      mBO:=OS.CreateObject(Class_IssuedInvoice);
      mBO.Load(mIIList.Strings[i],nil);
       mImportMan := NxCreateDocumentImportManager(OS, Class_IssuedInvoice, Class_IssuedCreditNote);
       mImportMan.AddInputDocument(mBO.OID);
       mImportMan.SelectedHeader:=mBO;
       mImportMan.Execute;
       mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','C400000101');
       mImportMan.OutputDocument.SetFieldValueAsString('StoreDocQueue_ID','4500000101');
       //mImportMan.OutputDocument.SetFieldValueAsString('Country_ID', mBO.GetFieldValueAsString('Country_ID'));
       //mImportMan.OutputDocument.SetFieldValueAsString('VATCountry_ID', mBO.GetFieldValueAsString('VATCountry_ID'));
       mImportMan.OutputDocument.SetFieldValueAsString('ReasonDescription','nevyzvednuto');
       mImportMan.OutputDocument.save;
       mMessage:=mMessage+#13#10+mImportMan.OutputDocument.DisplayName;
       mVR_ID:=OS.SQLSelectFirstAsString('Select provide_id from issuedcreditnotes2 where parent_id='+QuotedStr(mImportMan.OutputDocument.OID),'');
       mExternalNumber:=OS.SQLSelectFirstAsString('select distinct (ro.externalnumber) from issuedinvoices2 ii2 '+
                                                   'left join storedocuments2 sd2 on (ii2.providerow_id = sd2.id) '+
                                                   'left join receivedorders2 ro2 on (sd2.providerow_id = ro2.id) '+
                                                   'left join receivedorders ro on (ro.id = ro2.parent_id) '+
                                                   'where ii2.parent_id='+QuotedStr(mBO.OID),'');
       mOrder_ID:=OS.SQLSelectFirstAsString('select distinct (ro.ID) from issuedinvoices2 ii2 '+
                                                   'left join storedocuments2 sd2 on (ii2.providerow_id = sd2.id) '+
                                                   'left join receivedorders2 ro2 on (sd2.providerow_id = ro2.id) '+
                                                   'left join receivedorders ro on (ro.id = ro2.parent_id) '+
                                                   'where ii2.parent_id='+QuotedStr(mBO.OID),'');
       mTO:='';
       if not(NxIsEmptyOID(mOrder_ID)) then begin
         mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
         mOrderBO.Load(mOrder_ID,nil);
         try
          mTO:=mOrderBO.GetFieldValueAsString('CorrectedBy_ID.Address_ID.Email');
         except

         end;
         if not NxIsValidEMail(mTO,false) then
          mTO:=mOrderBO.GetFieldValueAsString('CreatedBy_ID.Address_ID.Email');
         mOrderBO.free;
       end;
       mDivision_ID:=OS.SQLSelectFirstAsString('Select max(division_id) from issuedinvoices2 where parent_id='+QuotedStr(mbo.oid),'');
       mBusOrder_ID:=OS.SQLSelectFirstAsString('Select max(BusOrder_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.oid),'');
       mTextBO:=OS.CreateObject(Class_URBOTexts);
       mTextBO.Load('CE56000101',nil);
       mMailText:=mTextBO.GetFieldValueAsString('X_note');
       mFirmMail:=mbo.GetFieldValueAsString('Firm_ID.electronicAddress_ID.Email');
       if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=mbo.GetFieldValueAsString('Firmoffice_ID.Address_ID.Email');
       if not(NxIsBlank(mExternalNumber)) then begin
        mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#DOB_CIS#',mImportMan.OutputDocument.DisplayName,[srAll]);
        mSubject:=NxSearchReplace(mSubject,'#CISLO#',mbo.DisplayName,[srAll]);
        mMailText:=NxSearchReplace(mMailText,'#invoicenumber#',mbo.DisplayName,[srAll]);
        mMailText:=NxSearchReplace(mMailText,'#externalnumber#',mExternalNumber,[srAll]);
       end else begin
        mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#DOB_CIS#',mImportMan.OutputDocument.DisplayName,[srAll]);
        mSubject:=NxSearchReplace(mSubject,'#CISLO#',mbo.DisplayName,[srAll]);
        mMailText:=NxSearchReplace(mMailText,'#invoicenumber#',mbo.DisplayName,[srAll]);
        mMailText:=NxSearchReplace(mMailText,'#externalnumber#',' bez ext. čísla',[srAll]);
       end;
       mICNList:=TStringList.create;
       mVRList:=TStringList.Create;
       mICNList.Add(mImportMan.OutputDocument.OID);
       mVRList.Add(mVR_ID);
       mFName:=NxSearchReplace(mImportMan.OutputDocument.DisplayName,'/','-',[srall])+'.pdf';
       try
         CFxReportManager.PrintByIDs(NxCreateContext(OS),mICNList,GetDynSource(OS,'T200000001'),'T200000001',rtoFile,pekPDF,NxGetTempdir,mfName);
         //CFxReportManager.PrintByIDs(NxCreateContext(OS),mVRList,GetDynSource(OS,'7000000001'),'7000000001',rtoPrint,pekPDF,'pr109.zjp.cz', '');
       except
        mMessage:=mMessage+#13#10+ExceptionMessage;
       end;
       if not(NxIsValidEMail(mTO,false)) then mTO:='obchod@zjp.cz';
       //cílový email martin.janku@zjp.cz změnit na pokud existuje OP, tak emailo z opravil, pak vytvořil když není OP obchod@zjp.cz ostranit i sleou kopii
       SendInternalMail(OS,mTO,'','',
                           'Nový automatický dobropis '+mImportMan.OutputDocument.DisplayName,'',
                           '',mImportMan.OutputDocument.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'obchod@zjp.cz',mbo.oid);
       if FileExists(NxGetTempdir+'\'+mfName) then begin
        SendInternalMail(OS, mTO,'','',
                           mSubject,mMailText,
                           NxGetTempdir+'\'+mfName,mImportMan.OutputDocument.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'obchod@zjp.cz',mBO.oid);
        DeleteFile(NxGetTempdir+'\'+mfName);
       end else begin
         SendInternalMail(OS, mTO,'','',
                           mSubject,mMailText,
                           '',mImportMan.OutputDocument.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'obchod@zjp.cz',mbo.oid);
       end;
       //tisk
        CFxReportManager.PrintByIDs(NxCreateContext(OS),mVRList,GetDynSource(OS,'5GA0000101'),'5GA0000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');

       //konec tisku
       mICNList.free;
       mVRList.free;
      except
        mMessage:=mMessage+#13#10+'Faktura '+mBO.DisplayName;
      end;

    end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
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


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
        ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string; aII_ID:string;);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient,mUserXLink:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','2020000101');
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




     mMailBO.Save;
     try
                              mUserXLink := aOS.CreateObject(Class_UserXLink);
                              mUserXLink.New;
                              mUserXLink.Prefill;
                              mUserXLink.SetFieldValueAsString('SourceCLSID', Class_EmailSent);
                              mUserXLink.SetFieldValueAsString('Source_ID', mMailBO.OID);
                              mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_IssuedInvoice);
                              mUserXLink.SetFieldValueAsString('Destination_ID', aII_ID);
                              mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                              mUserXLink.SetFieldValueAsString('Description', ASubject);
                              mUserXLink.Save;
                              mUserXLink.free;
     except

     end;
     mMailBO.free;

  end;
end;


begin
end.