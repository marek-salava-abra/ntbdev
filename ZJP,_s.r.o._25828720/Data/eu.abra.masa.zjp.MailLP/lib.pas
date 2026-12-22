uses '.fce';

procedure GenMailLP (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);

var
 mMailList, mPrintList, mInvList:TStringList;
 mFirmMail,mDivisionMail, mDateString, mReplyTo, mReminderEmail:String;
 mSQL:String;
 mIIBO,mPDMBO, mTextBO, mOrderBO:TNxCustomBusinessObject;
 mIIRow:TNxCustomBusinessMonikerCollection;
 mBusOrder_id, mDivision_ID:String;
 i,j,k :Integer;
 fName, mText_ID:String;
 mIDList, mTextList:TStringList;
 mMailText, mMena, mForm_ID, mSubject, mDL_ID, mMessage:string;
begin
      mMessage:='';
      mTextBO:=OS.CreateObject(Class_URBOTexts);
      mTextBO.Load('2D36000101',nil);
      if not(NxIsEmptyOID(mTextBO.GetFieldValueAsString('X_Form_ID'))) then begin
        mIDList:=TStringList.Create;
        OS.SQLSelect('SELECT A.ID FROM PDMIssuedDocs A '+
                            'left join PDMPostProviders B on b.id=a.PostProvider_ID '+
                            'WHERE a.X_MailSent='+Quotedstr('N')+' and A.X_LP_State_ID = '
                            +QuotedStr('4D26000101')+' and a.X_LP_IsInClosingDay=''A'' and a.X_LP_SourceCLSID='
                            +QuotedStr('050I5SAOS3DL3ACU03KIU0CLP4'),mIDList);
        for i:=0 to mIDList.count-1 do begin
           mPrintList:=TStringList.Create;
           mDivision_ID:='';
           mDivisionMail:='';
           mBusOrder_id:='';
           mReminderEmail:='Prázdný';
           mPDMBO:= OS.CreateObject(Class_PDMIssuedDoc);
           mMailText:=mTextBO.GetFieldValueAsString('X_note');
           mPDMBO.Load(mIDList.Strings[i],nil);
           mForm_ID:=mTextBO.GetFieldValueAsString('X_Form_ID');
           mInvList:=TStringList.create;
           os.SQLSelect(format('select distinct(ii2.parent_id) from storedocuments2 sd2 join issuedinvoices2 ii2 on sd2.id=ii2.providerow_id where sd2.parent_id=''%s'' ',[mPDMBO.GetFieldValueAsString('X_LP_Source_ID')]),mInvList);
           if mInvList.Count=1 then begin
            Try
             mIIBO:=os.CreateObject(Class_IssuedInvoice);
             mIIBO.Load(mInvList.strings[0],nil);
             if true then begin
             //if mIIBO.GetFieldValueAsString('DocQueue_ID.Code')='FVESH' then begin
                 mMailText:=mTextBO.GetFieldValueAsString('X_Note');
                 mPrintList.Add(mIIBO.OID);
                 if mIIBO.GetFieldValueAsString('Currency_ID.Code')='CZK' then mMena:='Kč' else mMena:=mIIBO.GetFieldValueAsString('Currency_ID.Code');
                 mMailText:=NxSearchReplace(mMailText,'#externalnumber#',mPDMBO.GetFieldValueAsString('X_LP_OrderNumber'),[srAll]);
                 mMailText:=NxSearchReplace(mMailText,'#URLtrackingnumber#',mPDMBO.GetFieldValueAsString('X_LP_Tracking_URL'),[srAll]);
                 mMailText:=NxSearchReplace(mMailText,'#dopravce#',mIIBO.GetFieldValueAsString('TransportationType_ID.Name'),[srAll]);
               mFirmMail:=mIIBO.GetFieldValueAsString('FirmOffice_ID.electronicAddress_ID.Email');
               if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=mIIBO.GetFieldValueAsString('Firmoffice_ID.Address_ID.Email');
               if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=mIIBO.GetFieldValueAsString('Firm_ID.electronicAddress_ID.Email');
               if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=mIIBO.GetFieldValueAsString('Firm_ID.Address_ID.Email');
             //mMailText:=NxSearchReplace(mMailText,'#TEMP#','email by byl odeslán na adresu :'+mFirmMail,[srall]);
               mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#CISLO#',mPDMBO.GetFieldValueAsString('X_LP_OrderNumber'),[srAll]);
               if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:='stanislav.studeny@zjp.cz';
               fname:=NxSearchReplace(mIIBO.DisplayName,'/','-',[srall])+'.pdf';
               CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO),mPrintList,GetDynSource(os,mTextBO.GetFieldValueAsString('X_Form_ID')),mForm_ID,rtoFile,pekPDF,NxGetTempdir,fName);
               SendInternalMail(OS, mFirmMail,'','stanislav.studeny@zjp.cz',
                                 mSubject,mMailText,
                                 NxGetTempdir+'\'+fName,mPDMBO.GetFieldValueAsString('Firm_ID'),mPDMBO.GetFieldValueAsString('Division_ID'),mPDMBO.GetFieldValueAsString('BusOrder_ID'), mReplyTo,'','');
               DeleteFile(NxGetTempdir+'\'+fName);
             //LogInfoStr:=LogInfoStr+'Doklad '+Miibo.DisplayName+' '+ mIIBO.GetFieldValueAsString('Firm_ID.name')+' email pro upomínky '+mFirmMail+Chr(10)+Chr(13);


               mPDMBO.SetFieldValueAsBoolean('X_MailSent',True);
               mPDMBO.save;
               mMessage:=mMessage+#13#10+'pošta záznam '+mPDMBO.DisplayName+' faktura '+mIIBO.DisplayName;
               mIIBO.Free;
              end;
            except
              mMessage:=mMessage+#13#10+'pošta záznam '+mPDMBO.DisplayName;
            end;

           mPDMBO.free;
           mOrderBO.free;

           mPrintList.free;
           end;
           mInvList.free;
        end;

      end;
   LogInfoStr:=IntToStr(mIDList.count)+mMessage;
   mIDList.free;
end;


begin
end.