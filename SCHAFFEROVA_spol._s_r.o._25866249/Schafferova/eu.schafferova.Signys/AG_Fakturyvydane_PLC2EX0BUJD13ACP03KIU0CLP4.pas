uses 'eu.schafferova.signys.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut: TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := 'FV na FTP';
  mBut.Category := 'tabList';
  mBut.OnExecute := @SendOnFTP;
end;

Procedure SendOnFTP(sender:TComponent);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mFileName, mDir, mFileNamePDF:string;
 mFTP:TFTP;
 mIDsList:TStringList;
begin
 mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
     if not(mBO.GetFieldValueAsString('Firm_ID.OrgIdentNumber')='27111792') then begin
      NxShowSimpleMessage('Faktura '+mbo.DisplayName+' není pro firmu Interdent.',mSite);
      exit;
     end;
     if NxMessageBox('Dotaz', 'Přejete odeslat fakturu '+mBO.DisplayName+' na ftp a pdf na email?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       mDir:='C:\abra_export\';
       if not(DirectoryExists(mDir)) then CreateDir(mDir);
       mIDsList:=TStringList.create;
       mIDsList.Add(mBO.OID);
       mFileName:='faktura_sch.xml';
       mFileNamePDF:=NxSearchReplace(mbo.DisplayName,'/','-',[srAll])+'.pdf';
       CFxReportManager.ExportByIDs(NxCreateContext_1(mBO),mIDsList,getDynsourceE(mbo.objectspace,'8770000101'),'8770000101',0,'',mDir+mFileName);
       CFxReportManager.PrintByIDs(NxCreateContext_1(mBO),mIDsList,getDynsource(mbo.objectspace,mbo.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID')),mbo.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID'),rtoFile,pekPDF,NxGetTempDir,mFileNamePDF);
       SendInterlMail(mbo.ObjectSpace, 'interdent@interdent.cz','',
                         'Schafferova s.r.o nová faktura '+mbo.displayname,'v příloze je faktura',NxGetTempDir+'\'+mFileNamePDF,'','1000000102','');
     //NxCopyFile(NxGetTempDir+mFileName1,'c:\abra_export\karty_mnozstvi.xml');
       mIDsList.Clear;
       //NxShowSimpleMessage(mDir+mFileName,mSite);
     if FileExists(mDir+mFileName) then begin
        //NxShowSimpleMessage('Jdeme na ftp',mSite);
        mFTP:= TFTP.Create;
        mFTP.Host:='mail.interdent.cz';
        mFTP.Port:=21;
        mftp.UserName:='abra';
        mFTP.Password:='Abra2022Data';
        mftp.Connect;
        mFTP.Passive:=true;
        mftp.Put(mDir+mFileName, mFileName);
        mFTP.Disconnect;
        NxShowSimpleMessage('Faktura '+mBO.DisplayName+' byla nahrána na FTP a email vygenerován.',mSite);
      end;
   end;
 end;
end;

begin
end.