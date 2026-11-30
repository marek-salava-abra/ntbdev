uses 'eu.abra.masa.tomek.TemplateDoc.Consts';

function LastCharPos(const Chr: char;const S: string): integer;
var
  i: Integer;
begin
  Result := 0;
  for i := length(S) downto 1 do
    if S[i] = Chr then
    begin
      Result := i;
      Break;
    end;
end;

function GetFirstSQLResult(AObjectSpace: TNxCustomObjectSpace; ASQL: String; ADefaultValue: String = ''): String;
var
  mStrings: TStringList;
begin
  mStrings := TStringList.Create;
  try
    AObjectSpace.SQLSelect(ASQL, mStrings);
    if mStrings.Count > 0 then begin
      Result := mStrings.Strings[0];
    end else begin
      Result := ADefaultValue;
    end;
  finally
    mStrings.Free;
  end;
end;

function GetClsIDCurrentObject(ASite: TSiteForm): string;
var
  mBo : TNxCustomBusinessObject;
begin
  Result := '';
  if ASite is TBusRollSiteForm then
     mBo := TBusRollSiteForm(ASite).CurrentObject
  else
    mBo := TDynSiteForm(ASite).CurrentObject;
  try
    Result := mBo.CLSID;
  finally
    mBo.Free;
  end;
end;



function GetUserFieldCode(aOS:TNxCustomObjectSpace;aCLSID,aFieldName:String):Integer;
const
  cSQLFieldCode = 'select uf2.fieldcode from UserFieldDefs UF join UserFieldDefs2 UF2 on uf2.parent_id = uf.id '
     +' where uf.clsid = ''%s'' and uf2.extrafield =''%s'' and uf2.System = ''%s'' and upper(uf2.fieldname) = ''%s''';
var
  mPref : char;
  mSys,mExtra:Char;
begin
   aFieldName := UpperCase(Trim(aFieldName));
   mPref := Copy(aFieldName,1,1);
   Delete(aFieldName,1,2);
   case mPref of
   'S': begin
          mSys := 'A';
          mExtra := 'N';
        end;
   'U': begin
          mSys := 'N';
          mExtra := 'N';
        end;
   'Y': begin
          mSys := 'A';
          mExtra := 'A';
        end;
   'X': begin
          mSys := 'N';
          mExtra := 'A';
        end;
     else RaiseException('Nepodporovaný prefix ' + mPref);
   end;
   Result := StrToInt(GetFirstSQLResult(aOS,Format(cSQLFieldCode,[aCLSID,mExtra,mSys,aFieldName]),'0'));
end;

function GetBookmarkValue(aBo:TNxCustomBusinessObject;aIniFile:TIniFile;aBookmark:string):string;
var
  N: Integer;
  mBook,S : String;
begin
  Result := '';
  if not Assigned(aIniFile) then //osetreni, ze nemmusi byt definovan globalni nebo individualni init file a pak nema cenu nic zkoumat
    Exit;
  S := '';
  aBookmark := NxSearchReplace(aBookmark,'__','.',[srAll]);
  mBook := aIniFile.ReadString(cSecBookmark,aBookmark,'');
  N := LastCharPos('_',aBookmark);                   // Ještě dohledám zda nejde jen o index téže hodnoty
  if mBook='' then begin // výraz má přednost
    if N>0 then                              // Hledame zdvojeni Bookmarku jen poslednim indexem
      if NxIsNumeric(Copy(aBookmark,N+1,Length(aBookmark))) then begin
        S :=Copy(aBookmark,1,N-1);
        mBook := aIniFile.ReadString(cSecBookmark,S,'');
        if mBook = '' then
          mBook := Trim(S);
      end;
    if mBook='' then
      mBook := Trim(aBookmark);
  end;
  if mBook<>'' then begin
      try
        S := NxEvalObjectExprAsString(aBo,mBook);
      except
        S := '';
      end;
      if S='' then begin
        if N >0 then begin
          mBook :=Copy(mBook,1,N-1);
          mBook := Copy(mBook,1,N);
          try
            S:= NxEvalObjectExprAsString(aBo,mBook);
          except
            S := '';
          end;
        end;
      end;
  end;
 Result := S;
end;

function TestInstallApp(const aAppName : String):Boolean;
var
  mRes : Boolean;
begin
  mRes := GetActiveOleObject(aAppName) <> null;
  Result := mRes;
end;

function FoundNextRow(aRows: TNxCustomBusinessMonikerCollection;aPosIndex:Integer;var aRow :TNxCustomBusinessObject;aPostIndex:String = 'PosIndex'):Boolean;
// Vraci radek s nejnizsim posindexem
var
  N : Integer;
  mPos:Integer;
