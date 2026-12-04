const
  cFTPlogin='sftp://abra_717370:zuFxer-dasmyf-fosfo3@ftp.myshoptet.com/ -hostkey="ssh-ed25519 255 lND0OSK3j1sqlpCfX4eM7v+eFUjiFyoMKOYtrTVmzNc" -rawsettings FSProtocol=2';
  cFTPexec='C:\Program Files (x86)\WinSCP\WinSCP.exe /console /script="%s" ';


function FTPUpload(AOS: TNxCustomobjectSpace; AFileName: String; AHide: Boolean = true): Boolean;
var
  mExportBatch: TStringList;
  mFileBatch: String;
  mCanDeleteFile: Boolean;
begin
  Result := False;
  mCanDeleteFile := False;
  mExportBatch := TStringList.Create;
  try
    mExportBatch.Add(Format('open %s', [cFTPlogin]));
    mExportBatch.Add(Format('mput  "%s"', [AFileName]));
    if AHide then
      mExportBatch.Add('bye');
    if NxCreateTempFile(mFileBatch) then begin
      mExportBatch.SaveToFile(mFileBatch);
      if NxExecFile(Format(cFTPexec, [mFileBatch]), AHide, True) then
        Result:= True;
    end;
  finally
    mExportBatch.Free;
  end;
end;



procedure ExportShopsys(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cSQL = 'SELECT A.ID FROM StoreCards A WHERE A.hidden=''N'' and A.X_DekorTextil=''A'' ';
var
  mList, mList2 : TStringList;
  mFileName:String;
  mFTP:TFTP;
begin
  mList := TStringList.create;
  mList2 :=TStringList.create;
  mFileName:=NxGetTempDir+'StoreCards.xml';
  try
    OS.SQLSelect(cSQL, mList);
    if mList.Count > 0 then begin
      CfxReportManager.ExportByIDs(NxCreateContext(OS),mList,GetDynSourceE(OS,'1K80000101'),'1K80000101',0,'',mFileName);
    end;
  finally
    mList.Free;
  end;

        FTPUpload(OS, mFileName);
  Success := True;
  LogInfoStr := ''+NxGetTempDir;
end;

procedure ExportShopsysShort(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cSQL = 'SELECT A.ID FROM StoreCards A WHERE A.hidden=''N'' and A.X_DekorTextil=''A'' ';
var
  mList, mList2 : TStringList;
  mFileName:String;
  mFTP:TFTP;
begin
  mList := TStringList.create;
  mList2 :=TStringList.create;
  mFileName:=NxGetTempDir+'StoreCardsShort.xml';
  try
    OS.SQLSelect(cSQL, mList);
    if mList.Count > 0 then begin
      CfxReportManager.ExportByIDs(NxCreateContext(OS),mList,GetDynSourceE(OS,'3K80000101'),'3K80000101',0,'',mFileName);
    end;
  finally
    mList.Free;
  end;

        FTPUpload(OS, mFileName);
  Success := True;
  LogInfoStr := ''+NxGetTempDir;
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