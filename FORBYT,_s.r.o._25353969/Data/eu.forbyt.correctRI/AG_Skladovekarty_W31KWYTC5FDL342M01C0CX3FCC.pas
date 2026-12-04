uses 'eu.forbyt.correctRI.progress';

const
  cRowDescription = ['trida','kod','nazev','menu','jednotka',
  'ean','typzbozi','vyskladneni','dph','cena','jednotka2'
];
  cRowDescription2 = ['ean','cena'
];
  cSeparator = ';';
  errStoreCardNotFound = 'Skladová karta s kodem %s nenalezena.';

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
   for i := 0 to  Length(cRowDescription) - 1 do begin
      mPos := AnsiPos(cSeparator, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;

function ParseData2(ARows : TStrings ) : TNxParameters;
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
      mPos := AnsiPos(cSeparator, mStr);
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

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'CSV';
  mAction.Hint := 'CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportCSV_OnExecute;
 {
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'CSV ceny';
  mAction.Hint := 'CSV pro ceny';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportCSVPrices;
  }
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl:= True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption:= 'CSV ceny VOC';
  mMAction.Items.Add('CSV ceny VOC');
  mMAction.Items.Add('CSV ceny MOC');
  mMAction.Category := 'tabList';
  mMAction.OnExecuteItem := @ImportCSVPrices;

end;

procedure ImportCSV_OnExecute (Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mStoreCardBO:TNxCustomBusinessObject;
 mFileList:TStringList;
 mOpenDlg:TOpenDialog;
 i:Integer;
begin
  mSite:=TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.create(nil);
  mOpenDlg.Options:=([ofAllowMultiSelect]);
  mOpenDlg.DefaultExt:='CSV';
  mos:=msite.CompanyObjectSpace;
  try
    if mOpenDlg.Execute then begin
      mFileList := Tstringlist.Create;

      mFileList.AddStrings (mOpenDlg.files);
      NxShowSimpleMessage('Duplicitní EANy nebudou znovu importovány', mSite);
      for i:=0 to mFileList.Count-1 do begin

           ImportCSVFile(mfilelist.Strings[i], mOS, mSite);
      end;
    end;
  finally
  end;

end;

procedure ImportCSVPrices (Sender:TComponent; Index: integer);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mStoreCardBO:TNxCustomBusinessObject;
 mFileList:TStringList;
 mOpenDlg:TOpenDialog;
 i:Integer;
begin
  mSite:=TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.create(nil);
  mOpenDlg.Options:=([ofAllowMultiSelect]);
  mOpenDlg.DefaultExt:='CSV';
  mos:=msite.CompanyObjectSpace;
  try
    if mOpenDlg.Execute then begin
      mFileList := Tstringlist.Create;

      mFileList.AddStrings (mOpenDlg.files);
      for i:=0 to mFileList.Count-1 do begin

           ImportCSVFileforPrices(mfilelist.Strings[i], mOS, mSite, Index);
      end;
    end;
  finally
  end;

end;

Procedure ImportCSVFileforPrices(var aFileName:String; var AOS:TNxCustomObjectSpace; var mSite:TSiteForm; Index:Integer);
var
 mStorePrice:TNxCustomBusinessObject;
 mFile:TStringList;
 mParams, mParRow : TNxParameters;
 mStoreCard_ID, mPriceList_ID, mPrice_ID:String;
 i,j:integer;
 mStorePrice_ID:String;
 mAmountWithoutVAT, mVATKoef: extended;
 mPriceRows:TNxCustomBusinessMonikerCollection;
begin
 mFile := TStringList.Create();
    try
      mFile.LoadFromFile(aFileName);
      if mFile.Count <=0 then
        RaiseException(format('Soubor %s má málo řádku', [aFileName]));
      //mHeader := mFile.Strings[0];
      //mFile.Delete(0);
      mParams := ParseData2(mFile);
      try
      if Index = 0 then begin       //VOC
        mPriceList_ID:= '7E00000102';
        mPrice_ID:= '1000000101';
        mVATKoef:= 1;
      end;
      if Index = 1 then begin      //MOC
        mPriceList_ID:= '6K00000101';
        mPrice_ID:= '1000000101';
        mVATKoef:= 1.21;
      end;
      ProgressInit(mSite, 'Import csv...', mFile.count);
       for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        mStoreCard_ID:=GetStoreCard_ID(AOS,mParRow.ParamByName('ean').AsString);
        mStorePrice_ID:=GetStorePrice_ID(AOS,mStoreCard_ID, mPriceList_ID);
        if not(NxIsBlank(mStorePrice_ID)) then begin
          mStorePrice:=aos.CreateObject(Class_StorePrice);
          mstoreprice.load(mStorePrice_ID,nil);
          mPriceRows:=mStorePrice.GetLoadedCollectionMonikerForFieldCode(mStorePrice.GetFieldCode('PriceRows'));
          for j:=0 to mPriceRows.count-1 do begin
            mAmountWithoutVAT:= mParRow.ParamByName('cena').AsFloat / mVATKoef;
            if (mPriceRows.BusinessObject[j].GetFieldValueAsString('Price_ID')= mPrice_ID) then mPriceRows.BusinessObject[j].SetFieldValueAsFloat('Amount',mAmountWithoutVAT);
          end;
          mStorePrice.save;
        end;
        ProgressSetPos(i+1);
         end;
      ProgressDispose();
      finally
      end;
   finally
   end;
end;

procedure ImportCSVFile(var aFileName:String; var AOS:TNxCustomObjectSpace; var mSite:TSiteForm);
var
 mStoreCardBO, mSToreUnit, mStorePrice, mStorepriceRow, mVATBO:TNxCustomBusinessObject;
 mFile:TstringList;
 mHeader, mStoreCard_ID:String;
 i, j:Integer;
 mParams, mParRow : TNxParameters;
 mUnits, mPriceRows, mVatCol:TNxCustomBusinessMonikerCollection;
begin
  mFile := TStringList.Create();
    try
      mFile.LoadFromFile(aFileName);
      if mFile.Count <=0 then
        RaiseException(format('Soubor %s má málo řádku', [aFileName]));
      //mHeader := mFile.Strings[0];
      //mFile.Delete(0);
      mParams := ParseData(mFile);
      try
      ProgressInit(mSite, 'Import csv...', mFile.count);
      //NxScriptingLog.WriteEvent(logDebug, 'Before for TNxParameters(mParams.GetOrCreateParam(dtList, ''rows'', pkInput)).Count');
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        mStoreCard_ID:=GetStoreCard_ID(AOS,mParRow.ParamByName('ean').AsString);
        if NxIsEmptyOID(mStoreCard_ID) or NxIsBlank(mParRow.ParamByName('ean').AsString) then begin
        mStoreCardBO:=AOS.CreateObject(Class_StoreCard);
        mStoreCardBO.New;
        mStorecardbo.Prefill;
        mStorecardbo.SetFieldValueAsString('Code',mParRow.ParamByName('kod').AsString);
        mStorecardbo.SetFieldValueAsString('Name',mParRow.ParamByName('nazev').AsString);
        mStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID',GetStoreMenu(AOS,mParRow.ParamByName('menu').AsString));
        mStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID','1001000000');
        mStoreCardBO.SetFieldValueAsString('VatRate_ID', '02100X0000');
        mStoreCardBO.SetFieldValueAsInteger('OutOfStockDelivery',1);
        mVatCol:=mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mStoreCardBO.GetFieldCode('VatRates'));
          mVATBO:=mVatCol.AddNewObject;
          mVATBO.SetFieldValueAsString('Country_ID','00000SK000');
          mVATBO.SetFieldValueAsString('VatRate_ID','3300000101');
        mUnits:=mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mStoreCardBO.GetFieldCode('StoreUnits'));
        mSToreUnit:=mUnits.BusinessObject[0];
        mSToreUnit.SetFieldValueAsString('EAN',mParRow.ParamByName('ean').AsString);
        mSToreUnit.SetFieldValueAsString('code',mParRow.ParamByName('jednotka').AsString);
        if not(NxIsBlank(mParRow.ParamByName('jednotka2').AsString)) then begin
          mSToreUnit:=mUnits.AddNewObject;
          mSToreUnit.SetFieldValueAsString('code',mParRow.ParamByName('jednotka2').AsString);

        end;
        mstorecardbo.save;
        mStoreCard_ID:=mStoreCardBO.OID;
        mStoreCardBO.Free;
        if mParRow.ParamByName('cena').AsFloat>0 then begin
        mStorePrice:=aos.CreateObject(Class_StorePrice);
       mstoreprice.New;
       mstoreprice.Prefill;
       mstoreprice.SetFieldValueAsString('PriceList_ID','7E00000102');
       mstoreprice.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
       mPriceRows:=mStorePrice.GetCollectionMonikerForFieldCode(mStorePrice.GetFieldCode('PriceRows'));
       mStorepriceRow:=mPriceRows.AddNewObject;
       mStorepriceRow.SetFieldValueAsString('Price_ID','1000000101');
       mStorepriceRow.SetFieldValueAsString('Qunit',mParRow.ParamByName('jednotka').AsString);
       mStorepriceRow.SetFieldValueAsFloat('Amount', mParRow.ParamByName('cena').AsFloat);
       mStorePrice.save;
       mstoreprice.free;
       end;
       end;
       ProgressSetPos(i+1);
         end;
      ProgressDispose();

      finally


      end;
    finally
     TBusRollSiteForm(mSite).RefreshData;
    end;
end;

function GetStorePrice_ID(var OS:TNxCustomObjectSpace; var StoreCard_ID:String; var Pricelist_id:String):String;
const
  cSQL = 'SELECT ID FROM StorePrices where StoreCard_ID=''%s'' and pricelist_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    OS.SQLSelect(Format(cSQL, [StoreCard_ID,Pricelist_id]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetStoreCard_ID(var OS:TNxCustomObjectSpace; var aEAN:String):String;
const
  cSQL = 'SELECT ID FROM StoreCards where EAN=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    OS.SQLSelect(Format(cSQL, [aEAN]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetStoreMenu(var OS:TNxCustomObjectSpace; var aMenu:String):String;
const
  cSQL = 'SELECT ID FROM StoreMenu where Text=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    OS.SQLSelect(Format(cSQL, [aMenu]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


function GetStorePrice(var OS:TNxCustomObjectSpace; var aMenu:String):String;
const
  cSQL = 'SELECT ID FROM StorePrices sp left join storecards sc on sp.storecard_id=sc.id where sp.pricelist_id='''' and sc.code=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    OS.SQLSelect(Format(cSQL, [aMenu]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

begin
end.