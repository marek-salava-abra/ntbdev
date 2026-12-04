
function scrSendMail(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT X_freeforreservation FROM DefRollData WHERE %s=''%s'' and Hidden=''N'' and clsid=''EYHRBJKRUG0OP1YIJR13SQIPNW''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;



function scrGetStoreCard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetHeader_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT RO.ID FROM Receivedorders RO left join receivedorders2 ro2 on ro2.parent_id=ro.id  WHERE %s like ''%s'' and RO.docqueue_ID=''B200000101''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;
function scrGetRows2_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : TStringList;
const
  cSQL = 'SELECT ro2.ID FROM ReceivedOrders2 ro2 left join storecards sc on ro2.storecard_id=sc.id WHERE %s like ''%s'' and sc.StorecardCategory_ID=''K100000101''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList;
  finally
    mList.Free;
  end;
end;

function scrGetCount_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : Integer;
const
  cSQL = 'SELECT count(io2.ID) FROM issuedorders2 io2 join storecards sc on io2.storecard_id=sc.id WHERE %s like ''%s'' and sc.StorecardCategory_ID=''K100000101''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := StrToInt(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetSuma(AOS : TNxCustomObjectSpace; AValue : string) : Extended;
const
  cSQL = 'SELECT sum(TAmount) FROM cashreceived2 where busorder_ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetSumaOP(AOS : TNxCustomObjectSpace; AValue : string) : Extended;
const
  cSQL = 'SELECT sum(ro2.TAmount) FROM receivedorders ro left join receivedorders2 ro2 on ro2.parent_id=ro.id where ro.docqueue_id=''B200000101'' and ro2.busorder_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetSuma2(AOS : TNxCustomObjectSpace; AValue : string) : Extended;
const
  cSQL = 'SELECT sum(TAmount) FROM BankStatements2 where busorder_ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function scrEmailPayment(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000012 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.