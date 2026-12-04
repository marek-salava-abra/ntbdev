

function GetFirm_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE OrgIdentNumber=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetExpenseType_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT X_ExpenseType FROM defrolldata WHERE X_KodKlaes=''%s'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetBusOrder_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE Code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetStoreCardCategory_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCardCategories WHERE Code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetStoreCard_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE X_RailCode=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;




begin
end.