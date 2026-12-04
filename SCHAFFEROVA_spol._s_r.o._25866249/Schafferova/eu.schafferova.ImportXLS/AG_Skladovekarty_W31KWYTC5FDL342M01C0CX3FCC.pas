uses 'eu.schafferova.ImportXLS.progress';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XLS';
  mAction.Items.Add('Zakládání karet');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z XLS souboru dle struktury';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ExecuteImportXLSData;
end;

procedure ExecuteImportXLSData(Sender: TComponent;Index:integer);
var
  mSite: TSiteForm;
  mListIDs: TStringList;
  mRes: String;
  mOpenDlg: TOpenDialog;
  mExcelFileName: String;
  mOS:TNxCustomObjectSpace;
  mCode:string;
  mExcel, mWB, mSheet: Variant;
  i, j, mResult, mZpusob:integer;
  mStoreCard_ID, mEAN, mStorePriceRow_ID, mFirm_ID, mIntrastatCode, mCountryCode, mUnit:string;
  mCena1,mCena2, mCena25, mCena27, mCena30, mCena31, mHmotnost, mRP, mCena3:Extended;
  mBO, mSMBO, mStorePrice, mSupplierBO:TNxCustomBusinessObject;
  mUnits, mStorePrices:TNxCustomBusinessMonikerCollection;
begin
  if Index=0 then begin
  try
    mResult:=0;
    j:=0;
    mSite := TComponent(Sender).Site;
    mOS:=msite.BaseObjectSpace;
    mOpenDlg:=TOpenDialog.Create(sender);
    mOpenDlg.Title := 'Import z Excelu';
    mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
    if mOpenDlg.Execute then begin
      try

        mExcel := CreateOleObject('Excel.Application');
        mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
        mSheet := mWB.Sheets[1];
        ProgressInit(mSite, 'Zakládám karty...', mSheet.UsedRange.Rows.Count);
               i:=2;
               while i<mSheet.UsedRange.Rows.Count+1 do begin
                mCode:=VarToStr(mSheet.Cells[i, 2]);
                if not(NxIsBlank(Trim(mCode))) then begin
                    mStoreCard_ID:=GetStoreCard_ID(mOS, UpperCase(mCode));
                    if NxIsEmptyOID(mStoreCard_ID) then begin
                       j:=j+1;
                       mBO:=mOS.CreateObject(Class_StoreCard);
                       mBO.New;
                       mBO.Prefill;
                       mBO.SetFieldValueAsString('Code',mCode);
                       mBO.SetFieldValueAsString('Name',VarToStr(mSheet.Cells[i, 3]));
                       mBO.SetFieldValueAsString('Specification2',VarToStr(mSheet.Cells[i, 4]));
                       mBO.SetFieldValueAsString('StoreCardCategory_ID','1000000102');
                       mBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(mOS,VarToStr(mSheet.Cells[i, 6])));
                       mUnits:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits'));
                       mUnits.BusinessObject[0].SetFieldValueAsString('Code',VarToStr(mSheet.Cells[i, 5]));
                       mBO.SetFieldValueAsString('MainUnitCode',VarToStr(mSheet.Cells[i, 5]));
                       mBO.SetFieldValueAsString('Note',VarToStr(mSheet.Cells[i, 9]));
                       mBO.SetFieldValueAsInteger('Category',StrToInt(VarToStr(mSheet.Cells[i, 8])));
                       mBO.SetFieldValueAsString('X_SCState_ID',GetSCState_ID(mOS,VarToStr(mSheet.Cells[i, 1])));
                       try
                         mBO.Save;
                         mStoreCard_ID:=mBO.OID;
                       except
                         mStoreCard_ID:='';
                         mSheet.cells[i,22]:='chyba' + ExceptionMessage;
                       end;
                      if not(NxIsEmptyOID(mstorecard_id)) then begin

                       if assigned(mbo) then mBO.Free;
                       if (NxIBStrToFloat(VarToStr(mSheet.Cells[i, 7]))>0) then begin
                           mSMBO:=mOS.CreateObject(Class_StorePrice);
                           mSMBO.New;
                           mSMBO.SetFieldValueAsString('StoreCard_id',mStoreCard_ID);
                           msmbo.SetFieldValueAsString('PriceList_ID','2100000101');
                           mStorePrices:=mSMBO.GetCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
                           if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 7]))>0 then begin
                             mStorePrice:=mStorePrices.AddNewObject;
                             mStorePrice.SetFieldValueAsString('Price_ID','1000000102');
                             mStorePrice.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
                             mStorePrice.SetFieldValueAsFloat('UnitRate',1);
                             mStorePrice.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 7])));
                           end;

                           msmbo.save;
                           mSMBO.Free;
                       end;
                      end;
                    end;
                  end;
                Inc(i);
                ProgressSetPos(i);
              end;
              ProgressDispose();
              //konec importu
              mWB.save;
              mWB.Close;

      finally
      end;
    end;

  finally
   NxShowSimpleMessage('Založeno '+IntToStr(j)+' produktů.',msite);
  end;
 end;


end;


function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE upper(CODE)=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count = 1 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSCState_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Defrolldata WHERE upper(CODE)=''%s'' and hidden=''N'' and clsid=''ADMDAWAKYH3OX2YTGMPSXPZQ1S'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count = 1 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetVatRate_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM VatRates WHERE Tariff=%s and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count = 1 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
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

function GetStoreCardFirm_ID(AOS : TNxCustomObjectSpace; aCode, aFirm_ID : string) : string;
const
  cSQL = 'SELECT sc.ID FROM StoreCards sc left join suppliers s on s.id=sc.mainsupplier_id WHERE Upper(sc.CODE)=''%s'' and s.firm_id=''%s'' and sc.hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode, aFirm_ID]), mList);
    if mList.Count = 1 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetStoreCardFirmEAN_ID(AOS : TNxCustomObjectSpace; aEAN, aFirm_ID : string) : string;
const
  cSQL = 'SELECT sc.ID FROM StoreCards sc left join storeunits su on su.parent_id=sc.id left join suppliers s on s.id=sc.mainsupplier_id WHERE (su.ean)=''%s'' and s.firm_id=''%s'' and sc.hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aEAN, aFirm_ID]), mList);
    if mList.Count = 1 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSM_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE text=''%s''  ';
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

function GetStorePriceRow_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID, aPriceList_ID, aPrice_ID : string) : string;
const
  cSQL = 'SELECT SP2.ID FROM Storeprices sp left join storeprices2 sp2 on sp.id=sp2.parent_id WHERE sp.storecard_id=''%s'' and sp.pricelist_id=''%s'' and sp2.price_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aPriceList_ID, aPrice_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;




begin
end.