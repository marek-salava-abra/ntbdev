procedure ExportData (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cSQL = 'SELECT A.ID FROM StoreCards A WHERE hidden=''N'' and (A.Producer_ID IN (SELECT ID FROM Firms WHERE (ID IN (''6AD1000101'',''10B1000101'',''740D000101'',''1HA1000101'',''80E1000101'',''1LA1000101'')) '+
         ' or (Firm_ID IN (''1LA1000101'',''80E1000101'',''6AD1000101'',''1HA1000101'',''740D000101'',''10B1000101'')))) ';
var
  mList, mList2 : TStringList;
  mFileName:String;
  mFTP:TFTP;
begin
  mList := TStringList.create;
  mList2 :=TStringList.create;
  mFileName:=NxGetTempDir+'bison.csv';
  try
    OS.SQLSelect(cSQL, mList);
    if mList.Count > 0 then begin
      CfxReportManager.ExportByIDs(NxCreateContext(OS),mList,'OGQQA2C25JDL342N01C0CX3FCC','4500000101',0,'',mFileName);
    end;
  finally
    mList.Free;
  end;
         mFTP:= TFTP.Create;
         mFTP.Host:='ftp.bison-bial.pl';
         mFTP.Port:=21;
         mftp.UserName:='bison009';
         mFTP.Password:='p77jftK*';
         mftp.Connect;
         mFTP.Passive:=true;
         mftp.Put(mFileName, 'bison.csv');
         mFTP.Free;

  Success := True;
  //LogInfoStr := '';
end;

begin
end.

