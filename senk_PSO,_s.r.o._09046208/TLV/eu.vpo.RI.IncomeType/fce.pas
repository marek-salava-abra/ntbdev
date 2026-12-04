function scrGetActivityCode(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT X_cesta FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetIncomeType_ID_SOD(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT X_income_SOD FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetIncomeType_ID_KS(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT X_income_KS FROM Defrolldata WHERE x_kodklaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.