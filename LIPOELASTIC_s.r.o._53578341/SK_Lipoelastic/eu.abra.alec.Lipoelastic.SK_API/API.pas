uses '.const';

function API_PUT(aJSON:TJSONSuperObject; AObjectName, AID:string):TJSONSuperObject;
var
 mWinHTTP:Variant;
 mResultJSON:TJSONSuperObject;
begin
  try
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('PUT', cURL + AObjectName + '/' + AID + '?select=id');
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization','Basic '+cAuthorization);
    mWinHTTP.Send(aJSON.AsJson);
    mResultJSON:=TJSONSuperObject.Create;
    mResultJSON.S['Category']:=AObjectName;
    mResultJSON.S['ServiceName']:=cServiceName;
    mResultJSON.I['HTTPStatus']:=StrToInt(mWinHTTP.status);
    mResultJSON.S['InputJSON']:='#'+aJSON.AsString+'#';
    //NxShowSimpleMessage(mWinHTTP.Status, nil);
    if mWinHTTP.status='200' then begin
      Result:=TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
      mResultJSON.S['Status']:='OK';
    end else begin
      Result:=TJSONSuperObject.create;
      Result.S['ID']:='';
      mResultJSON.S['Status']:='Error1';
    end;
    API_Result(mResultJSON);
  except
    //NxShowSimpleMessage(ExceptionMessage, nil);
    Result:=TJSONSuperObject.create;
    Result.S['error']:='error';
    mResultJSON:=TJSONSuperObject.Create;
    mResultJSON.S['Category']:=AObjectName;
    mResultJSON.S['ServiceName']:=cServiceName;
    mResultJSON.I['HTTPStatus']:=404;
    mResultJSON.S['InputJSON']:=aJSON.AsString;
    mResultJSON.S['Status']:='Error1';
    API_Result(mResultJSON);
  end;
end;


function API_Result(aJSON:TJSONSuperObject):TJSONSuperObject;
var
 mWinHTTP:Variant;
begin
  try
   mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
   mWinHTTP.Open('POST', 'https://log-api.eu.newrelic.com/log/v1');
   mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
   mWinHTTP.SetRequestHeader('Api-Key','eu01xx9184505e1c59528b186a0dd8edFFFFNRAL');
   mWinHTTP.Send(aJSON.AsJson);
   Result:=TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
   Result:=TJSONSuperObject.create;
   Result.S['error']:='error';
  end;
end;

function API_GET(aURL:String): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mRequest, mLogin: string;
  mJSON:TJSONSuperObject;
  mList:TStringList;
begin
  try
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', aURL);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization','Basic '+cAuthorization);
    mWinHTTP.Send();
    Result:=TJSONSuperObject.ParseString(ConvertToText(mWinHTTP.Responsebody), True);
  except

  end;
end;


function POST_ImportManager(AContext: TNXContext; AInputCLSID, AOutputCLSID, AInputDocID, ADocQueueID: String): TJSONSuperObject;
var
  mWinHTTP:Variant;
  mJSON, mResultJSON: TJSONSuperObject;
begin
  try
    mJSON:= TJSONSuperObject.Create;
    mJSON.S['Input_Document_CLSID']:= AInputCLSID;
    mJSON.S['Output_Document_CLSID']:= AOutputCLSID;
    mJSON.S['Input_Documents']:= AInputDocID;
    mJSON.O['Params'] := TJSONSuperObject.Create;
    mJSON.O['Params'].S['DocQueue_ID']:= ADocQueueID;

    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('POST', cURL + 'import' + '/?select=id');
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization','Basic '+cAuthorization);

    mWinHTTP.Send(mJSON.AsJson);

    if mWinHTTP.status='201' then begin
      Result:=TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
      mResultJSON.S['Status']:='OK';
    end else begin
      Result:=TJSONSuperObject.create;
      Result.S['ID']:='';
      mResultJSON.S['Status']:='Error1';
    end;
    API_Result(mResultJSON);
  except
    //NxShowSimpleMessage(ExceptionMessage, nil);
    Result:=TJSONSuperObject.create;
    Result.S['error']:='error';
    mResultJSON:=TJSONSuperObject.Create;
    mResultJSON.S['Category']:='ImportManager';
    mResultJSON.S['ServiceName']:=cServiceName;
    mResultJSON.I['HTTPStatus']:=404;
    mResultJSON.S['InputJSON']:=mJSON.AsString;
    mResultJSON.S['Status']:='Error1';
    API_Result(mResultJSON);
  end;
end;

function API_POST(aJSON:TJSONSuperObject;AName:string; AIsScript: Boolean = True):TJSONSuperObject;
var
 mWinHTTP:Variant;
 mResultJSON:TJSONSuperObject;
 mSuffix: string;
begin
  mSuffix:= '';
  if AIsScript = True then mSuffix:= 'script/eu.abra.alec.Lipoelastic.API_Sync/lib/';

  try
   mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
   mWinHTTP.Open('POST', cURL+mSuffix+aName);
   mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
   mWinHTTP.SetRequestHeader('Authorization','Basic '+cAuthorization);
   mWinHTTP.Send(aJSON.AsJson);
   mResultJSON:=TJSONSuperObject.Create;
   mResultJSON.S['Category']:=aName;
   mResultJSON.S['ServiceName']:=cServiceName;
   mResultJSON.I['HTTPStatus']:=StrToInt(mWinHTTP.status);
   mResultJSON.S['InputJSON']:='#'+aJSON.AsString+'#';
   if mWinHTTP.status='200' then begin
     Result:=TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
     mResultJSON.S['Status']:='OK';
   end else begin
     Result:=TJSONSuperObject.create;
     Result.S['ID']:='';
     Result.S['status']:= 'error';
     Result.S['statusMessage']:= mWinHTTP.status;
     mResultJSON.S['Status']:='Error1';
   end;
   API_Result(mResultJSON);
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
   API_Result(mResultJSON);
  end;
end;


function API_GET_Picture(AURL:string): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mRequest, mLogin: string;
begin
  try
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', AURL);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization','Basic '+cAuthorization);
    mWinHTTP.Send('');
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    Result:= TJSONSuperObject.Create;
    Result.S['Except']:= 'Funkce API_GET - nastala neočekávaná chyba: '+ExceptionMessage;
  end;
end;


function ConvertToText(aUnicodeBytes: TBytes): String;
var
  mUnicodeBites: TBytes;
begin
  mUnicodeBites := TEncoding.Convert(aUnicodeBytes,Encoding_cpUTF_8,Encoding_cpUTF_16);
  Result := TEncoding.Unicode.GetString(mUnicodeBites);
end;


function ConvertUTF8toString(aString: String): String;
var
  mUnicodeBites: TBytes;
begin
  mUnicodeBites := TEncoding.UTF8.GetBytes(aString);
  mUnicodeBites := TEncoding.Convert(mUnicodeBites,Encoding_cpUTF_8,Encoding_cpUTF_16);
  Result := TEncoding.Unicode.GetString(mUnicodeBites);
end;


begin
end.