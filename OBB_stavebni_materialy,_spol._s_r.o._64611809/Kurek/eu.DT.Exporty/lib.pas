procedure ExportDeus (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
 mFileName1, mFileName4, mInfo:string;
 mFTP:TFTP;
begin
   mInfo:='';
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
   if FileExists('c:\abra_export\karty_mnozstvi.csv') then DeleteFile('c:\abra_export\karty_mnozstvi.csv');
   OS.SQLSelect('Select id from StoreSubCards', mIDsList);
   mFileName1:=NxGetTempDir+'karty_mnozstvi.csv';
   CFxReportManager.ExportByIDs(mContext,mIDsList,'G0XYJHQFQVDL342W01C0CX3FCC','#000000001',0,'',mfileName1);
   NxCopyFile(mFileName1,'c:\abra_export\karty_mnozstvi.csv');
   mIDsList.Clear;
   if FileExists('c:\abra_export\karty_mnozstvi.csv') then begin
      mInfo:='soubor se povedlo  vytvořit.';
      mFTP:= TFTP.Create;
      mFTP.Host:='primadum.prod.oxyshop.cz';
      mFTP.Port:=21;
      mftp.UserName:='primadum_connector_products';
      mFTP.Password:='5D58r..dLido!-lKll';
      mftp.Connect;
      mFTP.Passive:=true;
    {   mftp.ChangeDir('strechyplneodmen.cz'); }
      mftp.Put('c:\abra_export\karty_mnozstvi.csv', 'karty_mnozstvi.csv');
      mInfo:=mInfo+#13#10+'soubor se povedlo  odeslat na ftp.';
  {  DeleteFile(mFileName);}
  end;
  Success := True;
  LogInfoStr := ''+mInfo;
end;

begin
end.