uses 'eu.ambg.GetMorel.progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import CSV';
  mAction.Items.Add('Import CSV');
  mAction.Hint := 'Import z textového souboru';
  mAction.Category := 'tabDetail';
  mAction.OnExecuteItem := @ImportTXT_OnExecute;
  //mAction.OnUpdate := @ImportTXT_OnUpdate;
end;


procedure ImportTXT_OnExecute(Sender : TComponent; Index : integer);
var
  mSite : TSiteForm;
  mOpenDlg : TOpenDialog;
  mList : TStringList;
  mBO : TNxCustomBusinessObject;
  mGRows : TMultiGrid;
  mStore_ID : string;
begin
  mStore_ID := '1000000101';
  mSite :=TComponent(Sender).DynSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TDynSiteForm(mSite).CurrentObject;
        Import_AddRows(mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows')), mList, '1000000101', mStore_ID, mSite);
        // po přidání řádku provedu refresh
        mGRows := TMultiGrid(NxFindChildControl(NxGetSiteAppForm(mSite), 'grdRows'));
        if Assigned(mGRows) then
            mGRows.DataSource.DataSet.Refresh;
      finally
        mList.Free;
      end;
      ShowMessage('Import dokončen.');
    end else
      ShowMessage('Import přerušen.');
  finally
    mOpenDlg.Free;
  end;
end;









procedure Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string; aSite:TSiteForm);
var
  i : Integer;
  mRowBO : TNxCustomBusinessObject;
  mRowTxt, mStoreCard_ID, mStoreCard_Code, mStore_ID : string;
  mQuantity, mprice : double;
  mSklad, mEanAbra, mBalast, mKod,mkod2, mkod3:String;
  mSloupecG, mSloupecH, mSloupecI, mSloupecJ, mSloupecK:String;
begin
  ProgressInit(aSite, 'Přidávám karty...', alist.Count);
  for i := 1 to AList.Count - 1 do begin
    mRowTxt := Alist.strings[i];
    mSklad:=AnsiRightStr('000'+NxTrapStr(mRowTxt,';'),3);
    mEanAbra:=NxTrapStr(mRowTxt,';');
    mStoreCard_Code:=NxTrapStr(mRowTxt,';');
    mBalast:=NxTrapStr(mRowTxt,';');
    mkod2:=NxTrapStr(mRowTxt,';');
    mkod3:=NxTrapStr(mRowTxt,';');
    mSloupecG:=NxTrapStr(mRowTxt,';');
    mSloupecH:=NxTrapStr(mRowTxt,';');
    mSloupecI:=NxTrapStr(mRowTxt,';');
    mSloupecJ:=NxTrapStr(mRowTxt,';');
    mSloupecK:=NxTrapStr(mRowTxt,';');
    mQuantity:=NxIBStrToFloat(NxTrapStr(mRowTxt,';'));
    {WAREHOUSE;EAN ABRA;SKLAD  ABRA ;;CODE ;Kód;EAN MOREL;CODE;ART COLOUR;ART DESIGNATION;ART MARQUE;Quantity ;Purchase price  CZK;Purchase price EUR}
    mStore_ID:=GetStore_ID(arows.ObjectSpace,mSklad);
    mStoreCard_ID:=GetStorecard_ID(arows.ObjectSpace, mEanAbra);
    if NxIsEmptyOID(mStoreCard_ID) then begin

     NxShowSimpleMessage('Nenalezl jsem kartu s kódem '+UpperCase(mEanAbra),aSite);
     ProgressDispose();
     exit;
    end;
    if (mQuantity > 0) and not(NxIsEmptyOID(mStoreCard_ID))then begin
      mRowBO := ARows.AddNewObject;
      mRowBO.Prefill;
      mRowBO.SetFieldValueAsInteger('RowType', 3);
      mRowBO.SetFieldValueAsString('Store_ID', mStore_ID);
      mRowBO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
      mRowBO.SetFieldValueAsString('Division_ID', '1000000101');
      mRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
      mRowBO.SetFieldValueAsInteger('IntrastatStatus',1);
      mRowBo.SetFieldValueAsBoolean('ToIntrastat',true);
     // mrowbo.SetFieldValueAsFloat('TotalPRice',mprice);
    end;
   ProgressSetPos(i+1);
          end;
 ProgressDispose();
end;



function GetStorecard_ID(AOS : TNxCustomObjectSpace; AOrderRow_ID : string) : string;
const
  cSQL = 'SELECT ID FROM Storecards where EAN=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AOrderRow_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


function GetStore_ID(AOS : TNxCustomObjectSpace; AOrderRow_ID : string) : string;
const
  cSQL = 'SELECT ID FROM Stores where Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AOrderRow_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


begin
end.