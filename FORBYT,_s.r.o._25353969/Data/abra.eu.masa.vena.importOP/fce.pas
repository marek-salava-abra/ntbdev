{
  Funkce pro dohledání skladové karty
}
function scrGetStoreCard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  Result:='';
  mList := TStringList.create;
  try
    NxScriptingLog.WriteEventFmt(logDebug, cSQL, [AFieldName, AValue]);
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

{
  Funkce pro dohledání Firmy
}
function scrGetOrder_ID(AOS : TNxCustomObjectSpace; AFieldname : string; AFieldName2 : string) : string;
const
  cSQL = 'SELECT ID FROM Receivedorders WHERE ExternalNumber=''%s'' and X_order_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create();
  mlist.Clear;
  Result:='';
  Try

    AOS.SQLSelect(Format(cSQL, [AFieldName, AFieldName2]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function GetFirm_ID(AOS : TNxCustomObjectSpace; AFieldname : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE %s like ''%s'' and hidden=''N'' and firm_id is null';
var
  mList : TStringList;
begin
  Result:='';
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;
{
  Funkce pro dohledání střediska
}
function scrGetDivision_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Divisions WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  Result:='';
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetPT_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM PaymentTypes WHERE code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  Result:='';
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetTT_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM TransportationTypes WHERE code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  Result:='';
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;



begin
end.