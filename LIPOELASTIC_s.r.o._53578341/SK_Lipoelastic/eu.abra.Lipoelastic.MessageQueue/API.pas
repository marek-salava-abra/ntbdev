uses '.const';

function API_GetInstanceKey_By_VATIdentNumber(AVATIdentNumber: String): String;
begin
  Result := AnsiLeftStr(AVATIdentNumber, 2);
end;


procedure API_LoadConnection(AOS: TNxCustomObjectSpace; AInstanceKey: String; var AURL: String; var AAuthorization: String);
var
  mURLKey, mAuthorizationKey: String;
begin
  AURL := '';
  AAuthorization := '';
  if not Assigned(AOS) then
    RaiseException('ObjectSpace pro nacteni konfigurace API neni prirazen.');
  mURLKey := cAPI_SECURESTORE_KEY_PREFIX + AInstanceKey + cAPI_URL_SECURESTORE_KEY_SUFFIX;
  mAuthorizationKey := cAPI_SECURESTORE_KEY_PREFIX + AInstanceKey + cAPI_AUTHENTICATION_SECURESTORE_KEY_SUFFIX;

  if not AOS.ReadFromSecureStore(mURLKey, AURL) then
    RaiseException('V bezpecnem ulozisti nebyl nalezen klic ' + mURLKey + '.');
  if NxIsBlank(AURL) then
    RaiseException('api.connection_url_empty key=' + mURLKey);
  if not AOS.ReadFromSecureStore(mAuthorizationKey, AAuthorization) then
    RaiseException('V bezpecnem ulozisti nebyl nalezen klic ' + mAuthorizationKey + '.');
  if NxIsBlank(AAuthorization) then
    RaiseException('api.connection_authentication_empty key=' + mAuthorizationKey);
end;


procedure API_LoadConnection_By_VATIdentNumber(AOS: TNxCustomObjectSpace; AVATIdentNumber: String;
  var AInstanceKey: String; var AURL: String; var AAuthorization: String);
begin
  AInstanceKey := '';
  AURL := '';
  AAuthorization := '';
  AInstanceKey := API_GetInstanceKey_By_VATIdentNumber(AVATIdentNumber);
  API_LoadConnection(AOS, AInstanceKey, AURL, AAuthorization);
end;



function API_GET(AOS: TNxCustomObjectSpace; aPath:String): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mAuthorization, mURL: string;
  mHTTPStatus: Integer;
begin
  Result := nil;
  if not Assigned(AOS) then
    RaiseException('ObjectSpace pro načtení autentizace API není přiřazen.');

  if not AOS.ReadFromSecureStore(cMQ_CZ_AUTHENTICATION_SECURESTORE_KEY, mAuthorization) then
    RaiseException('V bezpečném úložišti nebyl nalezen klíč ' + cMQ_CZ_AUTHENTICATION_SECURESTORE_KEY + '.');

  if not AOS.ReadFromSecureStore(cURL_SECURESTORE_KEY, mURL) then
    RaiseException('V bezpečném úložišti nebyl nalezen klíč ' + cURL_SECURESTORE_KEY + '.');
  if Copy(mURL, Length(mURL), 1) <> '/' then
    mURL := mURL + '/';
  try
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', mURL+aPath);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization','Basic '+mAuthorization);
    mWinHTTP.Send();
    mHTTPStatus := StrToInt(mWinHTTP.Status);
    if (mHTTPStatus < 200) or (mHTTPStatus >= 300) then
      RaiseException('HTTP ' + IntToStr(mHTTPStatus) + ': ' + mWinHTTP.ResponseText);
    Result:=TJSONSuperObject.ParseString(ConvertToText(mWinHTTP.Responsebody), True);
    if not Assigned(Result) then
      RaiseException('API returned invalid JSON.');
  except
    RaiseException('API_GET failed path=' + aPath + ' error=' + ExceptionMessage);
  end;
end;



function API_POST(AOS: TNxCustomObjectSpace; aJSON:TJSONSuperObject;AName:string; AIsScript: Boolean = True):TJSONSuperObject;
var
 mWinHTTP:Variant;
 mResultJSON:TJSONSuperObject;
 mSuffix: string;
 mAuthorization, mURL: string;
 mHTTPStatus: Integer;
