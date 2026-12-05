const
 cMainDir = '\\SERVERDB.ambg.local\ABRA-DOKUMENTY\AMBG';


procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mName, fName, mForm_ID:string;
 mPCode,mDQCode, mDir:string;
 mPrintList:TStringList;
begin
  mPCode:=self.GetFieldValueAsString('Period_ID.Code');
  mName:=NxSearchReplace(self.DisplayName,'/','-',[srAll]);
  mDQCode:=self.GetFieldValueAsString('DocQueue_ID.Code');
  if not(DirectoryExists(cMainDir+'\'+mPCode)) then CreateDir(cMainDir+'\'+mPCode);
  if not(DirectoryExists(cMainDir+'\'+mPCode+'\'+mDQCode)) then CreateDir(cMainDir+'\'+mPCode+'\'+mDQCode);
  mDir:= cMainDir+'\'+mPCode+'\'+mDQCode;
  fname:=mName+'.pdf';
  mPrintList:=TStringList.Create;
  mPrintList.Add(self.OID);
  mForm_ID:='1D40000101';
  if not(self.GetFieldValueAsString('Country_ID.Code')='SK') and (self.GetFieldValueAsInteger('TradeType')>1) then mForm_ID:='4J00000001';
   CFxReportManager.PrintByIDs(NxCreateContext_1(self),mPrintList,GetDynSource(self.ObjectSpace,mForm_ID),mForm_ID,rtoFile,pekPDF,mDir,fName);
  mPrintList.free;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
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