const
  mDirectory = '\\ts2\datastor\mont_listy\';
  mUserDir = 'E:\dokumenty\mont_listy\';
  mUserDir2 = 'E:\SCHAFFEROVA\DOKUMENTY\Mont_listy\';

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mDirName, mDirPath:string;
begin
  if DirectoryExists(mDirectory) then mDirPath:= mDirectory;
  if DirectoryExists(mUserDir) then mDirPath:= mUserDir;
  if DirectoryExists(mUserDir2) then mDirPath:= mUserDir2;

  mDirName:=NxSearchReplace(self.GetFieldValueAsString('DisplayName'),'/','-',[srall]);
  if not(DirectoryExists(mDirPath+self.GetFieldValueAsString('Period_ID.Code'))) then
   CreateDir(mDirPath+self.GetFieldValueAsString('Period_ID.Code'));
  if not(DirectoryExists(mDirPath+self.GetFieldValueAsString('Period_ID.Code')+'\'+mDirName)) then
   CreateDir(mDirPath+self.GetFieldValueAsString('Period_ID.Code')+'\'+mDirName);
end;


begin
end.