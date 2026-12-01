Function ImportImage(var AOS:TNxCustomObjectSpace;var aPLMPic_ID:String):string;
var
 mBO, mPictureBO:TNxCustomBusinessObject;
 mJSONArray:TJSONSuperObjectArray;
 mJSON, mJSON2:TJSONSuperObject;
 mURL:string;
begin
  mBO:=aos.CreateObject(Class_PLMPicture);
  mBO.Load(aPLMPic_ID,nil);
  //NxShowSimpleMessage(mbo.GetFieldValueAsString('Picture_ID'),nil);
  if NxIsEmptyOID(mbo.GetFieldValueAsString('Picture_ID')) or (mbo.GetFieldValueAsString('Picture_ID')='__________') then begin
   try
    mJSON2:=TJSONSuperObject.Create;
    mJSON2:=API_GET('http://api.abra-cz.prod.ad.lipoelastic.com:82/Lipoelastic/plmpictures?where=name eq '+QuotedStr(mbo.GetFieldValueAsString('Name'))+'&select=picture_id');
    mJSONArray:=mJSON2.AsArray;
    //NxShowSimpleMessage('pic_id: '+mJSONArray.O[0].S['picture_id']+#13#10+mJSON2.AsString,nil);
    mJSON:=TJSONSuperObject.Create;
    mJSON:=API_GET_Picture('http://api.abra-cz.prod.ad.lipoelastic.com:82/Lipoelastic/script/webapi/lib/picture/'+mJSONArray.O[0].S['picture_id']);
    mbo.SetFieldValueAsBytes('Picture_ID.BlobData', savePictureData(encodePictureToFile(mJSON.S['base64Data'], mJSON.S['type'])));
    mbo.save;
   except
     NxShowSimpleMessage(ExceptionMessage,nil);
   end;
  end;
  mbo.free;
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
    mWinHTTP.SetRequestHeader('Authorization','Basic '+'YWJyYV9za19zeW5jOjVuRkJBV20ySW9zaw');
    mWinHTTP.Send();
    Result:=TJSONSuperObject.ParseString(ConvertToText(mWinHTTP.Responsebody), True);
  except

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
    mWinHTTP.SetRequestHeader('Authorization','Basic '+'YWJyYV9za19zeW5jOjVuRkJBV20ySW9zaw');
    mWinHTTP.Send('');
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    Result:= TJSONSuperObject.Create;
    Result.S['Except']:= 'Funkce API_GET - nastala neočekávaná chyba: '+ExceptionMessage;
  end;
end;

function encodePictureToFile(aData: String; aType: String): String;
var
  mStream: TMemoryStream;
begin
  mStream := TMemoryStream.Create;
  try
    mStream.SetBytes(DecodeBase64(aData));
    NxCreateTempFile(Result);
    DeleteFile(Result);
    Result := Result + '.' + aType;
    OutputDebugString(Result);
    mStream.SaveToFile(Result);
  finally
    mStream.Free;
  end;
end;

function savePictureData(aFileName: String): TBytes;
var
  mPicture: TPicture;
  mStream: TMemoryStream;
begin
  mStream := TMemoryStream.Create;
  mPicture := TPicture.Create;
  try
    mPicture.LoadFromFile(aFileName);
    mPicture.SaveMultiFormatToStream(mStream);
    Result := mStream.GetBytes;
    DeleteFile(aFileName);
  finally
    mPicture.Free;
    mStream.Free;
  end;
end;


begin
end.