
{POST_RefreshPrice}

procedure POST_RefreshPrice(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mHeaders: TStringList;
  i: Integer;
begin
  mHeaders := TStringList.Create;
  try
    ARequest.GetHeaders(mHeaders);
    for i := 0 to mHeaders.Count - 1 do
      AResponse.Body := AResponse.Body + ' ' + mHeaders[i];
    AResponse.Body := AResponse.Body + ' ' + ARequest.Path;
    AResponse.SetHeader('Content-Type','text/html');
    AResponse.Status := 200;
  finally
    mHeaders.Free;
  end;
end;

begin
end.