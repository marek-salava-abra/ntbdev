function GetStoreCard_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM storecards where code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function GetOrderRow_ID(var BOS : TNxCustomObjectSpace;var aOBJ_ID : string) : string;
const
  cSQL = 'SELECT ID FROM issuedorders2 where ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [aOBJ_ID]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetOrder_ID(var BOS : TNxCustomObjectSpace;var aOrderRow_ID : string) : string;
const
  cSQL = 'SELECT distinct parent_ID FROM issuedorders2 where ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [aOrderRow_ID]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetDynSourceE (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Exports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function GetOPL_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM ReceivedOrders where ExternalNumber=''%s'' and DocQueue_ID=''E600000102''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetPRLCT_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreDocuments where Description=''%s'' and DocQueue_ID=''BFE0000101''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetSP_ID(var BOS : TNxCustomObjectSpace;var aStoreCard_ID, aPriceList_ID : string) : string;
const
  cSQL = 'SELECT ID FROM StorePrices where StoreCard_ID=''%s'' and PriceList_ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aPriceList_ID]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetCountry_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Countries where Code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


function GetStoreCardIDForID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM storecards where ID=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetStoreCardIDForIDS(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM storecards where X_OID_SIGNYS=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetSSC_ID(var BOS : TNxCustomObjectSpace;var aStoreCard_ID, aStore_ID : string) : string;
const
  cSQL = 'SELECT ID FROM StoreSubcards where StoreCard_ID=''%s'' and Store_ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aStore_ID]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


function GetVatRate_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM VatRates where Tariff=%s and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='02100X0000';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function SendInterlMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String) : TNxOID;
Var
  mMailBO:TNxCustomBusinessObject;
  mMAttachements, mMRecipients:TNxCustomBusinessMonikerCollection;
  mMAttachement,mMailRecipient:TNxCustomBusinessObject;
  i:integer;


begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1000000101');
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;

     if not(AAtachement='') then begin
      TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;
     mMailBO.Save;
     Result := mMailbo.oid;
     mMailBO.free;
  end;
end;


begin
end.