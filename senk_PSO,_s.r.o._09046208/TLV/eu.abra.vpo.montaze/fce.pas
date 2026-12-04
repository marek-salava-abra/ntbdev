
{
  Funkce pro dohledání skladové karty
}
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
function scrGetMOPR_Standart(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_freeforreservation FROM DefRollData WHERE %s=''%s'' and Hidden=''N'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4''';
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

function scrGetMOPR_Promena(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_promena_abra FROM DefRollData WHERE %s=''%s'' and Hidden=''N'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4''';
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

function scrGetMOPR_Typ(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_RelayNr FROM DefRollData WHERE %s=''%s'' and Hidden=''N'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4''';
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


begin
end.