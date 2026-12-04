{GetFilePath}

function GetFolderPath(AReportHelper:TNxQRScriptHelper;AFolder:String):String;
var
  mSourceDir, mUserSourceDir, mUserSourceDir2: string;
begin
  mSourceDir:= '\\ts2\datastor\';
  mUserSourceDir:= 'E:\dokumenty\';
  mUserSourceDir2:= 'E:\SCHAFFEROVA\DOKUMENTY\';
  if AFolder = 'mont_listy' then begin
    if DirectoryExists(mSourceDir+AFolder) then Result:= mSourceDir+AFolder;
    if DirectoryExists(mUserSourceDir+AFolder) then Result:= mUserSourceDir+AFolder;
    if DirectoryExists(mUserSourceDir2+AFolder) then Result:= mUserSourceDir2+AFolder;
  end;
end;


begin
end.