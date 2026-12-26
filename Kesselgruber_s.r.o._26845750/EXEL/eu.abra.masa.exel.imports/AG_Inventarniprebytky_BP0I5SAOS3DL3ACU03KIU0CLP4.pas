procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XLS';
  mAction.Hint := 'XLS';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportXLS;
end;

function FindOrCreateCard(AOS: TNxCustomObjectSpace; ACode, AName, AUnit: string): string;
const
  cStoreCardCategory_ID = '1000000101';
  cVATRate_ID = '02100X0000';
var
  mSQL: string;
  mCard, mUnit: TNxCustomBusinessObject;
  mUnits: TNxCustomBusinessMonikerCollection;
begin
  mSQL := 'select ID from StoreCards where Hidden=''N'' and Code=' + QuotedStr(ACode);
  Result := AOS.SQLSelectFirstAsString(mSQL + ' and Name=' + QuotedStr(AName), '');
  if NxIsEmptyOID(Result) then
    Result := AOS.SQLSelectFirstAsString(mSQL, '');
  if not NxIsEmptyOID(Result) then Exit;

  mCard := AOS.CreateObject(Class_StoreCard);
  try
    mCard.New;
    mCard.Prefill;
    mCard.SetFieldValueAsString('Code', ACode);
    mCard.SetFieldValueAsString('Name', AName);
    mCard.SetFieldValueAsString('StoreCardCategory_ID', cStoreCardCategory_ID);
    mCard.SetFieldValueAsString('VATRate_ID', cVATRate_ID);
    mUnits := mCard.GetLoadedCollectionMonikerForFieldCode(mCard.GetFieldCode('StoreUnits'));
    if mUnits.Count = 0 then
      mUnit := mUnits.AddNewObject
    else
      mUnit := mUnits.BusinessObject[0];
    mUnit.SetFieldValueAsString('Code', AUnit);
    mUnit.SetFieldValueAsFloat('UnitRate', 1);
    mCard.SetFieldValueAsString('MainUnitCode', AUnit);
    mCard.Save;
    Result := mCard.OID;
  finally
    mCard.Free;
  end;
end;

procedure ImportSheet(ASite: TSiteForm; ADataSet: TNxRowsObjectDataSet; ASheet: Variant);
const
  cStore_ID = '1030000101';
  cDivision_ID = '1000000101';
  cFirstRow = 8;
var
  i, mLastRow, mCount: Integer;
  mCode, mName, mUnit, mCard_ID: string;
  mQuantity, mPrice: Variant;
  mRow: TNxCustomBusinessObject;
