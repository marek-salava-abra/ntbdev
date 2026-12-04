

function GetFirm_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE OrgIdentNumber=''%s'' and Hidden=''N'' and firm_id is null';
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

function GetFirmEmail_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT F.ID FROM Firms F left join Addresses a on a.id=f.residenceAddress_id WHERE A.Email=''%s'' and F.Hidden=''N'' and f.firm_id is null';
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

function GetFirm2_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE X_VPOFirm_ID=''%s'' and Hidden=''N'' and firm_id is null';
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

function GetIncomeType_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM IncomeTypes WHERE Code=''%s'' and Hidden=''N''';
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

function scrFirmCustom_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string;AFieldName2 : string; AValue2 : string;AFieldName3 : string; AValue3 : string) : string;
const
  cSQL = 'SELECT f.ID FROM Firms f left join addresses a on a.id=f.residenceaddress_id WHERE ((%s = ''%s'' and %s = ''%s'') and (%s = ''%s'')) and f.Hidden=''N'' and f.firm_id is null ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue, AFieldName2, AValue2, AFieldName3, AValue3]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetVatRate_ID(var AOS : TNxCustomObjectSpace; var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM VatRates WHERE tariff=%s and Hidden=''N''';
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

function GetPeriodID(AOS: TNxCustomObjectSpace; ADate: TDate): string;
var
  laPeriods: TStrings;
begin
  Result:='';
  laPeriods:=TStringList.Create;
  AOS.SQLSelect('Select P.ID from Periods P '+
                        'where '+FloatToStr(DateOf(ADate))+' between P.DateFrom$DATE and P.DateTo$DATE', laPeriods);
  if laPeriods.Count>0 then begin
    Result:=laPeriods.Strings(0);
  end;;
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