begin
  Result := false;
  mPos := 1000000;
  for N := 0 to aRows.Count - 1  do begin
    if (aRows.BusinessObject[N].GetFieldValueAsInteger(aPostIndex)<mPos) and (aRows.BusinessObject[N].GetFieldValueAsInteger(aPostIndex)>aPosIndex) then begin
       aRow := aRows.BusinessObject[N];
       Result := true;
    end;
  end;
end;

function GetFileName(aFileName,aExtension:String):String;
begin
   aFileName := NxSearchReplace(aFileName,'.','_',[srAll]);
   aFileName := NxSearchReplace(aFileName,'/','_',[srAll]);
   aFileName := NxSearchReplace(aFileName,'-','_',[srAll]);
   Result := aFileName +'.' + aExtension;
end;

function ValidEmail(aMail:string;var aErr:string):Boolean;
var
 S: string;
 N : Integer;
begin
  aMail := Trim(aMail);
  Result := true;
  aErr := '';
  if Length(aMail)<6 then begin
    Result := false;
    aErr := NxIIfStr(AbraVersion.NationalLocalization<>'CH','E-mail nem'#225' minim'#225'ln'#237' d'#233'lku: "','E-mail is not of minimum length: "') + aMail+'"';
    exit;
  end;
  if pos('.',aMail)=0 then begin
    Result := false;
    aErr := NxIIfStr(AbraVersion.NationalLocalization<>'CH','Neobsahuje  znak "." - nepovolen'#253' stav','Does not contain "." - unauthorized condition ');
    Exit;
  end;
  if (Pos(' ',aMail)<>0)
    or (Pos(',',aMail)<>0)
    or (Pos(';',aMail)<>0)
    or (Pos('!',aMail)<>0)
    or (Pos('?',aMail)<>0)
    or (Pos('*',aMail)<>0)
    or (Pos('+',aMail)<>0)
    or (Pos('~',aMail)<>0)
    or (Pos('|',aMail)<>0)
    or (Pos('#',aMail)<>0)
  then begin
    Result := false;
    aErr := NxIIfStr(AbraVersion.NationalLocalization<>'CH','E-mail obsahuje nepovolen'#253' znak','The email contains an illegal character')+' ";,!?% "...';
    exit;
  end;
  N := pos('@',aMail);
  if N = 0 then begin
    Result := false;
    aErr := NxIIfStr(AbraVersion.NationalLocalization<>'CH','E-mail neobsahuje znak "@"','Email doesn''t contain "@"');
    exit;
  end;
  S := Copy(aMail,N+1,200);
  if pos('@',S)<>0 then begin
    Result := false;
    aErr := NxIIfStr(AbraVersion.NationalLocalization<>'CH','Obsahuje v'#237'ce jak 1 znak @ - nepovolen'#253' stav','Contains more than 1 @ character - unauthorized state');
    Exit;
  end;
end;

procedure GetEmails(aInEmail: string;aOutEmail:TStringList);
var
  S,mERR : string;
  N : Integer;
  mStr : TStringList;
begin
  mStr := TStringList.Create; // musime odstranit duplicity E-mailu
  try
    aInEmail := NxSearchReplace(LowerCase(aInEmail),',',';',[srAll]); //Sjednotime oddelovac a prevedeme na mala pismena
    aInEmail := NxSearchReplace(aInEmail,' ','',[srAll]);  //Ostranime mezery
    while aInEmail<>'' do begin
      N:= Pos(';',aInEmail);
      if N = 0 then begin
        S := aInEmail;
        aInEmail := '';
      end else begin
       S := Copy(aInEmail,1,N-1);
       Delete(aInEmail,1,N)
      end;
      if ValidEmail(S,mErr) then  //Je to validni E-mail
        mStr.Add(S);
    end;
    mStr.Sort;
    // Odstranime duplicity
    S := '';
    N := 0;
    while N < mStr.Count do
      if S <> mStr.Strings[N] then begin
        S := mStr.Strings[N];
        Inc(N);
      end else mStr.Delete(N);
   for N := 0 to mStr.Count - 1 do
       aOutEmail.Add(mStr.Strings[N]);
   finally
     mStr.Free;
   end;
end;

procedure GetEmailsAdddresses( aOS : TNxCustomObjectSpace;const aFirmID : String;aStrEmail: TStringList);
const
  cFirmElectronicAddress = 'select a.email from firms f join addresses a on a.id = f.electronicaddress_id where f.id = :FirmID';
  cOfficeElectronicAddress = 'select a.email from firmoffices fo join addresses a on a.id = fo.electronicaddress_id where fo.parent_id = :FirmID';
  cFirmResidentAddress = 'select a.email from firms f join addresses a on a.id = f.residenceaddress_id where f.id = :FirmID';
  cFirmPerosns = 'select a.email from firmpersons fp join addresses a on a.id = fp.address_id where fp.parent_id = :FirmID';
 var
   mParams : TNxParameters;
   N,M : Integer;
   S : String;
   mStr:TStringList;
begin
  mParams := TNxParameters.Create;
  mStr := TStringList.Create;
  try
    aStrEmail.Clear;
    mParams.GetOrCreateParam(dtString,'FirmID').AsString := aFirmID;
    aOS.SQLSelect(cFirmElectronicAddress,mStr,mParams);
    if mStr.Count = 0 then
      aOS.SQLSelect(cOfficeElectronicAddress,mStr,mParams);
    if mStr.Count = 0 then
      aOS.SQLSelect(cFirmResidentAddress,mStr,mParams);
    if mStr.Count = 0 then
      aOS.SQLSelect(cFirmPerosns,mStr,mParams);
   //Nejprve v rámci stringu rozdekáme na jednotlivé E-maily
    for  N := 0 to mStr.Count - 1 do begin
      GetEmails(LowerCase(mStr.Strings[N]),aStrEmail);
    aStrEmail.Sort;
    N := 0;
    S := '';
    while N<aStrEmail.Count-1 do
      if S<>aStrEmail.Strings[N] then begin
        S := aStrEmail.Strings[N];
        Inc(N);
      end else aStrEmail.Delete(N);
    end;
  finally
    mParams.Free;
    mStr.Free;
  end;
end;

function SendEmail(aOs : TNxCustomObjectSpace;aEmailState : Integer;const aAccountID,aFirmID,aSubject,aBody,aFileAttach:String; aStrMail:TStringList):string;
var
  mBoSend : TNxEmailSent;
  mRecip: TNxCustomBusinessObject;
  N : Integer;
begin
  Result := '';
  mBoSend:= TNxEmailSent(aOs.CreateObject(Class_EmailSent));
  try
    mBoSend.New;
    mBoSend.Prefill;
    mBoSend.SetFieldValueAsString('EmailAccount_ID',aAccountID);
    mBOSend.SetFieldValueAsString('Firm_ID', aFirmID);
    mBOSend.SetFieldValueAsString('Subject',aSubject);
    mBOSend.SetFieldValueAsInteger('BodySavedAs',0);
    mBOSend.SetFieldValueAsString('Body',aBody);
    if trim(aFileAttach)<>'' then
      mBoSend.AttachFile(aFileAttach);
    for N := 0 to aStrMail.Count - 1 do begin
      mRecip:= mBoSend.GetCollectionMonikerForFieldCode(mBoSend.GetFieldCode('Recipients')).AddNewObject;
      mRecip.SetFieldValueAsString('Email', aStrMail.Strings[N]);
      mBOSend.SetFieldValueAsInteger('SentState', aEmailState);
    end;
    mBoSend.Save;
    Result := mBoSend.OID;
  finally
    mBoSend.Free;
  end;
end;

procedure ShowAgenda(AAgendaCLSID: String; AOIDList: TStrings; AContext: TNxContext;aSlot:Boolean=false);
var
  P: TNxParameters;
  mPar: TNxParameter;
begin
  P := TNxParameters.Create;
  try
    P.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := 'Vybranne doklady';
    mPar := P.NewFromDataType(dtList, '_DefaultSelection', pkUnknown) ; //mPar je typu TNxParameter
    mPar := mPar.AsList.NewFromDataType(dtList, 'CONDITIONS', pkUnknown) ;
    mPar := mPar.AsList.NewFromDataType(dtList, 'ID', pkUnknown) ;
    mPar.AsList.NewFromDataType(dtInteger, 'USEDKIND', pkUnknown).AsInteger := 3; //3 = ckList
    mPar.AsList.NewFromDataType(dtString, 'VALUELIST', pkUnknown).AsString := NxStringsToCkListStr(AOIDList);
    ShowDynForm(AAgendaCLSID, AContext, P, nil, aSlot);
  finally
    P.Free;
  end;
end;

procedure GetFilteredRoll(const ARollClassID:string;aStrID:TStringList;const ASiteCommand: string;aSite:TSiteForm);
var
  mP: TNxParameters;
begin
  mP := TNxParameters.Create;
  try
    mP.GetOrCreateParam(dtString, '_Allowed').AsString := aStrID.Text;
    mP.NewFromDataType(dtBoolean, '_Detailed').AsBoolean := true;
    mP.NewFromDataType(dtBoolean, '_InOtherSlot').AsBoolean := false;
    mP.NewFromDataType(dtBoolean, '_WithoutDecision').AsBoolean := true;
    mP.GetOrCreateParam(dtObject, '_AsyncRequestObject').AsObject := aSite;
    NxShowRoll(aSite.SiteContext, ARollClassID, mP, 0, ASiteCommand, aSite{.GetParentForm});
  finally
    mP.Free;
  end;
end;
begin
end.