begin
  // V tiskové sestavě je nadpis Stav v M5, hodnoty jsou ve sloupci L.
  if (Trim(VarToStr(ASheet.Cells[5, 2].Value2)) <> 'Kód') or
     (Trim(VarToStr(ASheet.Cells[5, 4].Value2)) <> 'Název') or
     (Trim(VarToStr(ASheet.Cells[5, 13].Value2)) <> 'Stav') or
     (Trim(VarToStr(ASheet.Cells[5, 15].Value2)) <> 'M.j.') or
     (Pos('Jedn. VNC', VarToStr(ASheet.Cells[4, 17].Value2)) <> 1) then
    RaiseException('První list neodpovídá inventurnímu soupisu s oceněním.');

  // Nejprve ověřit celý soupis. Poznámky pod součtem mají text jen ve sloupci B.
  mLastRow := ASheet.UsedRange.Row + ASheet.UsedRange.Rows.Count - 1;
  mCount := 0;
  for i := cFirstRow to mLastRow do begin
    mName := Trim(VarToStr(ASheet.Cells[i, 4].Value2));
    mQuantity := ASheet.Cells[i, 12].Value2;
    mUnit := Trim(VarToStr(ASheet.Cells[i, 15].Value2));
    mPrice := ASheet.Cells[i, 17].Value2;
    if (mName = '') and (mUnit = '') and VarIsEmpty(mQuantity) and VarIsEmpty(mPrice) then
      Continue;
    mCode := Trim(VarToStr(ASheet.Cells[i, 2].Value2));
    if (mCode = '') or (mName = '') or (mUnit = '') or
       (VarType(mQuantity) <> varDouble) or (VarType(mPrice) <> varDouble) then
      RaiseException('Řádek ' + IntToStr(i) + ' – zkontrolujte kód, název, stav, jednotku a cenu.');
    if (mQuantity <= 0) or (mPrice < 0) then
      RaiseException('Řádek ' + IntToStr(i) + ' – stav musí být kladný a cena nezáporná.');
    Inc(mCount);
  end;
  if mCount = 0 then RaiseException('Soupis neobsahuje žádné položky.');

  ADataSet.DisableControls;
  try
    for i := cFirstRow to mLastRow do begin
      mName := Trim(VarToStr(ASheet.Cells[i, 4].Value2));
      if mName = '' then Continue;
      mCode := Trim(VarToStr(ASheet.Cells[i, 2].Value2));
      mUnit := Trim(VarToStr(ASheet.Cells[i, 15].Value2));
      mCard_ID := FindOrCreateCard(ASite.BaseObjectSpace, mCode, mName, mUnit);

      mRow := ADataSet.CreateBusinessObject;
      mRow.Prefill;
      mRow.SetFieldValueAsString('Store_ID', cStore_ID);
      mRow.SetFieldValueAsString('StoreCard_ID', mCard_ID);
      mRow.SetFieldValueAsString('Division_ID', cDivision_ID);
      mRow.SetFieldValueAsString('QUnit', mUnit);
      mRow.SetFieldValueAsFloat('UnitQuantity', ASheet.Cells[i, 12].Value2);
      mRow.SetFieldValueAsFloat('UnitPrice', ASheet.Cells[i, 17].Value2);
    end;
  finally
    try
      TDynSiteForm(ASite).ActiveDataSet.UpdateFields;
      ADataSet.RefreshAndRestoreLastSelectedItem;
    finally
      ADataSet.EnableControls;
    end;
  end;
  NxShowSimpleMessage('Počet vložených řádků je ' + IntToStr(mCount) + '.', ASite);
end;

procedure ImportXLS(Sender: TComponent);
var
  mSite: TSiteForm;
  mGrid: TControl;
  mDataSet: TNxRowsObjectDataSet;
  mOpenDlg: TOpenDialog;
  mExcel, mBook: Variant;
begin
  mSite := TComponent(Sender).Site;
  if not TDynSiteForm(mSite).Edit then begin
    NxShowSimpleMessage('Nejprve otevřete doklad k úpravám.', mSite);
    Exit;
  end;
  mGrid := mSite.FindChildControl('tabRows.grdRows');
  if not Assigned(mGrid) then RaiseException('Nelze najít řádky dokladu.');
  mDataSet := TNxRowsObjectDataSet(TMultiGrid(mGrid).DataSource.DataSet);
  NxCheckBrowseMode(mDataSet, 'Nejprve dokončete úpravu aktuálního řádku.', False);

  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import inventurního soupisu s oceněním';
    mOpenDlg.Filter := 'Soubory Excel (*.xlsx, *.xls)|*.xlsx;*.xls';
    if not mOpenDlg.Execute then Exit;

    mExcel := CreateOleObject('Excel.Application');
    try
      mExcel.AutomationSecurity := 3;
      mExcel.DisplayAlerts := False;
      mBook := mExcel.Workbooks.Open(mOpenDlg.FileName, 0, True);
      try
        ImportSheet(mSite, mDataSet, mBook.Worksheets[1]);
      finally
        mBook.Close(False);
      end;
    finally
      mExcel.Quit;
    end;
  finally
    mOpenDlg.Free;
  end;
end;

begin
end.
