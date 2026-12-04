uses 'eu.vpo.constants.const';

procedure GenerateEmailForWWWReclamation(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mRequestList, mLogs:TStringList;
 mRequestBO, mPostOfficeBO, mTextBO:TNxCustomBusinessObject;
 i:integer;
 mDefaultEmail, mPostCode, mPostOffice_ID, mTargetMails, mMailBody, mSubject, mDir:string;
 mTargetMailList, mDivisionList:TStringList;
begin
  mRequestList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mLogs.add(' ');
  mTextBO:=OS.CreateObject(Class_BO_MailText);
  mTextBO.Load('~00000BGNX',nil);
  mLogs.Add(DateTimeToStr(Now)+'_____________________________');
  mLogs.Add(DateTimeToStr(Now)+' dotaz na nezpracované WWW reklamace');
  OS.SQLSelect('Select A.id from defrolldata A where A.clsid='+QuotedStr(Class_BO_Demands)+' and A.hidden=''N'' and A.X_CopyFile=''N''  and exists (SELECT 1 FROM USERDATA WHERE FIELDCODE=2000007 AND CLSID=''CSN0ALC0SOOOXII1OPETMYXKZ4'' AND ID = A.ID AND  (STRINGFIELDVALUE = ''2'' or STRINGFIELDVALUE = ''3''))', mRequestList);
  mDefaultEmail:=OS.SQLSelectFirstAsString('SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000021 and ud.id=''1W10000101'' ','');
  mLogs.Add(DateTimeToStr(Now)+' počet požadavků: '+IntToStr(mRequestList.Count)+'   výchozí email '+mDefaultEmail);
    if mRequestList.count>0 then begin
      for i:=0 to mRequestList.count-1 do begin
        mPostCode:='';
        mTargetMails:='';
        mRequestBO:=OS.CreateObject(Class_BO_Demands);
        mRequestBO.Load(mRequestList.strings[i],nil);
        mDir:=cRootPath01+'vpo\B_abra\WWW\'+mRequestBO.GetFieldValueAsString('Code')+'\';
        mLogs.Add(DateTimeToStr(Now)+' zpracovávám požadavek '+mRequestBO.DisplayName);
        mLogs.add(DateTimeToStr(Now)+' adresář '+mDir);
          mSubject:=mTextBO.GetFieldValueAsString('X_Mail_Subject');
          mMailBody:=mTextBO.GetFieldValueAsString('X_Note');
          mMailBody:=NxSearchReplace(mMailBody,'#Prijemci#',mTargetMails,[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#CreationDate#',DateTimeToStr(mRequestBO.GetFieldValueAsDateTime('U_CreationDate')),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#FirstName#',mRequestBO.GetFieldValueAsString('U_FirstName'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#LastName#',mRequestBO.GetFieldValueAsString('U_LastName'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Street#',mRequestBO.GetFieldValueAsString('U_Street'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#City#',mRequestBO.GetFieldValueAsString('U_City'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#PostCode#',mRequestBO.GetFieldValueAsString('U_PostCode'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Email#',mRequestBO.GetFieldValueAsString('U_Email'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Phone#',mRequestBO.GetFieldValueAsString('U_Phone'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#CompanyName#',mRequestBO.GetFieldValueAsString('U_CompanyName'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#OrgIdentNumber#',mRequestBO.GetFieldValueAsString('U_OrgIdentNumber'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#StreetBuildingSite#',mRequestBO.GetFieldValueAsString('U_StreetBuildingSite'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#CityBuildingSite#',mRequestBO.GetFieldValueAsString('U_CityBuildingSite'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#PostCodeBuildingSite#',mRequestBO.GetFieldValueAsString('U_PostCodeBuildingSite'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Construction_Type#',mRequestBO.GetFieldValueAsString('U_Construction_Type'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Contractor#',mRequestBO.GetFieldValueAsString('U_Contractor'),[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_WindowProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#WindowProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#WindowProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_DoorProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#DoorProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#DoorProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_GarageDoorProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#GarageDoorProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#GarageDoorProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_ExternalShadingProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#ExternalShadingProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#ExternalShadingProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_OtherProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#OtherProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#OtherProducts#','Ne',[srAll]);
          case mRequestBO.GetFieldValueAsInteger('U_FormType') of
           2: mMailBody:=NxSearchReplace(mMailBody,'#FormType#','Reklamace',[srAll]);
           3: mMailBody:=NxSearchReplace(mMailBody,'#FormType#','Servis',[srAll]);
          end;
          case mRequestBO.GetFieldValueAsInteger('U_Referral') of
           0: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','',[srAll]);
           1: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Od někoho známého',[srAll]);
           2: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Ze sociálních sítí',[srAll]);
           3: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Z reklamy na internetu',[srAll]);
           4: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Z rádia',[srAll]);
           5: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Odjinud',[srAll]);
          end;
          mMailBody:=NxSearchReplace(mMailBody,'#Referral_Other#',mRequestBO.GetFieldValueAsString('U_Referral_Other'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Note#',mRequestBO.GetFieldValueAsString('X_Note'),[srAll]);
          SendInternalMail(OS,mDefaultEmail,'','',mRequestBO.GetFieldValueAsString('Code')+' '+mSubject,mMailBody,'','AAA1000000','V000000101','',mRequestBO.OID, mDir);
        mRequestBO.SetFieldValueAsBoolean('X_CopyFile',true);
        if mRequestBO.NeedSave then mRequestBO.save;
        mRequestBO.free;
      end;
    end;
  mLogs.Add(DateTimeToStr(Now)+'_____________________________');
  Success := True;
  LogInfoStr := mLogs.text;
  mLogs.Free;
  mRequestList.Free;
end;

procedure GenerateEmailForWWWRequests(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mRequestList, mLogs:TStringList;
 mRequestBO, mPostOfficeBO, mTextBO, mText2BO, mText3BO:TNxCustomBusinessObject;
 i:integer;
 mDefaultEmail, mPostCode, mPostOffice_ID, mTargetMails, mMailBody, mSubject, mMailBodyPrijato, mSubjectPrijato, mMailBodyNeobsluh, mSubjectNeobsluh, mDir, mReason:string;
 mTargetMailList, mDivisionList:TStringList;
 mNotFoundPost, mFoundPostNoDivisions:Boolean;
begin
  mRequestList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mTargetMailList:=TStringList.Create;
  mTargetMailList.Delimiter:=';';
  mDivisionList:=TStringList.Create;
  mDivisionList.Delimiter:=';';
  mLogs.add(' ');
  mTextBO:=OS.CreateObject(Class_BO_MailText);
  mTextBO.Load('~00000BGBN',nil);
  mText2BO:=OS.CreateObject(Class_BO_MailText);
  mText2BO.Load('~00000BGBO',nil);             //potvrzení přijetí
  mSubjectPrijato:=mText2BO.GetFieldValueAsString('X_Mail_Subject');
  mMailBodyPrijato:=mText2BO.GetFieldValueAsString('X_Note');
  mText3BO:=OS.CreateObject(Class_BO_MailText);
  mText3BO.Load('~00000BGBP',nil);              //neobsluhovaný region
  mSubjectNeobsluh:=mText3BO.GetFieldValueAsString('X_Mail_Subject');
  mMailBodyNeobsluh:=mText3BO.GetFieldValueAsString('X_Note');
  mLogs.Add(DateTimeToStr(Now)+'_____________________________');
  mLogs.Add(DateTimeToStr(Now)+' dotaz na nezpracované WWW požadavky');
  OS.SQLSelect('Select A.id from defrolldata A where A.clsid='+QuotedStr(Class_BO_Demands)+' and A.hidden=''N'' and A.X_CopyFile=''N''  and exists (SELECT 1 FROM USERDATA WHERE FIELDCODE=2000007 AND CLSID=''CSN0ALC0SOOOXII1OPETMYXKZ4'' AND ID = A.ID AND  STRINGFIELDVALUE = ''1'')', mRequestList);
  mDefaultEmail:=OS.SQLSelectFirstAsString('SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000020 and ud.id=''1W10000101'' ','');
  mLogs.Add(DateTimeToStr(Now)+' počet požadavků: '+IntToStr(mRequestList.Count)+'   výchozí email '+mDefaultEmail);
    if mRequestList.count>0 then begin
      for i:=0 to mRequestList.count-1 do begin
        mNotFoundPost:=false;
        mFoundPostNoDivisions:=false;
        mPostCode:='';
        mReason:='';
        mTargetMails:='';
        mTargetMailList.Clear;
        mDivisionList.Clear;
        mRequestBO:=OS.CreateObject(Class_BO_Demands);
        mRequestBO.Load(mRequestList.strings[i],nil);
        mDir:=cRootPath01+'vpo\B_abra\WWW\'+mRequestBO.GetFieldValueAsString('Code')+'\';
        mLogs.Add(DateTimeToStr(Now)+' zpracovávám požadavek '+mRequestBO.DisplayName);
        mLogs.add(DateTimeToStr(Now)+' adresář '+mDir);
        if NxIBStrToFloat(NxSearchReplace(mRequestBO.GetFieldValueAsString('U_PostCodeBuildingSite'),' ','',[srAll]))>0 then begin
         //mLogs.Add(DateTimeToStr(Now)+' PSČ stavba bylo numerické a vyplněné');
         mPostCode:=NxSearchReplace(mRequestBO.GetFieldValueAsString('U_PostCodeBuildingSite'),' ','',[srAll]);
        end else begin
         //mLogs.Add(DateTimeToStr(Now)+' PSČ stavba bylo neplatné');
        end;
        if NxIBStrToFloat(NxSearchReplace(mRequestBO.GetFieldValueAsString('U_PostCode'),' ','',[srAll]))>0 then begin
         if NxIsBlank(mPostCode) then mPostCode:=NxSearchReplace(mRequestBO.GetFieldValueAsString('U_PostCode'),' ','',[srAll]);
         //mLogs.Add(DateTimeToStr(Now)+' PSČ bylo numerické a vyplněné')
        end else begin
         //mLogs.Add(DateTimeToStr(Now)+' PSČ bylo neplatné');
        end;
        mLogs.Add(DateTimeToStr(Now)+' PSČ pro hledání '+mPostCode);
          mPostOffice_ID:=OS.SQLSelectFirstAsString('Select id from postoffices where postcode='+QuotedStr(AnsiLeftStr(mPostCode,3)+' '+AnsiRightStr(mPostCode,2))+' and hidden=''N'' ','');
          if not(NxIsEmptyOID(mPostOffice_ID)) then begin
            mPostOfficeBO:=OS.CreateObject(Class_PostOffice);
            mPostOfficeBO.Load(mPostOffice_ID,nil);
            mLogs.Add(DateTimeToStr(Now)+' '+mPostOfficeBO.DisplayName);
            if mRequestBO.GetFieldValueAsBoolean('U_WindowProducts') then begin
             if (mTargetMailList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_WindowsDivision_ID.X_mail_poptavky'))= -1)
              and not(NxIsBlank(mPostOfficeBO.GetFieldValueAsString('X_WindowsDivision_ID.X_mail_poptavky')))
                then mTargetMailList.Add(mPostOfficeBO.GetFieldValueAsString('X_WindowsDivision_ID.X_mail_poptavky'));
             if (mDivisionList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_WindowsDivision_ID'))= -1)
              and not(NxIsEmptyOID(mPostOfficeBO.GetFieldValueAsString('X_WindowsDivision_ID')))
                then mDivisionList.Add(mPostOfficeBO.GetFieldValueAsString('X_WindowsDivision_ID'));
            end;
            if mRequestBO.GetFieldValueAsBoolean('U_DoorProducts') then begin
             if (mTargetMailList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_DoorsDivision_ID.X_mail_poptavky'))= -1)
              and not(NxIsBlank(mPostOfficeBO.GetFieldValueAsString('X_DoorsDivision_ID.X_mail_poptavky')))
                then mTargetMailList.Add(mPostOfficeBO.GetFieldValueAsString('X_DoorsDivision_ID.X_mail_poptavky'));
             if (mDivisionList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_DoorsDivision_ID'))= -1)
              and not(NxIsEmptyOID(mPostOfficeBO.GetFieldValueAsString('X_DoorsDivision_ID')))
                then mDivisionList.Add(mPostOfficeBO.GetFieldValueAsString('X_DoorsDivision_ID'));
            end;
            if mRequestBO.GetFieldValueAsBoolean('U_GarageDoorProducts') then begin
             if (mTargetMailList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_GarageDepartment_ID.X_mail_poptavky'))= -1)
              and not(NxIsBlank(mPostOfficeBO.GetFieldValueAsString('X_GarageDepartment_ID.X_mail_poptavky')))
                then mTargetMailList.Add(mPostOfficeBO.GetFieldValueAsString('X_GarageDepartment_ID.X_mail_poptavky'));
             if (mDivisionList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_GarageDepartment_ID'))= -1)
              and not(NxIsEmptyOID(mPostOfficeBO.GetFieldValueAsString('X_GarageDepartment_ID')))
                then mDivisionList.Add(mPostOfficeBO.GetFieldValueAsString('X_GarageDepartment_ID'));
            end;
            if mRequestBO.GetFieldValueAsBoolean('U_ExternalShadingProducts') then begin
             if (mTargetMailList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_ShadingDepartment_ID.X_mail_poptavky'))= -1)
              and not(NxIsBlank(mPostOfficeBO.GetFieldValueAsString('X_ShadingDepartment_ID.X_mail_poptavky')))
                then mTargetMailList.Add(mPostOfficeBO.GetFieldValueAsString('X_ShadingDepartment_ID.X_mail_poptavky'));
             if (mDivisionList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_ShadingDepartment_ID'))= -1)
              and not(NxIsEmptyOID(mPostOfficeBO.GetFieldValueAsString('X_ShadingDepartment_ID')))
                then mDivisionList.Add(mPostOfficeBO.GetFieldValueAsString('X_ShadingDepartment_ID'));
            end;
            if mRequestBO.GetFieldValueAsBoolean('U_OtherProducts') then begin
             if (mTargetMailList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_OtherDepartment_ID.X_mail_poptavky'))= -1)
              and not(NxIsBlank(mPostOfficeBO.GetFieldValueAsString('X_OtherDepartment_ID.X_mail_poptavky')))
                then mTargetMailList.Add(mPostOfficeBO.GetFieldValueAsString('X_OtherDepartment_ID.X_mail_poptavky'));
             if (mDivisionList.IndexOf(mPostOfficeBO.GetFieldValueAsString('X_OtherDepartment_ID'))= -1)
              and not(NxIsEmptyOID(mPostOfficeBO.GetFieldValueAsString('X_OtherDepartment_ID')))
                then mDivisionList.Add(mPostOfficeBO.GetFieldValueAsString('X_OtherDepartment_ID'));
            end;
            mPostOfficeBO.free;
            if mTargetMailList.count>0 then begin
             mLogs.Add(DateTimeToStr(Now)+' cílové maily '+mTargetMailList.DelimitedText);
             mTargetMails:=mTargetMailList.DelimitedText;
            end else begin
             mLogs.Add(DateTimeToStr(Now)+' nedohledané maily, pošleme na '+mDefaultEmail);
             mFoundPostNoDivisions:=True;
             mTargetMails:=mDefaultEmail;
            end;
          end else begin
           mLogs.Add(DateTimeToStr(Now)+' Nelze dohledat poštu, pošleme email na '+mDefaultEmail);
           mNotFoundPost:=True;
           mTargetMails:=mDefaultEmail;
          end;
        // tady pošleme mail
          mLogs.Add(DateTimeToStr(Now)+' '+mRequestBO.GetFieldValueAsString('Code')+'   '+mTargetMails);
          mSubject:=mTextBO.GetFieldValueAsString('X_Mail_Subject');
          mMailBody:=mTextBO.GetFieldValueAsString('X_Note');
          mMailBody:=NxSearchReplace(mMailBody,'#Prijemci#',mTargetMails,[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#CreationDate#',DateTimeToStr(mRequestBO.GetFieldValueAsDateTime('U_CreationDate')),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#FirstName#',mRequestBO.GetFieldValueAsString('U_FirstName'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#LastName#',mRequestBO.GetFieldValueAsString('U_LastName'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Street#',mRequestBO.GetFieldValueAsString('U_Street'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#City#',mRequestBO.GetFieldValueAsString('U_City'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#PostCode#',mRequestBO.GetFieldValueAsString('U_PostCode'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Email#',mRequestBO.GetFieldValueAsString('U_Email'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Phone#',mRequestBO.GetFieldValueAsString('U_Phone'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#CompanyName#',mRequestBO.GetFieldValueAsString('U_CompanyName'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#OrgIdentNumber#',mRequestBO.GetFieldValueAsString('U_OrgIdentNumber'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#StreetBuildingSite#',mRequestBO.GetFieldValueAsString('U_StreetBuildingSite'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#CityBuildingSite#',mRequestBO.GetFieldValueAsString('U_CityBuildingSite'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#PostCodeBuildingSite#',mRequestBO.GetFieldValueAsString('U_PostCodeBuildingSite'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Construction_Type#',mRequestBO.GetFieldValueAsString('U_Construction_Type'),[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_WindowProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#WindowProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#WindowProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_DoorProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#DoorProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#DoorProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_GarageDoorProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#GarageDoorProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#GarageDoorProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_ExternalShadingProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#ExternalShadingProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#ExternalShadingProducts#','Ne',[srAll]);
          if mRequestBO.GetFieldValueAsBoolean('U_OtherProducts') then
           mMailBody:=NxSearchReplace(mMailBody,'#OtherProducts#','Ano',[srAll])
           else mMailBody:=NxSearchReplace(mMailBody,'#OtherProducts#','Ne',[srAll]);
          case mRequestBO.GetFieldValueAsInteger('U_Referral') of
           0: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','',[srAll]);
           1: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Od někoho známého',[srAll]);
           2: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Ze sociálních sítí',[srAll]);
           3: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Z reklamy na internetu',[srAll]);
           4: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Z rádia',[srAll]);
           5: mMailBody:=NxSearchReplace(mMailBody,'#Referral#','Odjinud',[srAll]);
          end;
          mMailBody:=NxSearchReplace(mMailBody,'#Referral_Other#',mRequestBO.GetFieldValueAsString('U_Referral_Other'),[srAll]);
          mMailBody:=NxSearchReplace(mMailBody,'#Note#',mRequestBO.GetFieldValueAsString('X_Note'),[srAll]);
          if mNotFoundPost or mFoundPostNoDivisions then begin
             if mNotFoundPost then mReason:='PSČ nenalezeno '+mPostCode
              else mReason:='PSČ nalezeno bez středisek '+mPostCode;
           end;
          SendInternalMail(OS,mTargetMails,'','',mRequestBO.GetFieldValueAsString('Code')+' '+mSubject+' '+mreason,mMailBody,'','AAA1000000','V000000101','',mRequestBO.OID, mDir);
          if NxIsValidEMail(mRequestBO.GetFieldValueAsString('U_Email'),false) then begin
           if mNotFoundPost or mFoundPostNoDivisions then
             SendInternalMail(OS,mRequestBO.GetFieldValueAsString('U_Email'),'','',mRequestBO.GetFieldValueAsString('Code')+' '+mSubjectNeobsluh,mMailBodyNeobsluh,'','AAA1000000','V000000101','',mRequestBO.OID, '')
            else
             SendInternalMail(OS,mRequestBO.GetFieldValueAsString('U_Email'),'','',mRequestBO.GetFieldValueAsString('Code')+' '+mSubjectPrijato,mMailBodyPrijato,'','AAA1000000','V000000101','',mRequestBO.OID, '');
          end;
        // konec zasílání
        if mDivisionList.Count>0 then mRequestBO.SetFieldValueAsString('U_Divisions',mDivisionList.DelimitedText);
        mRequestBO.SetFieldValueAsBoolean('X_CopyFile',true);
        if mRequestBO.NeedSave then mRequestBO.save;
        mRequestBO.free;
      end;
    end;
  mLogs.Add(DateTimeToStr(Now)+'_____________________________');
  Success := True;
  LogInfoStr := mLogs.text;
  mLogs.Free;
  mRequestList.Free;
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
                           ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; aDocumentID, aDir:string);
Var
  mMailBO,mUserXLink:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
  mFileList:TStringList;
  i:integer;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1000000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsInteger('BodySavedAs',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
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
     if DirectoryExists(aDir) then begin
       mFileList:=TStringList.Create;
       NxGetFileList(aDir,mFileList,'*.*',false);
       if mFileList.count>0 then begin
        for i:=0 to mFileList.count-1 do begin
          if FileExists(aDir+mFileList.Strings[i]) then TNxEmailSent(mMailBO).AttachFile(adir+mFileList.Strings[i]);
        end;
       end;
     end;
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);
     end;
     mMailBO.Save;
     if not(NxIsEmptyOID(aDocumentID)) then begin
     mUserXLink := aOS.CreateObject(Class_UserXLink);
      try
        mUserXLink.New;
        mUserXLink.Prefill;
        mUserXLink.SetFieldValueAsString('SourceCLSID', Class_BO_Demands);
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

begin
end.