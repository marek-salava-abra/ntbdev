procedure  GenerateZLV(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:Integer;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mZLV_ID:string;
begin
  //3040000101
 mList:=TStringList.Create;
 OS.SQLSelect('Select id from receivedorders where pmstate_id='+QuotedStr('3040000101')+' and X_IDI_generated='+QuotedStr('N')+' and docqueue_id='+QuotedStr('1F70000101'),mList);
 if mlist.count>0 then begin
  for i:=0 to mlist.count-1 do begin
      mBO:=OS.CreateObject(Class_ReceivedOrder);
      mBO.Load(mlist.strings[i],nil);
         mZLV_ID:=GetZLV_ID(OS,mBO.OID);
          if NxIsEmptyOID(mZLV_ID) then begin
                        mInputParams := TNxParameters.Create;
                        mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                        mParam.AsString := 'N000000101';
                        mImportMan := NxCreateDocumentImportManager(OS, Class_ReceivedOrder, Class_IssuedDepositInvoice);
                        mImportMan.LoadParams(mInputParams);
                        mImportMan.AddInputDocument(mBO.OID);
                        mImportMan.Execute;
                        mImportMan.OutputDocument.SetFieldValueAsString('ReceivedOrder_ID', mBO.OID);
                        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','N000000101');
                        mImportMan.OutputDocument.SetFieldValueAsString('VarSymbol',mBO.GetFieldValueAsString('ExternalNumber'));
                        mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                        mImportMan.OutputDocument.SetFieldValueAsString('PaymentType_ID',mBO.GetFieldValueAsString('PaymentType_ID'));
                        mImportMan.OutputDocument.SetFieldValueAsString('Currency_ID',mBO.GetFieldValueAsString('Currency_ID'));
                        mImportMan.OutputDocument.SetFieldValueAsString('BankAccount_ID',mBO.GetFieldValueAsString('BankAccount_ID'));
                        mImportMan.OutputDocument.save;
                        mImportMan.free;
          end;
      mBO.SetFieldValueAsBoolean('X_IDI_generated', true);
      mbo.save;
      mbo.free;
  end;
 end;
  Success := True;
  LogInfoStr := 'Celkem zpracováno '+IntToStr(mList.count)+' objednávek';
end;

//2130000101

procedure GenerateMailPersonalPickup(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:Integer;
 mBO, mTextBO:TNxCustomBusinessObject;
 mMailText, mSubject,mReplyTo,mFirmMail:string;
begin
  //3040000101
 mTextBO:=OS.CreateObject(Class_URBOTexts);
 mTextBO.Load('16P1000101',nil);
 mList:=TStringList.Create;
 OS.SQLSelect('Select id from receivedorders where pmstate_id='+QuotedStr('5040000101')+' and X_PP_Mail='+QuotedStr('N')+' and docqueue_id='+QuotedStr('1F70000101'),mList);
 if mlist.count>0 then begin
  for i:=0 to mlist.count-1 do begin
      mBO:=OS.CreateObject(Class_ReceivedOrder);
      mBO.Load(mlist.strings[i],nil);
      mFirmMail:=mBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
      mSubject:=mTextBO.GetFieldValueAsString('X_Subject');
      mSubject:=NxSearchReplace(mSubject,'#CISLO#',mBO.GetFieldValueAsString('ExternalNumber'),[srAll]);
      mMailText:=mTextBO.GetFieldValueAsString('X_Note');
      mMailText:=NxSearchReplace(mMailText,'#CISLO#',mBO.GetFieldValueAsString('ExternalNumber'),[srAll]);
      SendInternalMail(OS,'2130000101', mFirmMail,'','',
                               mSubject,mMailText,
                               '',mBO.GetFieldValueAsString('Firm_ID'),'2100000101','', 'eshop@olejspol.cz',mBO.OID,2);
      mBO.SetFieldValueAsBoolean('X_PP_Mail', true);
      mbo.save;
      mbo.free;
  end;
 end;
  Success := True;
  LogInfoStr := 'Celkem zpracováno '+IntToStr(mList.count)+' objednávek';
end;

procedure PrintOPE(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mPrintList:TStringList;
 i:Integer;
 mBO, mTextBO:TNxCustomBusinessObject;
 mMailText, mSubject,mReplyTo,mFirmMail:string;
begin
  //3040000101
 mTextBO:=OS.CreateObject(Class_URBOTexts);
 mTextBO.Load('16P1000101',nil);
 mList:=TStringList.Create;
 OS.SQLSelect('Select id from receivedorders where pmstate_id in ('+QuotedStr('1040000101')+','
  +QuotedStr('8040000101')+') and X_PrintedByState='+QuotedStr('N')+' and (docqueue_id in ('+QuotedStr('1F70000101')+','+QuotedStr('1FS0000101')+'))',mList);
 if mlist.count>0 then begin
  for i:=0 to mlist.count-1 do begin
      mPrintList:=TStringList.Create;
      mBO:=OS.CreateObject(Class_ReceivedOrder);
      mBO.Load(mlist.strings[i],nil);
      mPrintList.Add(mBO.OID);
      CFxReportManager.PrintByIDs(NxCreateContext(OS),mPrintList,GetDynSource(OS,'2E30000101'),'2E30000101',rtoPrint,pekPDF,'MF440 Series', '');
      mBO.SetFieldValueAsBoolean('X_PrintedByState', true);
      mbo.save;
      mbo.free;
      mPrintList.free;
  end;
 end;
  Success := True;
  LogInfoStr := 'Celkem zpracováno '+IntToStr(mList.count)+' objednávek';
end;

function GetZLV_ID(AOS : TNxCustomObjectSpace; aOrder_ID: string) : string;
const
  cSQL = 'SELECT ID FROM IssuedDInvoices WHERE ReceivedOrder_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aOrder_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

procedure CheckPayment (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mList:TStringList;
  mOrderBO, mMailTextBO:TNxCustomBusinessObject;
  i,j:integer;
  mRows:TNxCustomBusinessMonikerCollection;
  mBool:Boolean;
  mBody, mSubject, mTo:string;
begin
  mList:=TStringList.Create;
  os.SQLSelect(format('SELECT a.receivedorder_id FROM IssuedDInvoices A '+
                      'left join receivedorders ro on ro.id=a.receivedorder_id '+
                      'WHERE (A.Amount  = A.PaidAmount) '+
                      'AND (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= %s) and (PFD.DocDate$DATE < %s) '+
                      'and PFD.PDocumentType = '+QuotedStr('10')+' and PFD.PDocument_ID = A.ID)) and ro.pmstate_id='+QuotedStr('3040000101')+
                      ' and ro.docqueue_id='+Quotedstr('1F70000101'),[IntToStr(Trunc(date-7)), IntToStr(trunc(date+1))]),mList);
  if mList.count>0 then begin
   for i:=0 to mlist.count-1 do begin
    mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
    mOrderBO.Load(mlist.Strings[i],nil);
    mOrderBO.SetFieldValueAsString('PMState_ID','1040000101');
    mOrderBO.Save;
    mOrderBO.Free;
   end;
  end;
  Success := True;
  LogInfoStr := '';
end;

Function SendInternalMail(var AOS:TNxCustomObjectSpace;var AEmailAccount_ID, ATo, ACC, ABCC, ASubject, ABody, AAtachement, AFirm_ID, ADivision_ID, ABusOrder_ID, AReplyTo, aDocumentID:string;
                          var aType:integer):string;
Var
  mMailBO,mUserXLink,mMailRecipient:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
begin
  Result:='';
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject(Class_EmailSent);
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID',AEmailAccount_ID);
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
     Result:=mMailBO.DisplayName;
     if not(NxIsEmptyOID(aDocumentID)) then begin
     mUserXLink := aOS.CreateObject(Class_UserXLink);
      try
        mUserXLink.New;
        mUserXLink.Prefill;
        if aType=1 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedInvoice);
        if aType=2 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ReceivedOrder);
        if aType=3 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedCreditNote);
        if aType=4 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedOffer);
        if aType=5 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedDepositInvoice);
        mUserXLink.SetFieldValueAsString('Source_ID', aDocumentID);
        mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_EmailSent);
        mUserXLink.SetFieldValueAsString('Destination_ID', mMailBO.OID);
        mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
        mUserXLink.SetFieldValueAsString('Description',ASubject);
        mUserXLink.Save;
      finally
        mUserXLink.Free;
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

begin
end.