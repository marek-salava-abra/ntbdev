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
  mForm_ID:='~000000101';
  if (self.GetFieldValueAsString('Currency_ID.code')='EUR')
     and (self.GetFieldValueAsInteger('TradeType')=2)
     and not(self.GetFieldValueAsString('Country_ID.Code')='DE') then mForm_ID:='2E60000101';
  if (self.GetFieldValueAsInteger('TradeType')=2)
     and (self.GetFieldValueAsString('Country_ID.Code')='PL') then mForm_ID:='2E60000101';
  if (self.GetFieldValueAsInteger('TradeType')=2)
     and (self.GetFieldValueAsString('Country_ID.Code')='HU') then mForm_ID:='1I22000101';
  if (self.GetFieldValueAsInteger('TradeType')=2)
     and (self.GetFieldValueAsString('Country_ID.Code')='DE') then mForm_ID:='1I42000101';
  if (self.GetFieldValueAsInteger('TradeType')>2) then mForm_ID:='1I42000101';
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