{
Vyvolává se po uložení vlastních dat objektu do databáze.

}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mUserXlink_ID, mFirmMail, mFPEmail, mMailText, mSubject, mDivision_ID, mBusOrder_ID:string;
 mTextBO, mOrderBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mExternalNumber, fName:string;
 mPrintList, mErrorList:TStringList;
begin
    if not(self.GetFieldValueAsBoolean('Finished')) and
       not(self.GetFieldValueAsString('Firm_ID.OrgIdentNumber')='25828720') and
       not(self.GetFieldValueAsBoolean('X_PDFSigned')) and
       self.GetFieldValueAsBoolean('IsAvailableForDelivery') and
       (self.GetFieldValueAsString('PMState_ID')='SDDEF00000')and
       (self.GetFieldValueAsString('TransportationType_ID')='00000O1000') and
       (self.GetFieldValueAsString('DocQueue_ID') in ['4EE0000101']) then begin
        mOS:=self.ObjectSpace;
        mUserXlink_ID:=mOS.SQLSelectFirstAsString('select id from userxlinks where sourceclsid='+QuotedStr(Class_EmailSent)+
                                        ' and destinationclsid='+QuotedStr(Class_BillOfDelivery)+
                                        ' and destination_id='+QuotedStr(self.OID),'');
        if NxIsEmptyOID(mUserXlink_ID) then begin
           mExternalNumber:=mOS.SQLSelectFirstAsString('Select distinct(ro.externalNumber) from storedocuments2 sd2 '+
                                                       'left join receivedorders2 ro2 on sd2.providerow_id=ro2.id '+
                                                       'left join receivedorders ro on ro.id=ro2.parent_id '+
                                                       'where sd2.parent_id='+QuotedStr(Self.OID),'');
           mDivision_ID:=mOS.SQLSelectFirstAsString('Select max(division_id) from storedocuments2 where parent_id='+QuotedStr(self.oid),'');
           mBusOrder_ID:=mOS.SQLSelectFirstAsString('Select max(BusOrder_ID) from storedocuments2 where parent_id='+QuotedStr(self.oid),'');
           mTextBO:=mOS.CreateObject(Class_URBOTexts);
           mTextBO.Load('AD56000101',nil);
           mMailText:=mTextBO.GetFieldValueAsString('X_note');
           mFirmMail:='';
           mFPEmail:='';
           mFPEmail:=mOS.SQLSelectFirstAsString('Select a.email from firmpersons fpa left join addresses a on a.id=fpa.address_id where fpa.parent_id='
                +Quotedstr(self.GetFieldValueAsString('Firm_ID'))+' and fpa.person_id='+Quotedstr(self.GetFieldValueAsString('Person_ID')),'');
           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=mFPEmail;
           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=Self.GetFieldValueAsString('Firmoffice_ID.Address_ID.Email');
           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=Self.GetFieldValueAsString('Firmoffice_ID.ElectronicAddress_ID.Email');
           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=Self.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=Self.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
           if not(NxIsBlank(mExternalNumber)) then begin
            mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#CISLO#',mExternalNumber,[srAll]);
            mMailText:=NxSearchReplace(mMailText,'#externalnumber#',mExternalNumber,[srAll]);
           end else begin
            mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#CISLO#',Self.DisplayName,[srAll]);
            mMailText:=NxSearchReplace(mMailText,'#externalnumber#',self.DisplayName,[srAll]);
           end;
           mPrintList:=TStringList.create;
           mPrintList.Add(self.OID);
           fname:=NxSearchReplace(Self.DisplayName,'/','-',[srall])+'.pdf';
           try
             CFxReportManager.PrintByIDs(NxCreateContext_1(self),mPrintList,GetDynSource(mos,mTextBO.GetFieldValueAsString('X_FormBOD_ID')),
               mTextBO.GetFieldValueAsString('X_FormBOD_ID'),rtoFile,pekPDF,NxGetTempdir,fName);
           except

           end;
           if FileExists(NxGetTempdir+'\'+fName) then begin
            SendInternalMail(mOS, mFirmMail,'','stanislav.studeny@zjp.cz',
                               mSubject,mMailText,
                               NxGetTempdir+'\'+fName,self.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'stanislav.studeny@zjp.cz',self.oid);
            DeleteFile(NxGetTempdir+'\'+fName);
           end else begin
             SendInternalMail(mOS, mFirmMail,'','stanislav.studeny@zjp.cz',
                               mSubject,mMailText,
                               '',self.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'stanislav.studeny@zjp.cz',self.oid);
           end;
           mPrintList.free;
        end;
    end;
end;


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
        ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string; aBOD_ID:string;);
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
                              mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_BillOfDelivery);
                              mUserXLink.SetFieldValueAsString('Destination_ID', aBOD_ID);
                              mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                              mUserXLink.SetFieldValueAsString('Description', ASubject);
                              mUserXLink.Save;
                              mUserXLink.free;
     except

     end;
     mMailBO.free;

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