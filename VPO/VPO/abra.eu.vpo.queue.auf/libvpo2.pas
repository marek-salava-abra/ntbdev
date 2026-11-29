uses 'eu.vpo.constants.const';

procedure Copy (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
var
directory2, division2, mTO, mBusOrder_id, mDivision_ID :string;
mDivisionBO, mBusOrder:TNxCustomBusinessObject;


begin
  mBusOrder_ID:=scrGetBusOrder_ID(OS,'Code',NxLeft(FileName,7));
  if NxIsEmptyOID(mBusOrder_id) then begin
        ProcessContinue := False;
        RaiseException('neni zakázka');
        exit;
      end;
     mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
     mBusOrder.Load(mBusOrder_id,nil);
     if (mBusOrder.GetFieldValueAsBoolean('X_uvolneno')) then DeleteFile(Directory+'\'+FileName);
     if not(mBusOrder.GetFieldValueAsBoolean('X_uvolneno')) then begin
            NxCreateDir(Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky\', NxLeft(filename,2),'20'+NxRight(NxLeft(FileName,4),2),NxLeft(FileName,7)]));
            division2:=nxLeft(Filename,2);
            directory2:=scrGetpath(OS,'code',division2);
                if not(FileExists(directory2+'\'+NxLeft(FileName,7)+'.lck')) then begin
                    NxCopyFile(Directory2 +'\'+ FileName,
                    cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName);
                NxCopyFile(Directory2 +'\'+ FileName,Directory +'\zpracovano\'+ FileName);
                DeleteFile(Directory+'\'+FileName);
                end;
                ProcessContinue := True;
                if FileExists(directory2+'\'+NxLeft(FileName,7)+'.lck') then begin
                   mBusOrder_ID:=scrGetBusOrder_ID(OS,'Code',NxLeft(FileName,7));
                   mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
                   mBusOrder.Load(mBusOrder_id,nil);
                   mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
                   mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
                   mDivisionBO.Load(mDivision_ID,nil);
                   mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
                   SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(OS) ,NxLeft(FileName,7)+ ' zamčeno ', 'Zakázka je uzamčena pro kopírování, uzavřete zakázku v IS KLAES', '', 1);
                end;
   end;
end;

{
  Funkce pro dohledání skladové karty
}
function scrGetPath(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT x_cesta FROM Defrolldata WHERE %s like ''%s'' and Hidden=''N'' and clsid=''EYHRBJKRUG0OP1YIJR13SQIPNW''';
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

begin
end.