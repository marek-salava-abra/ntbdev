procedure ExportCicero (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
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
   OS.SQLSelect('Select ID from storecards where X_Cicero=''A'' and hidden=''N'' ', mIDsList);
   mFileName4:='C:\abra_export\cicero.xml';
   CFxReportManager.ExportByIDs(NxCreateContext(OS),mIDsList,GetDynSourceE(OS,'67E0000101'),'67E0000101',0,'',mFileName4);
   //NxCopyFile(NxGetTempDir+mFileName1,'c:\abra_export\karty_mnozstvi.xml');
   mIDsList.Clear;
   if FileExists('c:\abra_export\cicero.xml') then begin
      mInfo:='soubor se povedlo  vytvořit.';
      mFTP:= TFTP.Create;
      mFTP.Host:='ftp.trilogic.cz';
      mFTP.Port:=21;
      mftp.UserName:='ftpuser@schafferova.eu';
      mFTP.Password:='FTsch2244';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Put('c:\abra_export\cicero.xml', 'cicero.xml');
      mInfo:=mInfo+#13#10+'soubor se povedlo  odeslat na ftp.';
      //DeleteFile(mFileName4);
    end;
  Success := True;
  LogInfoStr := NxGetTempDir;
end;

function GetDynSourceE (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Exports WHERE ID=''%s'' ';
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