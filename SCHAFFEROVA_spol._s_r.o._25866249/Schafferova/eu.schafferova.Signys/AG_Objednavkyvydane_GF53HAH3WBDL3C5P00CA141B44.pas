procedure InitSite_Hook(Self: TSiteForm);
var
  mBut: TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := 'OV na FTP';
  mBut.Category := 'tabList';
  mBut.OnExecute := @SendOnFTP;
end;

Procedure SendOnFTP(sender:TComponent);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mFileName, mDir:string;
 mFTP:TFTP;
 mIDsList:TStringList;
begin
 mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
     if not(mBO.GetFieldValueAsString('Firm_ID.OrgIdentNumber')='27111792') then begin
      NxShowSimpleMessage('Objednávka '+mbo.DisplayName+' není pro firmu Interdent.',mSite);
      exit;
     end;
     if NxMessageBox('Dotaz', 'Přejete odeslat objednávku '+mBO.DisplayName+' na ftp?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       mDir:='C:\abra_export\';
       if not(DirectoryExists(mDir)) then CreateDir(mDir);
       mIDsList:=TStringList.create;
       mIDsList.Add(mBO.OID);
       mFileName:='objednavka_sch.xml';
       CFxReportManager.ExportByIDs(NxCreateContext_1(mBO),mIDsList,'W0NZQGROZZDL342X01C0CX3FCC','7770000101',0,'',mDir+mFileName);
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
        NxShowSimpleMessage('Objednávka '+mBO.DisplayName+' byla nahrána na FTP.',mSite);
      end;
   end;
 end;
end;

begin
end.