begin
  mSuffix:= '';
  if AIsScript = True then mSuffix:= 'script/eu.abra.alec.Lipoelastic.API_Sync/lib/';

  if not Assigned(AOS) then
    RaiseException('ObjectSpace pro načtení autentizace API není přiřazen.');

  if not AOS.ReadFromSecureStore(cMQ_CZ_AUTHENTICATION_SECURESTORE_KEY, mAuthorization) then
    RaiseException('V bezpečném úložišti nebyl nalezen klíč ' + cMQ_CZ_AUTHENTICATION_SECURESTORE_KEY + '.');

  if not AOS.ReadFromSecureStore(cURL_SECURESTORE_KEY, mURL) then
    RaiseException('V bezpečném úložišti nebyl nalezen klíč ' + cURL_SECURESTORE_KEY + '.');

  try
   mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
   mWinHTTP.Open('POST', mURL+mSuffix+aName);
   mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
   mWinHTTP.SetRequestHeader('Authorization','Basic '+mAuthorization);
   mWinHTTP.Send(aJSON.AsJson);
   mHTTPStatus:=StrToInt(mWinHTTP.status);
   mResultJSON:=TJSONSuperObject.Create;
   mResultJSON.S['Category']:=aName;
   mResultJSON.S['ServiceName']:=cServiceName;
   mResultJSON.I['HTTPStatus']:=mHTTPStatus;
   mResultJSON.S['InputJSON']:='#'+aJSON.AsString+'#';
   if (mHTTPStatus >= 200) and (mHTTPStatus < 300) then begin
     Result:=TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
     mResultJSON.S['Status']:='OK';
   end else begin
     Result:=TJSONSuperObject.create;
     Result.S['ID']:='';
     Result.S['status']:= 'error';
     Result.S['statusMessage']:= mWinHTTP.status;
     Result.S['responseText']:= mWinHTTP.ResponseText;
     mResultJSON.S['Status']:='Error1';
   end;
   API_Result(AOS, mResultJSON);
  except
   Result:=TJSONSuperObject.create;
   Result.S['error']:='error';
   Result.S['except']:=ExceptionMessage;
   mResultJSON:=TJSONSuperObject.Create;
   mResultJSON.S['Category']:=aName;
   mResultJSON.S['ServiceName']:=cServiceName;
   mResultJSON.I['HTTPStatus']:=404;
   mResultJSON.S['InputJSON']:=aJSON.AsString;
   mResultJSON.S['Status']:='Error1';
   API_Result(AOS, mResultJSON);
  end;
end;


function API_PUT(AOS: TNxCustomObjectSpace; AJSON: TJSONSuperObject; AObjectName, AID: String; AOperation: String = ''): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mLogJSON, mLogResultJSON: TJSONSuperObject;
  mAuthorization, mURL, mPath, mResponseText: String;
  mHTTPStatus: Integer;
