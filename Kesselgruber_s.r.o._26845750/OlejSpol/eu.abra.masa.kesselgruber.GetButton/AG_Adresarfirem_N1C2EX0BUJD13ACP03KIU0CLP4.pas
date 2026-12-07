procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actGetButton';
  mAction.Caption := '## GET ##';
  mAction.Hint := 'Provede GET';
  mAction.Category := 'tabList';
  mAction.OnExecute := @GetButton;
end;

Procedure GetButton(sender:TComponent);
var
 mWinHTTP:Variant;
 mJSON:TJSONSuperObject;
 mSite:TSiteForm;
 mURL:string;
begin
 mURL:='https://jsonplaceholder.typicode.com/posts/3';
 mSite:=TComponent(sender).Site;
  try
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', mURL);
    mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
    mWinHTTP.Send();
    mJSON:=TJSONSuperObject.ParseString(ConvertToText(mWinHTTP.Responsebody), True);
    NxShowSimpleMessage(mJSON.AsString,mSite);
  except
    NxShowSimpleMessage('error',mSite)
  end;
end;

function ConvertToText(aUnicodeBytes: TBytes): String;
var
  mUnicodeBites: TBytes;
begin
  mUnicodeBites := TEncoding.Convert(aUnicodeBytes,Encoding_cpUTF_8,Encoding_cpUTF_16);
  Result := TEncoding.Unicode.GetString(mUnicodeBites);
end;

begin
end.