uses 'NxApiLib.lib';

function GetToken(AOS: TNxCustomObjectSpace):string;
var
  mWinHTTP: Variant;
  reg: TJSONSuperObject;
  stream: TMemoryStream;
begin
    try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open('POST', 'https://gate.gopay.cz/api/oauth2/token');      //   NxShowSimpleMessage(mTyp + ' - ' +mUrl +mHead +mid + mRequest, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic MTQ1ODc4NTIwNzo0Ym1Ra2Y0VQ==');
              //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //');
              mWinHTTP.SetRequestHeader('Accept', 'application/json');
              mWinHTTP.SetRequestHeader('Accept-Encoding', 'gzip, deflate, br');
              mWinHTTP.SetRequestHeader('Connection', 'keep-alive');

              mWinHTTP.Send('{}');

                   reg:=TJSONSuperObject.Create;
                       reg:=TJSONSuperObject.ParseString(TEncoding.UTF8.GetString(stream.GetBytes),true); // ABRA nekonvertuje z UTF-8 !
                        Result:= reg.S['access_token'];
         end;
    finally
    end;

end;

 {
 "token_type":"bearer",
"access_token":"AAAnu3YnAHRk298EsmyttFQMcbCcvmwTKK5hrJx2aGG8ZnFyBJhAvFWNmbWVSD7p",
 "expires_in":1800,
 "refresh_token": "ObrapXqkh3SaWifBQ4PS0kYRIbXGqUDr4t6PECZFE0lFox5uXtWNb/QzeDrk8wsWDVOn+vvCAPCPAnr+B8aon+JpW5hPVwlNj71eupst+k8="
}

{
function Login(OS:TNxCustomObjectSpace; pcUserEmail, pcUserPassword: string):string;
var
  Queue_ID, Typ, url, headers, SQL, AUTH_TOKEN, str: String;
  reg: TJSONSuperObject;
  stream: TMemoryStream;
begin
  Result:= '';

  reg:=TJSONSuperObject.Create;
  stream:= TMemoryStream.Create;
  try
    try
      url:='https://gate.gopay.cz/api/oauth2/token';
      reg.S('email'):= pcUserEmail;
      reg.S('password'):= pcUserPassword;

      reg.SaveToStream(stream);
      headers:= cAgentHeader+cScriptVersion;

      str:=HTTPReadOLE(url,stream,true,headers,'');
      if str='' then begin
        reg:=TJSONSuperObject.ParseString(TEncoding.UTF8.GetString(stream.GetBytes),true); // ABRA nekonvertuje z UTF-8 !
        Result:= reg.O['data'].S['access_token'];
      end;
    except
    end;
  finally
    reg.Free;
    stream.Free;
  end;
end;

function DownloadDocs(OS:TNxCustomObjectSpace; logs: TStrings):Boolean;
var
  Queue_ID, Typ, url, headers, lcFP_Name, lcError
  , SQL, AUTH_TOKEN, Def_Predkontace
  , Def_Firm_ID, Def_Division_ID, Def_DQ_ID, Document_ID, Def_Doc_DQ_ID, Def_Doc_DC_ID, str
  , lcDRCDocQueue_ID, lcDRCVATRate_ID, lcLogDir, lcUserEmail, lcUserPassword, AUTH_TOKEN_V2: String;
  digitoo, digitooRow, ret, row, laLogDirs: TStringList;
  obj: TNxCustomBusinessObject;
  reg, confirm: TJSONSuperObject;
  registers: TJSONSuperObjectArray;
  stream: TMemoryStream;
  i, k: Integer;
  lbImportAllAttachments, lbDoNotUpdateFirms, lbImportDates: boolean;
begin
  Result:=true;


      if (lcUserEmail<>'') and (lcUserPassword<>'') then begin
        AUTH_TOKEN_V2:= Login(OS, lcUserEmail, lcUserPassword);
      end;

      if (lbImportAllAttachments or lbImportDates) and (AUTH_TOKEN_V2='') then begin
        logs.Add('Je nastaveno stahování všech příloh dokladů z Digitoo nebo časových razítek, ale nepodařilo se přihlásit.'
                 +#13#10+'Zkontrolujte přihlašovací údaje do Digitoo.'+#13#10);
        continue;
      end;


      if AUTH_TOKEN='' then begin
        Result:=false;
        logs.Add('Vyplňte autorizační token v agendě DigiToo. Konec');
        logs.Add('- - - - - - -');
        continue;
      end;

      reg.SaveToStream(stream);
      headers:='Authorization:Bearer '+AUTH_TOKEN;
      headers:= headers+#13#10+cAgentHeader+cScriptVersion;
      str:= HTTPReadOLE(url,stream,false,headers,'');
      if str<>'' then begin
        Result:=false;
        logs.Add(str+'. Konec');
        logs.Add('- - - - - - -');
        continue;
      end
      else begin
        reg.Free;
        reg:=TJSONSuperObject.ParseString(TEncoding.UTF8.GetString(stream.GetBytes),true); // ABRA nekonvertuje z UTF-8 !

        if reg.A['data'].length=0 then begin
          Result:=false;
          logs.Add('Nic se nestáhlo. Konec');
          logs.Add('- - - - - - -');
          continue;
        end;



    end;
    logs.Add('Konec');
end;  }

begin
end.
