
procedure InFilter_Hook(Self: TNxBusinessRoll; AParams: TNxParameters; ARowCookie: integer; var AResult: Boolean);
var mPropertyID: String;
begin
  if GlobParams.ParamExist('ParProperty_ID') then
    mPropertyID := GlobParams.ParamByName('ParProperty_ID').AsString;
  if (mPropertyID <> '') and (mPropertyID<>'0000000000') then
    AResult := Self.Package.GetMoniker(ARowCookie).BusinessObject.GetFieldValueAsString('X_PROPERTY_ID')=mPropertyID
  else
    AResult := true;
end;

begin
end.