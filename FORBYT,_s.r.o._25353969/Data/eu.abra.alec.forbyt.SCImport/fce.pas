uses 'eu.abra.mavy.libs.common';

procedure UpdatePrices_v2(AStoreCardID: string; APrice, AUnitRate: Extended; APriceID, AQUnit, APriceListID : string; AOS: TNxCustomObjectSpace);
var
  mStorePrice, mPriceRow: TNxCustomBusinessObject;
  mCol: TNxCustomBusinessMonikerCollection;
  mPriceRowID, mStorePriceID, mSQL: string;
  i: integer;
begin
  try
    mStorePrice := AOS.CreateObject(Class_StorePrice);
    if (not NxIsEmptyOID(AStoreCardID)) then begin
      mSQL := 'SELECT FIRST 1 SP.ID FROM StorePrices SP LEFT JOIN PriceListValidities PV ON SP.PriceListValidity_ID = PV.ID '+
              'WHERE SP.PriceList_ID = ''%s'' and SP.StoreCard_ID = ''%s'' and SP.DeletedFromPriceList = ''N'' ORDER BY PV.ValidFromDate$DATE DESC';
      mStorePriceID := SQLSingleSelect(AOS, Format(mSQL, [APriceListID, AStoreCardID]));

      if (not NxIsEmptyOID(mStorePriceID)) then begin
        mStorePrice.Load(mStorePriceID, nil);
      end else begin
        mStorePrice.New;
        mStorePrice.Prefill;
        mStorePrice.SetFieldValueAsString('PriceList_ID', APriceListID);
        mStorePrice.SetFieldValueAsString('StoreCard_ID', AStoreCardID);
      end;
      mCol := mStorePrice.GetLoadedCollectionMonikerForFieldCode(mStorePrice.GetFieldCode('PriceRows'));
      mPriceRowID := '';
      // zkusíme najít existující řádek ceny podle definice a jednotky
      for i := 0 to mCol.Count - 1 do begin
        mPriceRow := mCol.BusinessObject(i);
        if (mPriceRow.GetFieldValueAsString('Price_ID') = APriceID) and (mPriceRow.GetFieldValueAsString('QUnit') = AQUnit) then begin
          mPriceRow.SetFieldValueAsFloat('Amount', APrice);
          mPriceRowID := mPriceRow.OID;
        end;
      end;
      // pokud není, založíme nový
      if NxIsEmptyOID(mPriceRowID) then begin
        mPriceRow := mCol.AddNewObject;
        mPriceRow.Prefill;
        mPriceRow.SetFieldValueAsString('Price_ID', APriceID);
        mPriceRow.SetFieldValueAsFloat('Amount', APrice);
        mPriceRow.SetFieldValueAsFloat('UnitRate', AUnitRate);
        mPriceRow.SetFieldValueAsString('QUnit', AQUnit);
      end;
      mStorePrice.Save;
    end;
  finally
    mStorePrice.Free;
  end;
end;



function GenIntEAN_v2(ABO : TNxCustomBusinessObject; APrefix : String) : string;
var
  mContext: TNxContext;
  mList: TStrings;
  mSQLSelect : string;
  mEAN : string;
  mEANPrefix : string;
  mNumEAN : Longint;
  mEANLen : integer;
const
  cSQL =  'select max(cast(ib_string_left(ean, 12) as varchar(12)) ) from StoreUnits where ean like ''%s______'' ';
begin
  Result := '';
    mSQLSelect := Format(cSQL, [APrefix]);
    mList := TStringList.Create;
    try
      mContext := NxCreateContext_1(ABO);
      try
        mContext.SQLSelect(mSQLSelect, mList);
      finally
        mContext.Free;
      end;
      if (mList.Count > 0) then begin
        mEAN := mList.Strings[0];
        if mEAN='""' then mEAN:='2220000000000';
        //ShowMessage(mEAN);
        mEAN := Trim(mEAN);
        mEANPrefix := NxLeft(mEAN, 6);
        mEANLen := Length(mEAN);
        mEAN := NxRight(mEAN, mEANLen - 6);
        mNumEAN := StrToInt(mEAN);
        mNumEAN := mNumEAN + 1;
        mEAN := IntToStr(mNumEAN);
        mEAN := NxPadL(mEAN, mEANLen - 6, '0');
        mEAN := mEANPrefix + mEAN;
        NxCorrectEAN13(mEAN);
        Result := mEAN;
        end;
    finally
      mList.Free;
    end;
end;


function GetLatestEAN (AOS:TNxCustomObjectSpace; APrefix:string; ALen:integer;):string;
var
 mList:TStringList;
 mNumPart, mEAN:string;
 i: integer;
