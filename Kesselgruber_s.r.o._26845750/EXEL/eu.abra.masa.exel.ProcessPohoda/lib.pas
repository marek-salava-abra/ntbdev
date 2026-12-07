procedure DownloadFilefromSFTP(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mMessage:String;
begin
  ShellAPI.execute('open','download.cmd','','d:\AbraGen\sftp\');
  Success := True;
  LogInfoStr := ''
end;

begin
end.