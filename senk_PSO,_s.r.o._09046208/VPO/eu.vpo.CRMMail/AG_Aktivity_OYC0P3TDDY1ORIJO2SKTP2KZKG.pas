uses 'eu.vpo.crmmail.fce', 'eu.vpo.constants.const';


procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '+ Odeslat podklady MS';
  mAction.Hint := 'Vygeneruje email pro odeslání podkladů montážní skupině';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @CRMMail;

end;

procedure CRMMail(sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mSubject, mBody, mTo, mCCto, mInternalBody:string;
 mMailText, mUserBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mIDList:TStringList;
 fName2,fName, mZamereniFile, mAdresar, mMontazniListFile, mPredavaciProtokolFile, mPrehledPrvkuFile, mPrehledPrvkuFilePVC, mPrehledPrvkuFileAL, mPrehledPrvkuFileEURO:string;
 mMontazniList, mPredavaciProtokol,mZamereni,mPrehledPrvku:boolean;
begin
 mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   mOS:=mBO.ObjectSpace;
   if NxMessageBox('Dotaz','Přejete odeslat podklady montážní skupině z aktivity '+mbo.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
     mMontazniList:=True;
     mPredavaciProtokol:=True;
     mZamereni:=True;
     mPrehledPrvku:=True;
     mMailText:=mos.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
     mMailText.load('82M3700101',nil);
     mUserBO:=mOs.CreateObject(Class_SecurityUser);
     mUserBO.Load(NxGetActualUserID_1(mBO),nil);
     //mSubject:=NxSearchReplace(mMailText.GetFieldValueAsString('X_Mail_Subject'),'#BusOrderCode#',mbo.GetFieldValueAsString('BusOrder_ID.Code'),[srall]);
     mBody:=mMailText.GetFieldValueAsString('X_Note');
     mSubject:=mMailText.GetFieldValueAsString('X_Mail_Subject');
     mTO:=mbo.GetFieldValueAsString('SolverRole_ID.X_Mail_Mont_Skupiny');
     mCCto:=mUserBO.GetFieldValueAsString('Address_ID.Email');
     mBody:=NxSearchReplace(mBody,'#BusOrderCode#',mbo.GetFieldValueAsString('BusOrder_ID.Code'),[srall]);
     mSubject:=NxSearchReplace(mSubject,'#BusOrderCode#',mbo.GetFieldValueAsString('BusOrder_ID.Code'),[srall]);
     mBody:=NxSearchReplace(mBody, '#email#',mUserBO.GetFieldValueAsString('Address_ID.Email'),[srAll]);

     mBody:=NxSearchReplace(mBody, '#Telefon2#',mUserBO.GetFieldValueAsString('Address_ID.PhoneNumber2'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Telefon1#',mUserBO.GetFieldValueAsString('Address_ID.PhoneNumber1'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Ulice#',mUserBO.GetFieldValueAsString('Address_ID.Street'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#PSC#',mUserBO.GetFieldValueAsString('Address_ID.PostCode'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Mesto#',mUserBO.GetFieldValueAsString('Address_ID.City'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#UserName#',mUserBO.GetFieldValueAsString('Name'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Location#',mUserBO.GetFieldValueAsString('Address_ID.Location'),[srAll]);
     if GetDataForMail(mSite,mSubject,mTO, mCCto, mInternalBody, mMontazniList, mPredavaciProtokol,mZamereni,mPrehledPrvku) then begin
          mBody:=NxSearchReplace(mBody, '#text#', mInternalBody,[srAll]);
          mIDList:=TStringList.create;
          mIDList.Add(mBO.OID);
          fname:=NxSearchReplace(mBO.DisplayName,'/','-',[srall])+'.pdf';
          fName2:=NxSearchReplace('PPM_'+mBO.DisplayName,'/','-',[srall])+'.pdf';
          mZamereniFile:='';
          mPrehledPrvkuFile:='';
          mMontazniListFile:='';
          mPredavaciProtokolFile:='';
          mAdresar:=Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky', NxLeft(mbo.GetFieldValueAsString('BusOrder_ID.Code'),2),'20'+NxRight(NxLeft(mbo.GetFieldValueAsString('BusOrder_ID.Code'),4),2),NxLeft(mbo.GetFieldValueAsString('BusOrder_ID.Code'),7)]);
          if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED.pdf') then mPrehledPrvkuFile:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED.pdf');
          if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-PVC.pdf') then mPrehledPrvkuFilePVC:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-PVC.pdf');
          if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-AL.pdf') then mPrehledPrvkuFileAL:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-AL.pdf');
          if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-EURO.pdf') then mPrehledPrvkuFileEURO:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-EURO.pdf');
          if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-ZAMERENI.pdf') then mZamereniFile:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-ZAMERENI.pdf');
          if mMontazniList then begin
            CFxReportManager.PrintByIDs(NxCreateContext_1(mBO),mIDList,GetdynSource(mbo.objectspace,'1PJ0000101'),'1PJ0000101',rtoFile,pekPDF,NxGetTempDir,fName);
            mMontazniListFile:=NxGetTempDir+'\'+fName;
          end;
          if mPredavaciProtokol then begin
            CFxReportManager.PrintByIDs(NxCreateContext_1(mBO),mIDList,GetdynSource(mbo.objectspace,'1P42000101'),'1P42000101',rtoFile,pekPDF,NxGetTempDir,fName2);
            mPredavaciProtokolFile:=NxGetTempDir+'\'+fName2;
          end;
          if not(mZamereni) then mZamereniFile:='';
          if not(mPrehledPrvku) then mPrehledPrvkuFile:='';
          SendInternalMail(mOS, mTO,'',mCCto,
                         mSubject,mBody,
                         '',mBO.GetFieldValueAsString('Firm_ID'),mbo.GetFieldValueAsString('Division_ID'),mbo.getfieldvalueasstring('BusOrder_id'),mZamereniFile, mPredavaciProtokolFile, mPrehledPrvkuFile, mMontazniListFile, mPrehledPrvkuFilePVC, mPrehledPrvkuFileAL, mPrehledPrvkuFileEURO,'');
          midlist.Free;
     end;
     mBO.SetFieldValueAsDateTime('X_DateSend',Now);
     mBO.SetFieldValueAsString('X_SentTo',mTo);
     mbo.save;
     TDynSiteForm(mSite).RefreshData;
     TDynSiteForm(msite).ActiveDataSet.SeekID(mBO.OID);
     mMailText.Free;
   end;
 end;
end;


begin
end.