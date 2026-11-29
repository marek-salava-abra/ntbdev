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
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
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
{
  Funkce pro dohledání skladové karty
}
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

begin
end.