begin
  mList:=TStringList.Create;
  //mOS.SQLSelect('SELECT DISTINCT LEFT(RIGHT(SU.EAN,6), 5) FROM StoreUnits SU WHERE SU.EAN LIKE ''8591034______'' ORDER BY EAN', mEANList);
  AOS.SQLSelect(format('SELECT DISTINCT LEFT(RIGHT(SU.EAN,6), 5) FROM StoreEANs SU WHERE SU.EAN LIKE ''%s'' ORDER BY SU.EAN ASC',[APrefix+NxReplicate('_', ALen-Length(APrefix))]),mList);
  if mList.Count>0 then begin
    for i:=0 to mList.Count-1 do begin
      if StrToInt(mList[i]) + 1 <> StrToInt(mList[i+1]) then begin
        //mNumPart:=AnsiRightStr(NxReplicate('0',ALen-Length(APrefix)) + IntToStr(trunc(NxIBStrToFloat(AnsiRightStr(mList[i],ALen-Length(APrefix))))+1),ALen-Length(APrefix));
        mNumPart:= NxPadL(FloatToStr(NxIBStrToFloat(mList[i]) +1), (ALen - 1) - Length(APrefix), '0');
        mEAN:= APrefix+mNumPart;
        NxCorrectEAN13(mEAN);
        Result:= mEAN;
        //NxShowSimpleMessage('Prefix: '+Aprefix+' Num: '+mNumPart+' EAN: '+ mEAN, nil);
        exit;
      end;
    end;
  end;
end;


function FindDelimiter(mLine: string) : string;
Var
  i: integer;
begin
  Result:= '';
  for i:=1 to Length(mLine) do begin
    if mLine[i] in [',',';','.'] then begin
      Result:= VarToStr(mLine[i]);
      break;
    end
    else i:= i+1;
  end;
end;

var
  gProgressForm : TForm;


procedure ProgressInit(ASite : TSiteForm; ACaption : string; AMaxValue : Integer);
begin
  gProgressForm:= TForm.Create(ASite);
  gProgressForm.BorderStyle:= bsToolWindow;
  gProgressForm.Position:= poScreenCenter;
  gProgressForm.ClientWidth:= 220;
  gProgressForm.ClientHeight:= 25;
  gProgressForm.Caption := ACaption;

  with TProgressBar.Create(gProgressForm) do
  begin
    Parent:= gProgressForm;
    Left:= 2;
    Top:= gProgressForm.ClientHeight - Height - 2;
    Width:= gProgressForm.ClientWidth - 4;
    Name:= 'prgBar';
    Max := AMaxValue
  end;

  gProgressForm.Show();
  Application.ProcessMessages();
end;

procedure ProgressDispose;
begin
  gProgressForm.Close();
end;

procedure ProgressSetMax(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Max:= aValue;
end;

procedure ProgressSetPos(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Position:= aValue + 1;
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Repaint;

  gProgressForm.Refresh();
  gProgressForm.BringToFront();

  Application.ProcessMessages();
end;

function FrmTeplomer(aParentForm: TForm): TForm;
var Frm: TForm;
begin
  Frm:= TForm.Create(aParentForm);
  Frm.BorderStyle:= bsDialog;
  Frm.Position:= poScreenCenter;
  Frm.ClientWidth:= 150;
  Frm.ClientHeight:= 30;
  with TProgressBar.Create(Frm) do
  begin
    Parent:= Frm;
    Left:= 2;
    Top:= Frm.ClientHeight - Height - 2;
    Width:= Frm.ClientWidth - 4;
    Name:= 'prgBar'
  end;
  Result:= Frm;
end;

function getStoreCard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE %s = ''%s'' and Hidden=''N''';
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

function scrGetStoreMenu_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE %s = ''%s'' and Hidden=''N''';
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

function scrGet_ID(AOS : TNxCustomObjectSpace; ATableName : string; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM %s WHERE %s = ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ATableName, AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

{
function scrGetCountry_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Country WHERE %s = ''%s'' and Hidden=''N''';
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
}

{
function scrGetStoreEANs(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT EAN FROM StoreEANs WHERE %s = ''%s''';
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



{function SQLSingleSelect(AOS: TNxCustomObjectSpace; ASQL: string): string;
var
  mIDs: TStringList;
begin
  Result := '';

  if Assigned(AOS) and (ASQL <> '') then
  begin
    mIDs := TStringList.Create;
    try
      SQLMultiSelect(AOS, ASQL, mIDs);
      if mIDs.Count > 0 then
        Result := NxSearchReplace(mIDs.Strings[0], '"', '', [srAll]);
    finally
      mIDs.Free;
    end;
  end;
end;  }
{
procedure SQLMultiSelect(AOS: TNxCustomObjectSpace; ASQL: string; AIDs: TStringList);
begin
  try
    if Assigned(AIDs) and Assigned(AOS) and (ASQL <> '') then
      AOS.SQLSelect(ASQL, AIDs);
  except
    //WriteErrorLog(ALog, ALogPrefix, 'DB', 'Nepodarilo se nacíst data z databáze.' + #13#10 + ExceptionMessage);
    //ALog.Add(ExceptionMessage);
  end;
end;
  }

begin
end.