begin
  if not Assigned(AOS) then
    RaiseException('ObjectSpace pro nacteni autentizace API neni prirazen.');
  if not Assigned(AJSON) then
    RaiseException('Vstupni JSON pro PUT neni prirazen.');
  if NxIsBlank(AObjectName) then
    RaiseException('Nazev ciloveho API objektu pro PUT neni vyplnen.');
  if NxIsEmptyOID(AID) then
    RaiseException('ID ciloveho API objektu pro PUT neni vyplneno.');

  if not AOS.ReadFromSecureStore(cMQ_CZ_AUTHENTICATION_SECURESTORE_KEY, mAuthorization) then
    RaiseException('V bezpecnem ulozisti nebyl nalezen klic ' +
      cMQ_CZ_AUTHENTICATION_SECURESTORE_KEY + '.');
  if not AOS.ReadFromSecureStore(cURL_SECURESTORE_KEY, mURL) then
    RaiseException('V bezpecnem ulozisti nebyl nalezen klic ' + cURL_SECURESTORE_KEY + '.');

  mPath := AObjectName + '/' + AID;
  if not NxIsBlank(AOperation) then
    mPath := mPath + '/' + AOperation;
  mPath := mPath + '?select=id';
  if Copy(mURL, Length(mURL), 1) = '/' then
    mURL := mURL + mPath
  else
    mURL := mURL + '/' + mPath;

  mLogJSON := nil;
  mLogResultJSON := nil;
  try
    try
      mWinHTTP := CreateOleObject('WinHttp.WinHttpRequest.5.1');
      mWinHTTP.Open('PUT', mURL);
      mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
      mWinHTTP.SetRequestHeader('Authorization', 'Basic ' + mAuthorization);
      mWinHTTP.Send(AJSON.AsJson);

      mHTTPStatus := StrToInt(mWinHTTP.Status);
      mResponseText := mWinHTTP.ResponseText;

      mLogJSON := TJSONSuperObject.Create;
      mLogJSON.S['Category'] := AObjectName;
      mLogJSON.S['ServiceName'] := cServiceName;
      mLogJSON.I['HTTPStatus'] := mHTTPStatus;
      mLogJSON.S['InputJSON'] := '#' + AJSON.AsString + '#';

      if (mHTTPStatus >= 200) and (mHTTPStatus < 300) then begin
        if NxIsBlank(mResponseText) then
          Result := TJSONSuperObject.Create
        else
          Result := TJSONSuperObject.ParseString(mResponseText, True);

        if not Assigned(Result) then begin
          Result := TJSONSuperObject.Create;
          Result.S['status'] := 'error';
          Result.S['statusMessage'] := IntToStr(mHTTPStatus);
          Result.S['responseText'] := mResponseText;
          Result.S['description'] := 'API returned invalid JSON.';
          mLogJSON.S['Status'] := 'Error';
        end else begin
          if NxIsEmptyOID(Result.S['ID']) and NxIsEmptyOID(Result.S['id']) then
            Result.S['ID'] := AID;
          Result.I['HTTPStatus'] := mHTTPStatus;
          mLogJSON.S['Status'] := 'OK';
        end;
      end else begin
        Result := TJSONSuperObject.Create;
        Result.S['ID'] := '';
        Result.S['status'] := 'error';
        Result.S['statusMessage'] := IntToStr(mHTTPStatus);
        Result.S['responseText'] := mResponseText;
        mLogJSON.S['Status'] := 'Error';
      end;
    except
      Result := TJSONSuperObject.Create;
      Result.S['error'] := 'error';
      Result.S['except'] := ExceptionMessage;

      mLogJSON.Free;
      mLogJSON := TJSONSuperObject.Create;
      mLogJSON.S['Category'] := AObjectName;
      mLogJSON.S['ServiceName'] := cServiceName;
      mLogJSON.I['HTTPStatus'] := 0;
      mLogJSON.S['InputJSON'] := AJSON.AsString;
      mLogJSON.S['Status'] := 'Error';
    end;

    mLogResultJSON := API_Result(AOS, mLogJSON);
  finally
    mLogResultJSON.Free;
    mLogJSON.Free;
  end;
end;


function API_Result(AOS: TNxCustomObjectSpace; AJSON: TJSONSuperObject): TJSONSuperObject;
const
  cNewRelicApiKey = 'NewRelic_Token';
var
  mWinHTTP: Variant;
  mApiKey: String;
begin
  try
    if not Assigned(AOS) then
      RaiseException('ObjectSpace pro načtení klíče New Relic není přiřazen.');
    if not AOS.ReadFromSecureStore(cNewRelicApiKey, mApiKey) then
      RaiseException('V bezpečném úložišti nebyl nalezen klíč ' + cNewRelicApiKey + '.');
    if NxIsBlank(mApiKey) then
      RaiseException('Klíč ' + cNewRelicApiKey + ' v bezpečném úložišti je prázdný.');
    mWinHTTP := CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('POST', 'https://log-api.eu.newrelic.com/log/v1');
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Api-Key', mApiKey);
    mWinHTTP.Send(AJSON.AsJson);
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    Result := TJSONSuperObject.Create;
    Result.S['error'] := 'error';
  end;
