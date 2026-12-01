var
  gProgressForm : TForm;


procedure ProgressInit(ASite : TSiteForm; ACaption : string; AMaxValue : Integer);
begin
  gProgressForm:= TForm.Create(ASite);
  gProgressForm.BorderStyle:= bsToolWindow;
  gProgressForm.Position:= poScreenCenter;
  gProgressForm.ClientWidth:= 220;
  gProgressForm.ClientHeight:= 25;
  gProgressForm.Caption := ACaption;

  with TProgressBar.Create(gProgressForm) do
  begin
    Parent:= gProgressForm;
    Left:= 2;
    Top:= gProgressForm.ClientHeight - Height - 2;
    Width:= gProgressForm.ClientWidth - 4;
    Name:= 'prgBar';
    Max := AMaxValue
  end;

  gProgressForm.Show();
  Application.ProcessMessages();
end;

procedure ProgressDispose;
begin
  gProgressForm.Close();
end;

procedure ProgressSetMax(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Max:= aValue;
end;

procedure ProgressSetPos(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Position:= aValue + 1;
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Repaint;

  gProgressForm.Refresh();
  gProgressForm.BringToFront();

  Application.ProcessMessages();
end;

function FrmTeplomer(aParentForm: TForm): TForm;
var Frm: TForm;
begin
  Frm:= TForm.Create(aParentForm);
  Frm.BorderStyle:= bsDialog;
  Frm.Position:= poScreenCenter;
  Frm.ClientWidth:= 150;
  Frm.ClientHeight:= 30;
  with TProgressBar.Create(Frm) do
  begin
    Parent:= Frm;
    Left:= 2;
    Top:= Frm.ClientHeight - Height - 2;
    Width:= Frm.ClientWidth - 4;
    Name:= 'prgBar'
  end;
  Result:= Frm;
end;

function CdTokenEx(var AStr: string; const ASeparators: string): string;
var
  i: Integer;
begin
  i := NxCharPos(ASeparators, AStr);
  if i > 0 then begin
    Result := Copy(AStr, 1, i-1);
    Delete(AStr, 1, i-1);
    Delete(AStr, 1, Length(ASeparators));
  end
  else
  begin
    Result := AStr;
    AStr := '';
  end;
  Result := NxTrim(Result, '"');
  Result := NxTrim(Result, '''');
end;

Function ImportImage(var AOS:TNxCustomObjectSpace; var aID:String):string;
var
 mBO:TNxCustomBusinessObject;
 mJSON:TJSONSuperObject;
 mURL:string;
begin
  mJSON:=TJSONSuperObject.Create;
  mJSON:=API_GET_Picture('http://api.abra-cz.prod.ad.lipoelastic.com:82/Lipoelastic/script/webapi/lib/picture/'+aID);
  //NxShowSimpleMessage(mJSON.AsString,nil);
  try
   mBO:=aos.CreateObject(Class_PLMPicture);
   mBO.New;
   mbo.Prefill;
   mbo.SetFieldValueAsString('Name',mJSON.S['name']);
   mbo.SetFieldValueAsBytes('Picture_ID.BlobData', savePictureData(encodePictureToFile(mJSON.S['base64Data'], mJSON.S['type'])));
   mbo.save;
   Result:=mbo.OID;
   mbo.free;
  except
   NxShowSimpleMessage(ExceptionMessage,nil);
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