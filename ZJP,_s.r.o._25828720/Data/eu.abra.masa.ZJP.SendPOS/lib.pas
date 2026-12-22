procedure PrintPDFDoc(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList, mPOSDocList, mPrintList, mLogs, mAttachList:TStringList;
 i,j:integer;
 mPOSDocBO:TNxCustomBusinessObject;
 mFileName, mFirm_ID, mTargetEmail:string;
begin
  mFirmList:=TStringList.Create;
  mPOSDocList:=TStringList.Create;
  mAttachList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mPrintList:=TStringList.Create;
  mLogs.add(DateTimeToStr(Now)+' _____________________');
  OS.SQLSelect('Select id from firms where X_POSDocumentsEmail like '+QuotedStr('%@%')+' and firm_ID is null and hidden=''N'' ',mFirmList);
  mLogs.add(DateTimeToStr(Now)+' Počet firem: '+IntToStr(mFirmList.count));
  if mFirmList.Count>0 then begin
    for i:=0 to mFirmList.count-1 do begin
       mFirm_ID:=mFirmList.Strings[i];
       mTargetEmail:=OS.SQLSelectFirstAsString('Select X_POSDocumentsEmail from firms where id='+QuotedStr(mFirm_ID),'');
       mLogs.add(DateTimeToStr(Now)+' ID firmy '+mFirm_ID+' cílový email: '+mTargetEmail);
       mPOSDocList.Clear;
       mAttachList.Clear;
       OS.SQLSelect('SELECT A.ID FROM POSDocuments A JOIN Firms F ON F.ID=A.Firm_ID '+
                    'WHERE (A.DocDate$DATE >= '+NxFloatToIBStr(date-1)+') AND (F.ID='+QuotedStr(mFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+QuotedStr(mFirm_ID)+')))', mPOSDocList);
       mLogs.add(DateTimeToStr(Now)+' '+'SELECT A.ID FROM POSDocuments A JOIN Firms F ON F.ID=A.Firm_ID '+
                    'WHERE (A.DocDate$DATE >= '+NxFloatToIBStr(date-1)+') AND (F.ID='+QuotedStr(mFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+QuotedStr(mFirm_ID)+')))');
       if mPOSDocList.count>0 then begin

         for j:=0 to mPOSDocList.count-1 do begin
           mPrintList.Clear;
           mPOSDocBO:=OS.CreateObject(Class_POSDocument);
           mPOSDocBO.Load(mPOSDocList.strings[j],nil);
           mPrintList.Add(mPOSDocBO.OID);
           mFileName:=NxSearchReplace(mPOSDocBO.DisplayName,'/','-',[srAll])+'.pdf';
           mLogs.Add(DateTimeToStr(Now)+' '+mPOSDocBO.DisplayName+' '+mFileName);
           CFxReportManager.PrintByIDs(NxCreateContext_1(mPOSDocBO),mPrintList,GetDynSource(OS,'9K10000001'), '9K10000001',rtoFile,pekPDF,NxGetTempDir,mFileName);
           mAttachList.Add(NxGetTempDir+mFileName);
           mPOSDocBO.free;
         end;
         SendInternalMail(OS, mTargetEmail,'','',
                          'Účtenky ze dne '+FormatDateTime('d.m.yyyy', date-1),'Dobrý den, v příloze jsou jednotlivé účtenky','','',
                          mFirm_ID,'1000000101','','2020000101',mAttachList, mPOSDocList);
         for j:=0 to mAttachList.count-1 do begin
          if FileExists(mAttachList.Strings[j]) then DeleteFile(mAttachList.Strings[j]);
         end;
       end;
    end;
  end;
  mLogs.add(DateTimeToStr(Now)+' _____________________');
  Success := True;
  LogInfoStr := ''+NxCrlf+mLogs.Text;
end;



procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String;
                           ASubject:String; ABody:String; AAtachement, AAtachement2:String; AFirm_ID:String; ADivision_ID:String;
                           ABusTransaction_ID:String; aAccount_ID:string; mAttachList, mPOSList:TStringList);
Var
  mMailBO, mUserXLink:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
  i:integer;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID',aAccount_ID);
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailBO.SetFieldValueAsString('BodySavedAs','1');
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusTransaction_ID',ABusTransaction_ID);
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
     for i:=0 to mAttachList.count-1 do TNxEmailSent(mMailBO).AttachFile(mAttachList.Strings[i]);
     if not(AAtachement='') then begin
      TNxEmailSent(mMailBO).AttachFile(AAtachement);
     end;
     if not(AAtachement2='') then begin
      TNxEmailSent(mMailBO).AttachFile(AAtachement2);
     end;
     mMailBO.Save;
     // vytvořit userxlink
     for i:=0 to mPOSList.count-1 do begin
      try
        mUserXLink := aOS.CreateObject(Class_UserXLink);
        mUserXLink.New;
        mUserXLink.Prefill;
        mUserXLink.SetFieldValueAsString('SourceCLSID', Class_EmailSent);
        mUserXLink.SetFieldValueAsString('Source_ID', mMailBO.OID);
        mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_POSDocument);
        mUserXLink.SetFieldValueAsString('Destination_ID', mPOSList.Strings[i]);
        mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
        mUserXLink.SetFieldValueAsString('Description', ASubject);
        mUserXLink.Save;
        mUserXLink.free;
      except
        CFxLog.SaveLog(NxCreateContext(aOS),'LA','Chyba XLINK',ExceptionMessage,2,Now);
      end;
     end;

     mMailBO.free;

  end;
end;

function GetDynSource(AOS : TNxCustomObjectSpace; AValue : string) : String;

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