end;


function ValueDialog(aSite:TSiteForm;var aList:TStringList;var aValue, aName:string;) : boolean;
var
  mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mValueCB:TComboBox;
begin
  Result := False;
  mForm := TForm.Create(Application.MainForm);
  mForm.BorderIcons := [biSystemMenu];
  mForm.Left := 30;
  mForm.Top := 50;
  mForm.Width := 330;  // sirka
  mForm.Height := 100; // vyska
  mForm.Caption := 'Vyberte '+aName;
  mForm.OnCloseQuery:= @OnFormCloseAction;

  mLbl := TLabel.Create(mForm);
  mLbl.Caption := 'Hodnota';
  mLbl.Left := 10;
  mLbl.Top := 10;
  mLbl.Name := 'lblQuantity';
  mForm.InsertControl(mLbl);

  mValueCB:= TComboBox.Create(mForm);
  mValueCB.Parent:=mForm;
  mValueCB.Left := 60;
  mValueCB.Top := 8;
  mValueCB.Width := 240;
  mValueCB.Items:=aList;
  mValueCB.ItemIndex:=0;

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'OK';
  mBtn.ModalResult := mrOk;
  mBtn.Cancel := False;
  mBtn.Default := True;
  mBtn.Left :=  mForm.Width - 2*(mBtn.Width+2) - 20;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnOK';
  mForm.InsertControl(mBtn);

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'Storno';
  mBtn.ModalResult := mrCancel;
  mBtn.Cancel := True;
  mBtn.Left := mForm.Width - (mBtn.Width+2) - 20;;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnCancel';
  mForm.InsertControl(mBtn);

  Result := mForm.ShowModal(Asite)= mrOK;
  if Result then begin
    aValue:=mValueCB.Text;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

function ConvertToText(aUnicodeBytes: TBytes): String;
var
  mUnicodeBites: TBytes;
begin
  mUnicodeBites := TEncoding.Convert(aUnicodeBytes,Encoding_cpUTF_8,Encoding_cpUTF_16);
  Result := TEncoding.Unicode.GetString(mUnicodeBites);
end;

function HUB_API_POST(var aOS:TNxCustomObjectSpace;var aInputJSON:TJSONSuperObject): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mURL, mToken:string;
begin
  try
    if not AOS.ReadFromSecureStore('HUB_URL', mURL) then
     RaiseException('V bezpečném úložišti nebyl nalezen klíč HUB_URL.');
    if not AOS.ReadFromSecureStore('HUB_Token', mToken) then
     RaiseException('V bezpečném úložišti nebyl nalezen klíč HUB_Token.');
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('POST', mURL);
    mWinHTTP.SetRequestHeader('Accept', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization', 'Bearer '+mToken);
    mWinHTTP.Send(aInputJSON.AsJson);
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then ShowMessage('Při POST dostazu nastala neočekávaná chyba: '+ExceptionMessage);
  end;
end;

procedure POST_RecievedOrdersToIssuedOrders(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mOS: TNxCustomObjectSpace;
  mInputJSON, mOutputJSON:TJSONSuperObject;
  mReceivedOrder_ID:string;
begin
  mInputJSON:=TJSONSuperObject.Create;
  mOutputJSON:=TJSONSuperObject.Create;
  mInputJSON:=TJSONSuperObject.ParseString(ARequest.Body,True);
  try
    mOS:= AContext.GetObjectSpace;
    if not(NxIsEmptyOID(mInputJSON.S['IssuedOrder_ID'])) then begin
        mReceivedOrder_ID:=mOS.SQLSelectFirstAsString('Select distinct(SourceHeader_ID) from receivedorderstoIssuedOrders where TargetHeader_ID='+QuotedStr(mInputJSON.S['IssuedOrder_ID']),'');
        mOutputJSON.S['ReceivedOrder_ID']:=mReceivedOrder_ID;
        AResponse.Body:=mOutputJSON.AsString;
        AResponse.SetHeader('Content-Type','application/json');
        AResponse.Status := 200;
    end;
  except
 
  end;
end;






begin
end.
