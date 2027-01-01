uses
  'REST_SkladTerm.U_Func',
  'REST_SkladTerm.U_TemporaryStorage',
  'REST_SkladTerm_Customer.U_Requests';

procedure post(AContext: TNxContext; AHeaders, APath, AArguments: TStringList; ABody: String; AResponse: TStringList);
var
  mOS: TNxCustomObjectSpace;
begin
  mOS := AContext.GetObjectSpace;

  if not processSpecialPostRequests(AContext, AHeaders, APath, ABody, AResponse) then
  begin
    // standardni zpracovani
    //podle toho zavolam funkci, ktera pozadavek zpracuje
    {case slPath.Strings[0] of
      'temporaryStorage': post_TemporaryStorage(Self, ARequest, AResponse, slPath);
      else} SetPlainResponse(AResponse, Format(getString('error_path_not_found'), [APath.Text]), HTTP_SC_BadRequest);
    //end;
  end;
end;

begin
end.