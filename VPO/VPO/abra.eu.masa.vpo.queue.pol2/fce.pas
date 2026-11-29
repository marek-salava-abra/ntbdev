function fce(AHodnoty : TStrings; ANazev : string) : string;
Var
  i : integer;
begin
  for i := 0 to AHodnoty.Count -1 do begin
    if copy(AHodnoty.Strings[i], Pos('|', AHodnoty.Strings[i]) +1, Length(AHodnoty.Strings[i])) = ANazev then begin
      Result := Trim(copy(AHodnoty.Strings[i], 1, Pos('|', AHodnoty.Strings[i])- 1 ));
      exit;
    end;
  end;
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

{
  Funkce pro dohledání skladové karty
}
function scrGetBusOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE %s like ''%s'' and Hidden=''N''';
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

function scrGetIsssuedOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT max(io.id) FROM issuedorders io left join issuedorders2 io2 on io.id=io2.parent_id WHERE %s like ''%s'' and io.docqueue_id=''2H30000101''';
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

function scrGetStoreCardRel_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT x_sc_abra FROM Defrolldata WHERE x_division=''%s'' and x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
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
function scrGetStoreCardRel2_ID(AOS : TNxCustomObjectSpace; AFieldName : string) : string;
const
  cSQL = 'SELECT x_sc_abra FROM Defrolldata WHERE x_division=''%s'' and clsid=''EYHRBJKRUG0OP1YIJR13SQIPNW'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName]), mList);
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

begin
end.