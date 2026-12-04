const
  cRowDescription = ['Position','Position2', 'Quantity', 'Unit', 'Skupina','RamSystem','Kridlo','barvacode','barvaname','Note'];
  cRowDescriptionjednotky = ['Position', 'Type', 'Description', 'Time'];
  cSeparator = ';';
  errStoreCardNotFound = 'Skladová karta s kodem %s nenalezena.';
  cRootPath01='\\dom.vpo.local\';
  cRootPath02='\\term00.vpo.local\';
{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseData(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescription) - 1 do begin
      mPos := AnsiPos(cSeparator, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;

function ParseDataJednotky(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescriptionjednotky) - 1 do begin
      mPos := AnsiPos(cSeparator, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescriptionjednotky[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;

function GetBusOrder_ID(AOS : TNxCustomObjectSpace; aCode : string) : String;
const
  cSQL = 'SELECT id FROM BusOrders WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function GetBusProject_ID(AOS : TNxCustomObjectSpace; aCode : string) : String;
const
  cSQL = 'SELECT id FROM BusProjects WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function scrGetDivision_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_Division FROM DefRollData WHERE %s like ''%s'' and Hidden=''N'' and clsid=''EYHRBJKRUG0OP1YIJR13SQIPNW''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrFirm_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE %s like ''%s'' and firm_id is null and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetBusOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrFirmCustom_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string;AFieldName2 : string; AValue2 : string;AFieldName3 : string; AValue3 : string) : string;
const
  cSQL = 'SELECT f.ID FROM Firms f left join addresses a on a.id=f.residenceaddress_id WHERE ((%s like ''%s'' and %s like ''%s'') and (%s like ''%s'')) and f.Hidden=''N'' and f.firm_id is null ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue, AFieldName2, AValue2, AFieldName3, AValue3]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function iiCompileDate(const AText : string) : TDate;
var
  mYear, mMonth, mDay, a : string;
begin
   if not(NxIsBlank(AText)) then begin
  a := AText;
  mYear := NxToken(a, '-');
  mMonth  := NxToken(a, '-');
  mDay  := a;
  a := Format('%s.%s.%s', [mDay, mMonth, mYear]);
  Result := StrToDate(a);
  end;
end;

function scrFirmOffice_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM FirmOffices WHERE %s like ''%s'' and SynchronizeAddress=''A''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function ElementExists(mHlavicka : TNxScriptingXMLWrapper; AName: string): Boolean;

begin
 NxScriptingLog.EnterSection('ElementExists',logInfo);
 NxScriptingLog.WriteEvent(logInfo,'poprve '+AName);
  try
    if not(mHlavicka.getElementAsString(AName)='') then Result:= True;
    NxScriptingLog.WriteEvent(logInfo,'podruhe '+AName);
  except
    NxScriptingLog.WriteEvent(logInfo,ExceptionMessage);
    Result:= False;
  end;
 NxScriptingLog.LeaveSection('ElementExists',logInfo);
end;


procedure SendMail(
  AFrom: string;
  ATo: string; ACC: string; ABCC: string;
  ASubject: string; ABody: string;
  AFiles: String;
  APriority: Integer = 1);

  function iSaveToTempFile(AText: string): string;
  var
    mStrings: TStrings;
  begin

  end;

  procedure iDeleteTempFile(AFilename: string);
  begin
    if (AFilename <> '') and FileExists(AFilename) then
      DeleteFile(AFilename);
  end;

var
  mRecipients: string;
  mAttachments: string;
  mBodyFilename: string;
  mSubjFilename: string;
  mCmd: string;
  i: Integer;
const
  cMailer = '%s\blat\blat.exe ';

begin
  // telo zpravy
  mBodyFilename := '';
  try
    // subject zpravy
    mSubjFilename := ''; //iSaveToTempFile(ASubject);
    try
      // adresati
      mRecipients := ' -to ' + ATo;
      if ACC <> '' then
        mRecipients := mRecipients + ' -cc ' + ACC;
      if ABCC <> '' then
        mRecipients := mRecipients + ' -bcc ' + ABCC;
      // attachmenty
      //mAttachments := ' -attach '+AFiles;

      // sestavime radku
      mCmd :=
        Format(cMailer, [NxDelPathDelimiter(ExtractFilePath(ParamStr(0)))]) +
        ' -server smtp.vpo.local -f isabra@vpo.cz -charset windows-1250 -mime'+
        NxIIfStr(mSubjFilename = '',
          Format(' -subject "%s"', [ASubject]),
          Format(' -subject @%s', [mSubjFilename])) +
        NxIIfStr(mBodyFilename = '', Format(' -body "%s"', [ABody]), '') +
        ' -from ' + AFrom +
        ' -replyto ' + AFrom +
        mRecipients +
        mAttachments +
        NxIIfStr(APriority <> 1, Format(' -priority %d', [NxIIfInt(APriority < 1, 0, 1)]), '');
      // zavolame blat
      NxExecFile(mCmd, True, True);
    finally
      iDeleteTempFile(mSubjFilename);
    end;
  finally
    iDeleteTempFile(mBodyFilename);
  end;
end;

function scrGetMOPR_rada(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_cesta FROM DefRollData WHERE %s=''%s'' and Hidden=''N'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetMOPR_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM DefRollData WHERE %s like ''%s'' and Hidden=''N'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetSortPosition(var AOS : TNxCustomObjectSpace;var  aBusOrder_ID, aPosition, aMOPRCode: string) : string;
const
  cSQL = 'SELECT id FROM ReceivedOrders2 A WHERE A.BusOrder_ID=''%s'' AND (exists (SELECT 1 FROM USERDATA WHERE FIELDCODE=2000003 AND CLSID=''05CPMINJW3DL342X01C0CX3FCC'' AND ID = A.ID AND (Upper(STRINGFIELDVALUE ) LIKE ''%s'' ESCAPE ''~''))) and A.X_Kod_MOPR=''%s'' ';
var
  mList : TStringList;
  mBO:TNxCustomBusinessObject;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aBusOrder_ID, aPosition, aMOPRCode]), mList);
    if mList.Count > 0 then begin
      mbo:=aos.CreateObject(Class_ReceivedOrderRow);
      mbo.load(mlist.strings[0],nil);
      Result := AnsiRightStr('000'+inttostr(mbo.GetFieldValueAsInteger('Posindex')),4);
      mbo.free;
    end;
  finally
    mList.Free;
  end;
end;

function scrGetStoreCardNewMOPR_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT x_sc_abra FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;
function scrGetStoreCardNewMOPRSuffix_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT x_string100 FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetStoreCardNewMOPRIndex_ID(AOS : TNxCustomObjectSpace; AValue : string) : integer;
const
  cSQL = 'SELECT x_capacity FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:=2;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := strtoint(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;
function scrGetStoreCardNewMOPRName_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT name FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;
function scrGetStoreCardNewMOPRCategory_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT X_storecardcategory_ID FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function CountMOPR(AOS : TNxCustomObjectSpace; AValue : string) : Integer;
const
  cSQL = 'SELECT ID FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mlist.Count;
  finally
    mList.Free;
  end;
end;

function scrGetActivity_ID(AOS : TNxCustomObjectSpace; ActivityArea_ID: string; ActivityType_ID : string; ActQueue_id :string;  BusOrder_ID : string) : string;
const
  cSQL = 'SELECT ID FROM CRMACTIVITIES WHERE ActivityArea_id=''%s'' and ActivityType_id=''%s'' and ActQueue_id=''%s'' and BusOrder_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ActivityType_ID, ActivityType_ID,ActQueue_id,BusOrder_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetReceivedOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM ReceivedOrders WHERE %s like ''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetNameMOPR(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT Name FROM Defrolldata WHERE %s like ''%s'' and Hidden=''N'' and clsid=''NJ3VL3WKZMZ4ZBSICKUZ22JQZW''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetStoreCard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetStore_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT x_store FROM Defrolldata WHERE %s like ''%s'' and Hidden=''N'' and clsid=''EYHRBJKRUG0OP1YIJR13SQIPNW''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='1000000101';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrEmailBusOrder(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000013 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
  mEmail: string;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      mEmail:= (mList.Strings[0]);
      if NxIsValidEMail(mEmail,true) then Result:=mEmail;

  finally
    mList.Free;
  end;
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1000000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;





     mMailBO.Save;
     mMailBO.free;

  end;
end;

Function GetValidPositions(var AOS :TNxCustomObjectSpace; var mXMLHead:TNxScriptingXMLWrapper): Boolean;
var
 i,j:integer;
 mBool:Boolean;
 mString:string;
begin
  mBool:=true;
   for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
    if mBool then begin
      mString:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number');
      mbool:=GetValueTrat(mString);
    end;
   end;
   for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
    if mBool then begin
      mString:=mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number');
      mbool:=GetValueTrat(mString);
    end;
   end;
   for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
    if mBool then begin
      mString:=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number');
      mbool:=GetValueTrat(mString);
    end;
   end;
  Result:=mBool;
end;

function GetValueTrat(var aValue: string): Boolean;
const
  CHARS = ['0'..'9', 'a'..'z', 'A'..'Z'];
var
  i: Integer;
begin
  Result := true;
  for i := 1 to Length(aValue) do
  begin
    if not (aValue[i] in CHARS) then Result:=false;

  end;
end;

function scrCheckControl(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_copyfile FROM DefRollData WHERE %s=''%s'' and Hidden=''N'' and clsid=''EYHRBJKRUG0OP1YIJR13SQIPNW''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

Procedure CreateDocument(var OS:TNxCustomObjectSpace;var aBusOrderBO:TNxCustomBusinessObject; var AFileName, aDescription:string);
var
 mDocBO, mRelBO, mDocContent:TNxCustomBusinessObject;
 mDocContents:TNxCustomBusinessMonikerCollection;
 mList:TStringList;
 i:integer;
begin
   try
     NxScriptingLog.WriteEvent(logInfo,'začátek dokladu');
       mList:=TStringList.create;
       OS.SQLSelect(format('select parent_id from documentcontents where pathandfilename=''%s'' ',[AFileName]),mList);
       NxScriptingLog.WriteEvent(logInfo,'začátek dokladu');
       if mList.Count>0 then begin
         for i:=0 to mlist.count-1 do begin
           try
            mDocBO:=OS.CreateObject(Class_Document);
            mDocBo.Load(mlist.strings[i],nil);
            mDocBo.Delete;
           except

           end;
         end;
         mlist.Clear;
       end;
       if mList.count=0 then begin
          mDocBO:=OS.CreateObject(Class_Document);
          mDocBO.new;
          mDocBO.Prefill;
          mDocBO.SetFieldValueAsString('DocQueue_ID','E200000101');
          mDocBo.SetFieldValueAsString('Category_ID','5000000000');
          //mDocBO.SetFieldValueAsString('Description',aDescription+' '+aBusOrderBO.DisplayName);
          mdocBo.SetFieldValueAsString('Firm_ID', aBusOrderBO.GetFieldValueAsString('Firm_ID'));
          if NxIsEmptyOID(aBusOrderBO.GetFieldValueAsString('Parent_ID')) then mDocBO.SetFieldValueAsString('BusOrder_ID',aBusOrderBO.OID) else mDocBO.SetFieldValueAsString('BusOrder_ID',aBusOrderBO.GetFieldValueAsString('Parent_ID'));
          mDocBO.SetFieldValueAsString('Division_ID',aBusOrderBO.GetFieldValueAsString('Division_ID'));
          mDocBO.SetFieldValueAsString('FirmOffice_ID',aBusOrderBO.GetFieldValueAsString('X_FirmOffice_ID'));
          mDocContents:= mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('Contents'));
          mDocContent:= mDocContents.AddNewObject;
          mDocContent.SetFieldValueAsString('FileName',AFileName);
          mDocContent.SetFieldValueAsString('PathAndFileName',AFileName);
          mDocContent.SetFieldValueAsBoolean('ExternalFile',true);
          mDocBO.SetFieldValueAsString('Description',AnsiLeftStr(mDocContent.GetFieldValueAsString('FileName'),40));
          mDocBO.save;
              mRelBO:=OS.CreateObject(Class_Relation);
              mRelBO.New;
              mrelbo.Prefill;
              if NxIsEmptyOID(aBusOrderBO.GetFieldValueAsString('Parent_ID')) then
              mRelBO.SetFieldValueAsString('LeftSide_ID',aBusOrderBO.OID) else mRelBO.SetFieldValueAsString('LeftSide_ID',aBusOrderBO.GetFieldValueAsString('Parent_ID'));
              mrelbo.SetFieldValueAsString('RightSide_ID',mDocBO.OID);
              mrelbo.SetFieldValueAsInteger('Rel_Def',679);
              mrelbo.save;
              mrelbo.free;
          mDocBO.free;
        end;
      mlist.free;
   except
    NxScriptingLog.WriteEvent(logInfo,ExceptionMessage);
   end;
end;


function scrEmailMOPR(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000015 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
  mEmail: string;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      mEmail:= (mList.Strings[0]);
      if NxIsValidEMail(mEmail,true) then Result:=mEmail;

  finally
    mList.Free;
  end;
end;

function scrEmailTech(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000016 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
  mEmail: string;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      mEmail:= (mList.Strings[0]);
      if NxIsValidEMail(mEmail,true) then Result:=mEmail;

  finally
    mList.Free;
  end;
end;

Function MoveFiles(var aDirectory,aCode:string;):boolean;


begin
   if FileExists(aDirectory+'\'+aCode+'-OBJSKLO.G08_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-OBJSKLO.G08_U',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-OBJSKLO.G08_U');
     DeleteFile(aDirectory+'\'+aCode+'-OBJSKLO.G08_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'-OBJSKLO.RTF') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-OBJSKLO.RTF',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-OBJSKLO.RTF');
     DeleteFile(aDirectory+'\'+aCode+'-OBJSKLO.RTF');
  end;
  if FileExists(aDirectory+'\'+aCode+'-SMLOUVA-KLAES.pdf') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-SMLOUVA-KLAES.pdf',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-SMLOUVA-KLAES.pdf');
     DeleteFile(aDirectory+'\'+aCode+'-SMLOUVA-KLAES.pdf');
  end;
  if FileExists(aDirectory+'\'+aCode+'-VYRLIST.RTF') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-VYRLIST.RTF',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-VYRLIST.RTF');
     DeleteFile(aDirectory+'\'+aCode+'-VYRLIST.RTF');
  end;
  if FileExists(aDirectory+'\'+aCode+'-VYZTUHY.TXT') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-VYZTUHY.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-VYZTUHY.TXT');
     DeleteFile(aDirectory+'\'+aCode+'-VYZTUHY.TXT');
  end;
  if FileExists(aDirectory+'\'+aCode+'-ZASKLISTY.TXT') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-ZASKLISTY.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-ZASKLISTY.TXT');
     DeleteFile(aDirectory+'\'+aCode+'-ZASKLISTY.TXT');
  end;
  if FileExists(aDirectory+'\'+aCode+'.000_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.000_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.000_U');
     DeleteFile(aDirectory+'\'+aCode+'.000_U');
  end;
   if FileExists(aDirectory+'\'+aCode+'.A60_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.A60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.A60_U');
     DeleteFile(aDirectory+'\'+aCode+'.A60_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'.B60_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.B60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.B60_U');
     DeleteFile(aDirectory+'\'+aCode+'.B60_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'.G60_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.G60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.G60_U');
     DeleteFile(aDirectory+'\'+aCode+'.G60_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'.K60_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.K60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.K60_U');
     DeleteFile(aDirectory+'\'+aCode+'.K60_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'.KAP_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.KAP_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.KAP_U');
     DeleteFile(aDirectory+'\'+aCode+'.KAP_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'.Z60_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.Z60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.Z60_U');
     DeleteFile(aDirectory+'\'+aCode+'.Z60_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'-OBJSPH.TXT') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-OBJSPH.TXT',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-OBJSPH.TXT');
     DeleteFile(aDirectory+'\'+aCode+'-OBJSPH.TXT');
  end;
  if FileExists(aDirectory+'\'+aCode+'-OBJVYPLN.RTF') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-OBJVYPLN.RTF',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-OBJVYPLN.RTF');
     DeleteFile(aDirectory+'\'+aCode+'-OBJVYPLN.RTF');
  end;
  if FileExists(aDirectory+'\'+aCode+'-OBJZALUZIE.TXT') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-OBJZALUZIE.TXT',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-OBJZALUZIE.TXT');
     DeleteFile(aDirectory+'\'+aCode+'-OBJZALUZIE.TXT');
  end;
  if FileExists(aDirectory+'\'+aCode+'-OBJPARAPETYPRM.CSV') then begin
     NxCopyFile(aDirectory+'\'+aCode+'-OBJPARAPETYPRM.CSV',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-OBJPARAPETYPRM.CSV');
     DeleteFile(aDirectory+'\'+aCode+'-OBJPARAPETYPRM.CSV');
  end;
  if FileExists(aDirectory+'\'+aCode+'.G61_U') then begin
     NxCopyFile(aDirectory+'\'+aCode+'.G61_U',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'.G61_U');
     DeleteFile(aDirectory+'\'+aCode+'.G61_U');
  end;
  if FileExists(aDirectory+'\'+aCode+'-fakturace.xml') then begin
     NxCopyFile((aDirectory+'\'+aCode+'-fakturace.xml'),
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+aCode+'-fakturace.xml');
     DeleteFile(aDirectory+'\'+aCode+'-fakturace.xml');
  end;
  Result:=True;

end;

begin
end.