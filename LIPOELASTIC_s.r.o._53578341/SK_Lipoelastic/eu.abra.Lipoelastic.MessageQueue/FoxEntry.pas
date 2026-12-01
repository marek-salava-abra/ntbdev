uses '.API';

function FOXENTRY_POST(AOS: TNxCustomObjectSpace; aEndpoint: String; aJSON: TJSONSuperObject): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mToken: string;
  mHTTPStatus: Integer;
begin
  if not AOS.ReadFromSecureStore(cFOXENTRY_TOKEN_SECURESTORE_KEY, mToken) then
    RaiseException('V bezpečném uložišti nebyl nalezen klíč ' + cFOXENTRY_TOKEN_SECURESTORE_KEY + '.');

  mHTTPStatus := 0;
  try
    mWinHTTP := CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('POST', cFOXENTRY_API_URL + aEndpoint);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Accept', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization', 'Bearer ' + mToken);
    mWinHTTP.SetRequestHeader('api-version', cFOXENTRY_API_VERSION);
    mWinHTTP.Send(aJSON.AsJson);

    mHTTPStatus := StrToInt(mWinHTTP.Status);
    if (mHTTPStatus >= 200) and (mHTTPStatus < 300) then begin
      Result := TJSONSuperObject.ParseString(ConvertToText(mWinHTTP.ResponseBody), True);
    end else begin
      Result := TJSONSuperObject.Create;
      Result.I['status'] := mHTTPStatus;
      Result.S['statusMessage'] := mWinHTTP.StatusText;
      Result.S['responseText'] := ConvertToText(mWinHTTP.ResponseBody);
    end;
  except
    Result := TJSONSuperObject.Create;
    Result.I['status'] := 0;
    Result.S['endpoint'] := aEndpoint;
    Result.S['error'] := ExceptionMessage;
  end;

  if not Assigned(Result) then
    Result := TJSONSuperObject.Create;
  Result.I['httpStatus'] := mHTTPStatus;
end;

function FOXENTRY_HTTPStatusDetail(AResponse: TJSONSuperObject): String;
begin
  Result := '';
  if Assigned(AResponse) then begin
    if AResponse.I['httpStatus'] > 0 then
      Result := 'HTTP ' + IntToStr(AResponse.I['httpStatus'])
    else
      Result := 'Bez HTTP odpovědi';
  end;
end;

function FOXENTRY_ResultIsValid(aResultJSON: TJSONSuperObject): Boolean;
begin
  Result := False;
  if not Assigned(aResultJSON) then Exit;

  try
    Result := aResultJSON.O['response'].O['result'].B['isValid'];
  except
    Result := False;
  end;
end;

function FOXENTRY_ResultIsValidOrFormatCorrected(aResultJSON: TJSONSuperObject): Boolean;
var
  i: Integer;
  mResultCorrected: TJSONSuperObject;
  mFixes: TJSONSuperObjectArray;
begin
  Result := FOXENTRY_ResultIsValid(aResultJSON);
  if Result then Exit;

  try
    mResultCorrected := aResultJSON.O['response'].O['resultCorrected'];
    if not Assigned(mResultCorrected) then Exit;
    if not mResultCorrected.B['isValid'] then Exit;

    mFixes := mResultCorrected.A['fixes'];
    if (not Assigned(mFixes)) or (mFixes.Length = 0) then Exit;

    Result := True;
    for i := 0 to mFixes.Length - 1 do begin
      if UpperCase(mFixes.O[i].S['group']) <> 'FORMAT' then begin
        Result := False;
        Exit;
      end;
    end;
  except
    Result := False;
  end;
end;

function FOXENTRY_ValidateEmail(AOS: TNxCustomObjectSpace; aEmail: String; var aResultJSON: TJSONSuperObject): Boolean;
var
  mJSON: TJSONSuperObject;
begin
  Result := False;
  aResultJSON := nil;
  mJSON := TJSONSuperObject.Create;
  try
    mJSON.O['request'] := mJSON.CreateJSON;
    mJSON.O['request'].O['query'] := mJSON.CreateJSON;
    mJSON.O['request'].O['options'] := mJSON.CreateJSON;
    mJSON.O['request'].O['query'].S['email'] := aEmail;
    mJSON.O['request'].O['options'].S['validationType'] := 'extended';

    aResultJSON := FOXENTRY_POST(AOS, 'email/validate', mJSON);
    Result := FOXENTRY_ResultIsValid(aResultJSON);
  finally
    mJSON.Free;
  end;
end;

function FOXENTRY_ValidatePhone(AOS: TNxCustomObjectSpace; aPhoneNumber: String; var aResultJSON: TJSONSuperObject): Boolean;
var
  mJSON: TJSONSuperObject;
begin
  Result := False;
  aResultJSON := nil;
  mJSON := TJSONSuperObject.Create;
  try
    mJSON.O['request'] := mJSON.CreateJSON;
    mJSON.O['request'].O['query'] := mJSON.CreateJSON;
    mJSON.O['request'].O['options'] := mJSON.CreateJSON;
    mJSON.O['request'].O['query'].S['numberFull'] := aPhoneNumber;
    mJSON.O['request'].O['options'].S['validationType'] := 'extended';

    aResultJSON := FOXENTRY_POST(AOS, 'phone/validate', mJSON);
    Result := FOXENTRY_ResultIsValidOrFormatCorrected(aResultJSON);
  finally
    mJSON.Free;
  end;
end;

function FOXENTRY_ValidateAddress(AOS: TNxCustomObjectSpace; aStreetWithNumber, aCity, aZIP, aCountry: String; var aResultJSON: TJSONSuperObject): Boolean;
var
  mJSON: TJSONSuperObject;
begin
  Result := False;
  aResultJSON := nil;

  if (Trim(aStreetWithNumber) = '') and (Trim(aCity) = '') and
     (Trim(aZIP) = '') and (Trim(aCountry) = '') then begin
    aResultJSON := TJSONSuperObject.Create;
    aResultJSON.I['status'] := 0;
    aResultJSON.S['error'] := 'Pro validaci adresy musí být vyplněn alespoň jeden údaj.';
    Exit;
  end;

  mJSON := TJSONSuperObject.Create;
  try
    mJSON.O['request'] := mJSON.CreateJSON;
    mJSON.O['request'].O['query'] := mJSON.CreateJSON;
    mJSON.O['request'].O['options'] := mJSON.CreateJSON;
    if Trim(aStreetWithNumber) <> '' then
      mJSON.O['request'].O['query'].S['streetWithNumber'] := aStreetWithNumber;
    if Trim(aCity) <> '' then
      mJSON.O['request'].O['query'].S['city'] := aCity;
    if Trim(aZIP) <> '' then
      mJSON.O['request'].O['query'].S['zip'] := aZIP;
    if Trim(aCountry) <> '' then
      mJSON.O['request'].O['query'].S['country'] := aCountry;
    mJSON.O['request'].O['options'].S['dataScope'] := 'basic';

    aResultJSON := FOXENTRY_POST(AOS, 'location/validate', mJSON);
    Result := FOXENTRY_ResultIsValidOrFormatCorrected(aResultJSON);
  finally
    mJSON.Free;
  end;
end;

begin
end.
