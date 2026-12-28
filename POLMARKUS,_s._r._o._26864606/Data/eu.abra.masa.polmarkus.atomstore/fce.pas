uses '.const';

function API_GET(AURL, aToken:string): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mRequest, mLogin: string;
begin
  try
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', AURL);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('X-API-TOKEN', aToken);
    mWinHTTP.Send('');
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    Result:= TJSONSuperObject.Create;
    Result.S['Except']:= 'Funkce API_GET - nastala neočekávaná chyba: '+ExceptionMessage;
  end;
end;

function API_PUT(AURL, aToken:string; aJSON:TJSONSuperObject): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mBodyUtf8: TBytes;
  mVariantBody: Variant;
  mI, mLen: Integer;
begin
  try
    mBodyUtf8 := TEncoding.UTF8.GetBytes(aJSON.AsJSON(False));
      mLen := Length(mBodyUtf8);
      if mLen > 0 then
      begin
        mVariantBody := VarArrayCreate([0, mLen - 1], varByte);
        for mI := 0 to mLen - 1 do
          mVariantBody[mI] := mBodyUtf8[mI];
      end
    else  mVariantBody := Null;
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('PUT', AURL);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('X-API-TOKEN', aToken);
    mWinHTTP.Send(mVariantBody);
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    Result:= TJSONSuperObject.Create;
    Result.S['Except']:= 'Funkce API_PUT - nastala neočekávaná chyba: '+ExceptionMessage;
  end;
end;

function API_POST2(AURL, aToken:string; aJSON:TJSONSuperObject): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mBodyUtf8: TBytes;
  mVariantBody: Variant;
  mI, mLen: Integer;
begin
  try
    mBodyUtf8 := TEncoding.UTF8.GetBytes(aJSON.AsJSON(False));
      mLen := Length(mBodyUtf8);
      if mLen > 0 then
      begin
        mVariantBody := VarArrayCreate([0, mLen - 1], varByte);
        for mI := 0 to mLen - 1 do
          mVariantBody[mI] := mBodyUtf8[mI];
      end
    else  mVariantBody := Null;
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('POST', AURL);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('X-API-TOKEN', aToken);
    mWinHTTP.Send(mVariantBody);
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    Result:= TJSONSuperObject.Create;
    Result.S['status']:= 'Funkce API_PUT - nastala neočekávaná chyba: '+ExceptionMessage;
  end;
end;


function API_GET_PORTAL(AURL, aToken:string): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mRequest, mLogin: string;
begin
  try
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', AURL);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization', 'Bearer '+aToken);
    mWinHTTP.Send('');
    if mWinHTTP.status = 200 then begin
     Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
    end else begin
     Result:= TJSONSuperObject.Create;
     Result.S['Except']:= 'Funkce API_GET - nastala očekávaná chyba: '+IntToStr(mWinHTTP.status);
    end;
  except
    Result:= TJSONSuperObject.Create;
    Result.S['Except']:= 'Funkce API_GET - nastala neočekávaná chyba: '+ExceptionMessage;
  end;
end;

function API_POST(aJSON:TJSONSuperObject;aURL, aToken:string; AOS:TNxCustomObjectSpace):TJSONSuperObject;
var
 mWinHTTP:Variant;
begin


  try
   mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
   mWinHTTP.Open('POST', aURL);
   mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
   mWinHTTP.Send(aJSON.AsJson);
   Result:=TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
   CFxLog.SaveLog(NxCreateContext(aOS),'ERR','Chyba POST',ExceptionMessage,2,Now);
  end;
end;

function ToVariantBytesUTF8(const S: string): Variant;
var
  bytes: TBytes;
  v: Variant;
  i: Integer;
begin
  bytes := TEncoding.UTF8.GetBytes(S);  // čisté UTF-8 bez BOM
  v := VarArrayCreate([0, Length(bytes)-1], varByte);
  for i := 0 to Length(bytes)-1 do
    v[i] := bytes[i];
  Result := v;
end;

Function GetActualTokenPortal(var AOS:TNxCustomObjectSpace):string;
var
 mJSON, mResultJson:TJSONSuperObject;
 mURL, mBody:string;
 mBool:Boolean;
 mWinHTTP:Variant;
begin
 mJSON:=TJSONSuperObject.Create;
 mJSON.S['user']:=cLoginPortal;
 mJSON.S['password']:=cPasswordPortal;
 mURL:=cURLPortal+'Account/login';
 CFxLog.SaveLog(NxCreateContext(aOS),'ERR','Token',mJSON.AsString,2,Now);
  try
   mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
   mWinHTTP.Open('POST', mURL);
   mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
   mWinHTTP.SetRequestHeader('Accept', 'application/json');
   mWinHTTP.Send(mJSON.AsJson);
   Sleep(2000);
   mResultJson:=TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
   Result:=mResultJson.S['tokenJWT'];
   CFxLog.SaveLog(NxCreateContext(aOS),'ERR','LogToken',mWinHTTP.GetAllResponseHeaders+#13#10+mjson.AsString+#13#10+ mWinHTTP.ResponseText,2,Now);
  except
   CFxLog.SaveLog(NxCreateContext(aOS),'ERR','Chyba POST',ExceptionMessage,2,Now);
  end;
end;

Function GetActualToken(var AOS:TNxCustomObjectSpace):string;
var
 mJSON, mResultJson:TJSONSuperObject;
 mURL:string;
 mBool:Boolean;
begin
 mJSON:=TJSONSuperObject.Create;
 mJSON.S['login']:=cLogin;
 mJSON.S['password']:=cPassword;
 mURL:=cURL+'users/authorize/language:cze';
 mJSON.SaveToFile(cCURLPath+'data.json');
 mBool:=ShellAPI.Execute('open','curl.bat','',cCurlPath);
 Sleep(2000);
 mResultJson:=TJSONSuperObject.ParseFile(cCurlPath+'token.json',false);
 if mResultJson.S['status']='ok' then Result:=mResultJson.S['token']
   else Result:='chyba';
end;

function GetVatRate_ID(AOS : TNxCustomObjectSpace; AValue,AValue2 : string) : string;
const
  cSQL = 'SELECT ID FROM VatRates WHERE Country_ID = ''%s'' and tariff=''%s'' and Hidden = ''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue,AValue2]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


function ExtractBODNumbers(const mInput: string): string;
var
  mParts, mLines: TStringList;
  mLine, mCode: string;
  mI: Integer;
begin
  Result := '';
  mLines := TStringList.Create;
  mParts := TStringList.Create;
  try
    // Rozdělení podle <br />
    mLines.Text := NxSearchReplace(mInput, '<br />', nxCrLf, [srAll]);

    for mI := 0 to mLines.Count - 1 do
    begin
      mLine := Trim(mLines[mI]);
      if mLine = '' then
        Continue;

      // Rozdělení na číslo a zbytek (/WZ)
      //mParts.Delimiter := '/';
      mParts.Delimiter := '#';
      mParts.StrictDelimiter := True;
      mParts.DelimitedText := mLine;

      if mParts.Count > 0 then
      begin
        mCode := Trim(mParts[0]);
        if Result = '' then
          Result := mCode
        else
          Result := Result + ';' + mCode;
      end;
    end;
  finally
    mLines.Free;
    mParts.Free;
  end;
end;

function mCompileDate(const AText : string) : TDate;
var
  mYear, mMonth, mDay, a : string;
begin
  a := AText;
  mYear  := NxToken(a, '-');
  mMonth  := NxToken(a, '-');
  mDay := NxToken(a, '-');


  a := Format('%s.%s.%s', [mDay,mMonth, mYear]);
  Result := StrToDate(a);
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