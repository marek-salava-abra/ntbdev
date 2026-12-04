uses 'eu.femont.MailVP.progress', 'eu.femont.MailVP.mail';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mUser:TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Výplatní pásky emailem';
mBut.Category := 'tabList';
mBut.OnExecute := @SendEmailVL;

end;

Procedure SendEmailVL(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mVLList, mPrintList:TStringList;
 i:integer;
 mPDFFileName, mZipFileName: string;
 mZIP: TZipFile;
 mTempDir:String;
 mFileName:String;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mVLList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mVLList);

 if mVLList.count>0 then begin
 if NxMessageBox('Dotaz','Přejete si odeslat '+IntToStr(mVLList.count)+' výplatních pásek?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin

   ProgressInit(mSite, 'Tisk do PDF a odesílání...', mVLList.Count);
           for i := 0 to mVLList.Count- 1 do begin
            mBO:=mOS.CreateObject(Class_WageListPartial);
            mBO.load(mVLList.Strings[i],nil);
            if mbo.GetFieldValueAsBoolean('Employee_ID.U_paska_emailem') then begin
              if NxIsValidEMail(mbo.GetFieldValueAsString('Employee_ID.U_email'),False) then begin
               if not(NxIsBlank(mbo.GetFieldValueAsString('Employee_ID.U_heslo'))) then begin
                mPrintList:=TStringList.create;
                mPrintList.Add(mbo.OID);
                mTempDir:=NxGetTempDir;
                mFileName:=NxSearchReplace(mbo.GetFieldValueAsString('WagePeriod_ID.Code'),'/','-',[srAll])+'-'+mbo.GetFieldValueAsString('WorkingRelation_ID.PatternCode');
                CFxReportManager.PrintByIDs(NxCreateContext(mOS), mPrintList, 'S1S3INSZCZF13JXS00KEZYD5AW', '~000000004', rtoFile, pekPDF, mTempDir, mFileName + '.pdf');
                mPDFFileName:=mTempDir+'\'+mFileName+'.pdf';
                mzipFileName:=mTempDir+'\'+mFileName+'.zip';
                mZIP := TZipFile.Create;
                try
                mZIP.Open(mZipFileName, zfomWrite);
                  if (mbo.GetFieldValueAsString('Employee_ID.U_heslo') <> '') then mZIP.Password := mbo.GetFieldValueAsString('Employee_ID.U_heslo');
                  mZIP.AddFile(mPDFFileName);
                  mZIP.Close;
               finally
                 //mZIP.Free;
               end;
                SendInternalMail(mOS,mbo.GetFieldValueAsString('Employee_ID.U_email'),
                           '','',
                           'Výplatní páska za '+mFileName,'Dobrý den, v příloze zasíláme výplatní pásku za období '+mFileName+'.'+CHR(10)+CHR(13)+CHR(10)+CHR(13)+
                           'VPO Protivanov, a.s.'+CHR(10)+'Boskovická 250, 798 48 Protivanov.',
                           mZipFileName, '','1000000101','');
                mPrintList.free;
                DeleteFile(mPDFFileName);
                DeleteFile(mZipFileName);
               end;
               if (NxIsBlank(mbo.GetFieldValueAsString('Employee_ID.U_heslo'))) then begin
                mPrintList:=TStringList.create;
                mPrintList.Add(mbo.OID);
                mTempDir:=NxGetTempDir;
                mFileName:=NxSearchReplace(mbo.GetFieldValueAsString('WagePeriod_ID.Code'),'/','-',[srAll])+'-'+mbo.GetFieldValueAsString('WorkingRelation_ID.PatternCode');
                CFxReportManager.PrintByIDs(NxCreateContext(mOS), mPrintList, 'S1S3INSZCZF13JXS00KEZYD5AW', '~000000004', rtoFile, pekPDF, mTempDir, mFileName + '.pdf');
                mPDFFileName:=mTempDir+'\'+mFileName+'.pdf';

                SendInternalMail(mOS,mbo.GetFieldValueAsString('Employee_ID.U_email'),
                           '','',
                           'Výplatní páska za '+mFileName,'Dobrý den, v příloze zasíláme výplatní pásku za období '+mFileName+'.'+CHR(10)+CHR(13)+CHR(10)+CHR(13)+
                           'VPO Protivanov, a.s.'+CHR(10)+'Boskovická 250, 798 48 Protivanov.',
                           mPDFFileName, '','1000000101','');
                mPrintList.free;
                DeleteFile(mPDFFileName);
               end;
              end;
            end;
            mbo.Free;
          ProgressSetPos(i+1);
          end;
   ProgressDispose();
 end;
 NxShowSimpleMessage('Hotovo',mSite);
 end;
end;


begin
end.