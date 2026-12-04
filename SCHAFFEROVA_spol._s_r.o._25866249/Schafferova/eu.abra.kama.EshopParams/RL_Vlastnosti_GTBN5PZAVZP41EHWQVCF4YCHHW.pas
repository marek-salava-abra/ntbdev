//Zde odkomentovat v případě, že klient má svázaný parametr s typem karty

procedure InFilter_Hook(Self: TNxBusinessRoll; AParams: TNxParameters; ARowCookie: integer; var AResult: Boolean);
var mStorecardTypeID: String;
begin
  if GlobParams.ParamExist('ParStoreCardType_ID') then
    mStorecardTypeID := GlobParams.ParamByName('ParStoreCardType_ID').AsString;
  if (mStorecardTypeID <> '') and (mStorecardTypeID<>'0000000000') then
    AResult := Self.Package.GetMoniker(ARowCookie).BusinessObject.GetFieldValueAsString('X_StorecardType_ID')=mStorecardTypeID
  else
    AResult := true;
end;


begin
end.