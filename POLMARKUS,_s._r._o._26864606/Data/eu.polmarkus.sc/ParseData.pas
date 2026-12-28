const
  cRowDescription2 = ['Nazwa','NIP','WALUTA','Kodpocztowy','Miejscowosc','Ulica','Miejscedostawy','Telefon','Email'];
  cSeparator2 = ';';
  errStoreCardNotFound2 = 'Skladová karta s kodem %s nenalezena.';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseData(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescription2) - 1 do begin
      mPos := AnsiPos(cSeparator2, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription2[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;

function GetMenu_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE Text=''%s''  and parent_id is null ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetMenu2_ID(AOS : TNxCustomObjectSpace; aCode, aParent_ID : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE Text=''%s''  and parent_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode, aParent_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetMenu3_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE X_Hurt_PL=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetCurrency_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Currencies WHERE Code=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSMIL_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID, aMenuItem_ID : string) : string;
const
  cSQL = 'SELECT ID FROM storecardmENUITEMLINKS WHERE StoreCard_ID=''%s'' and StoreMenuItem_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aMenuItem_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;


function GetStoreCard3_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT sc.id FROM Suppliers sp left join storecards sc on sc.id=sp.storecard_id WHERE sp.ExternalNumber=''%s'' and sp.Firm_ID=''2VA0000101'' and sc.hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT sc.id FROM StoreCards SC WHERE sc.Code=''%s'' and sc.hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetStoreCard2_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT sc.id FROM Suppliers sp left join storecards sc on sc.id=sp.storecard_id WHERE sc.code=''%s'' and sp.ExternalNumber='''' and sp.Firm_ID=''2VA0000101'' and sc.hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSupplier_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT sp.id FROM Suppliers sp left join storecards sc on sc.id=sp.storecard_id WHERE sc.code=''%s'' and sp.ExternalNumber='''' and sp.Firm_ID=''2VA0000101'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetOrCreateMenu1(AOS:TNxCustomObjectSpace; aText:string):string;
var
 mBO:TNxCustomBusinessObject;
 mMenu_ID:string;
begin
   Result:='';
   mMenu_ID:=GetMenu_ID(AOS,aText);
   if (NxIsEmptyOID(mMenu_ID)) then begin
       mBO:=AOS.CreateObject(Class_StoreMenuItem);
       mbo.New;
       mBO.SetFieldValueAsString('Text',aText);
       mBo.save;
       Result:=mbo.OID;
       mbo.Free;
   end else begin
     Result:=mMenu_ID
   end;
end;

function GetOrCreateMenu23(AOS:TNxCustomObjectSpace; aText,aParent_ID:string):string;
var
 mBO:TNxCustomBusinessObject;
 mMenu_ID:string;
begin
   Result:='';
   mMenu_ID:=GetMenu2_ID(AOS,aText,aParent_ID);
   if (NxIsEmptyOID(mMenu_ID)) then begin
       mBO:=AOS.CreateObject(Class_StoreMenuItem);
       mbo.New;
       mBO.SetFieldValueAsString('Text',aText);
       mBO.SetFieldValueAsString('Parent_ID',aParent_ID);
       mBo.save;
       Result:=mbo.OID;
       mbo.Free;
   end else begin
     Result:=mMenu_ID
   end;
end;

function GetOrCreateMenu4(AOS:TNxCustomObjectSpace; aText,aParent_ID, aCode:string):string;
var
 mBO:TNxCustomBusinessObject;
 mMenu_ID:string;
begin
   Result:='';
   mMenu_ID:=GetMenu2_ID(AOS,aText,aParent_ID);
   if (NxIsEmptyOID(mMenu_ID)) then begin
       mBO:=AOS.CreateObject(Class_StoreMenuItem);
       mbo.New;
       mBO.SetFieldValueAsString('Text',aText);
       mBO.SetFieldValueAsString('Parent_ID',aParent_ID);
       mBO.SetFieldValueAsString('X_Hurt_PL',aCode);
       mBo.save;
       Result:=mbo.OID;
       mbo.Free;
   end else begin
     Result:=mMenu_ID
   end;
end;

function GetCountry_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Countries WHERE Code=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetFirm_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE orgidentnumber=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;
function GetFirmDIC_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE VATidentnumber=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

begin
end.
begin
end.