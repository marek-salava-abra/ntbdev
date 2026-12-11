procedure InitSite_Hook(Self: TSiteForm);
var
  mAction:TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportCSV';
  mAction.Caption := 'Import položek z CSV nebo XLSX';
  mAction.Hint := 'Doplní položky přijaté objednávky ze souboru';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportOrderItems;
end;

function ReadPositiveQuantity(const AText: string; var ANormalized: string): Boolean;
begin
  ANormalized := StringReplace(Trim(AText), ',', '.', [rfReplaceAll]);
  try
    Result := NxIBStrToFloat(ANormalized) > 0;
  except
    Result := False;
  end;
end;

procedure FindEANUnits(AOS: TNxCustomObjectSpace; const AEAN: string; AUnitMatches: TStringList);
var
  mQuotedEAN: string;
begin
  AUnitMatches.Clear;
  if AEAN = '' then
    Exit;
  mQuotedEAN := QuotedStr(AEAN);
  AOS.SQLSelect('select su.ID from StoreUnits su ' +
    'join StoreCards sc on sc.ID = su.Parent_ID where sc.Hidden = ''N'' and (' +
    'su.EAN = ' + mQuotedEAN + ' or ' +
    'exists (select 1 from StoreEANs se where se.Parent_ID = su.ID and se.EAN = ' + mQuotedEAN + ') or ' +
    '(sc.EAN = ' + mQuotedEAN + ' and su.Code = sc.MainUnitCode))', AUnitMatches);
end;

procedure ReadStoreUnit(AOS: TNxCustomObjectSpace; const AUnitID: string;
  var AStoreCardID, AUnitCode: string);
var
  mUnitFilter: string;
begin
  mUnitFilter := ' from StoreUnits where ID = ' + QuotedStr(AUnitID);
  AStoreCardID := AOS.SQLSelectFirstAsString('select Parent_ID' + mUnitFilter, '');
  AUnitCode := Trim(AOS.SQLSelectFirstAsString('select Code' + mUnitFilter, ''));
end;

function CheckCSVItem(AOS: TNxCustomObjectSpace; AFields, AUnitMatches: TStringList;
  var AStoreCardID, AUnitCode, AQuantityText: string): string;
var
  mEAN: string;
begin
  Result := '';
  if AFields.Count <> 5 then begin
    Result := 'Očekáváno 5 hodnot oddělených středníkem.';
    Exit;
  end;
  mEAN := Trim(AFields.Strings[2]);
  if mEAN = '' then begin
    Result := 'Chybí EAN ve třetím sloupci.';
    Exit;
  end;

  if not ReadPositiveQuantity(AFields.Strings[4], AQuantityText) then begin
    Result := 'EAN ' + mEAN + ': množství v pátém sloupci musí být kladné číslo.';
    Exit;
  end;

  FindEANUnits(AOS, mEAN, AUnitMatches);
  if AUnitMatches.Count = 0 then begin
    Result := 'EAN ' + mEAN + ': nenalezena aktivní skladová karta s jednotkou.';
    Exit;
  end;
  if AUnitMatches.Count > 1 then begin
    Result := 'EAN ' + mEAN + ': odpovídá více skladovým kartám nebo jednotkám.';
    Exit;
  end;

  ReadStoreUnit(AOS, AUnitMatches.Strings[0], AStoreCardID, AUnitCode);
  if NxIsEmptyOID(AStoreCardID) or (AUnitCode = '') then
    Result := 'EAN ' + mEAN + ': nelze určit skladovou kartu nebo jednotku.';
end;

procedure ReadCSVItems(const AFileName: string; AOS: TNxCustomObjectSpace;
  ALines, AFields, AMatches, ACardIDs, AQuantities, AUnitCodes, AErrors: TStringList);
var
  i: Integer;
  mCardID, mUnitCode, mQuantity, mError, mProgressTotal: string;
begin
  ALines.LoadFromFile(AFileName);
  if ALines.Count = 0 then
    Exit;
  AFields.Delimiter := ';';
  AFields.StrictDelimiter := True;
  AFields.QuoteChar := '"';
  mProgressTotal := ' / ' + IntToStr(ALines.Count);
  WaitWin.StartProgress('Kontroluji položky CSV…', '', ALines.Count);
  try
    for i := 0 to ALines.Count - 1 do begin
      if Trim(ALines.Strings[i]) <> '' then begin
        AFields.DelimitedText := ALines.Strings[i];
        mError := CheckCSVItem(AOS, AFields, AMatches, mCardID, mUnitCode, mQuantity);
        if mError <> '' then
          AErrors.Add('Řádek ' + IntToStr(i + 1) + ': ' + mError)
        else begin
          ACardIDs.Add(mCardID);
          AQuantities.Add(mQuantity);
          AUnitCodes.Add(mUnitCode);
        end;
      end;
      WaitWin.ChangeText(IntToStr(i + 1) + mProgressTotal);
      WaitWin.StepIt;
    end;
  finally
    WaitWin.Stop;
  end;
end;

function FindXLSXStoreCard(AOS: TNxCustomObjectSpace; const AEAN, ACode: string;
  AMatches: TStringList; var AUnitCode: string): string;
var
  mStoreCardID, mUnitCode: string;
begin
  Result := '';
  AUnitCode := 'ks';
  FindEANUnits(AOS, AEAN, AMatches);
  if AMatches.Count > 1 then
    Exit;
  if AMatches.Count = 1 then begin
    ReadStoreUnit(AOS, AMatches.Strings[0], mStoreCardID, mUnitCode);
    if not NxIsEmptyOID(mStoreCardID) and (mUnitCode <> '') then begin
      Result := mStoreCardID;
      AUnitCode := mUnitCode;
    end;
    Exit;
  end;
  if ACode <> '' then begin
    AOS.SQLSelect('select sc.ID from StoreCards sc where sc.Hidden = ''N'' and sc.Code = ' +
      QuotedStr(ACode) + ' and exists (select 1 from StoreUnits su where su.Parent_ID = sc.ID ' +
      'and su.Code = ''ks'')', AMatches);
    if AMatches.Count = 1 then
      Result := AMatches.Strings[0];
  end;
end;

function ReadXLSXCell(ASheet: Variant; ARow, AColumn: Integer): string;
begin
  Result := Trim(VarToStr(ASheet.Cells[ARow, AColumn].Value2));
end;

function ReadDeliveryDate(AValue: Variant; var ADateNumber: string): Boolean;
var
  mText, mMonthAndYear, mYearText: string;
  mDot, mDay, mMonth, mYear: Integer;
  mDate: TDateTime;
begin
  ADateNumber := '';
  Result := True;
  if VarIsType(AValue, varDate) then begin
    ADateNumber := IntToStr(Trunc(VarToDateTime(AValue)));
    Exit;
  end;
  mText := Trim(VarToStr(AValue));
  if mText = '' then
    Exit;

  Result := False;
  mDot := Pos('.', mText);
  if mDot = 0 then
    Exit;
  if not TryStrToInt(Copy(mText, 1, mDot - 1), mDay) then
    Exit;
  mMonthAndYear := Copy(mText, mDot + 1, Length(mText));
  mDot := Pos('.', mMonthAndYear);
  if mDot = 0 then
    Exit;
  if not TryStrToInt(Copy(mMonthAndYear, 1, mDot - 1), mMonth) then
    Exit;
  mYearText := Copy(mMonthAndYear, mDot + 1, Length(mMonthAndYear));
  if (Length(mYearText) <> 4) or not TryStrToInt(mYearText, mYear) then
    Exit;
  if (mDay < 1) or (mDay > 31) or (mMonth < 1) or (mMonth > 12) or
     (mYear < 1900) or (mYear > 9999) then
    Exit;
  if not TryEncodeDate(mYear, mMonth, mDay, mDate) then
    Exit;
  ADateNumber := IntToStr(Trunc(mDate));
  Result := True;
end;

procedure ReadXLSXSheet(ASheet: Variant; AOS: TNxCustomObjectSpace;
  AHeaders, AMatches, ACardIDs, AQuantities, ARowTexts, AUnitCodes, ADeliveryDates, AErrors: TStringList;
  var AFirmICO, AExternalNumber: string);
var
  i, mLastRow, mLastColumn, mNumberCol, mCodeCol, mEANCol, mDescriptionCol, mQuantityCol: Integer;
  mDeliveryDateCol: Integer;
  mEAN, mCode, mDescription, mQuantity, mQuantityText, mOrderNumber, mProgressTotal: string;
  mStoreCardID, mUnitCode, mDeliveryDate: string;
begin
  mLastColumn := ASheet.UsedRange.Column + ASheet.UsedRange.Columns.Count - 1;
  for i := 1 to mLastColumn do
    AHeaders.Add(ReadXLSXCell(ASheet, 1, i));

  mNumberCol := AHeaders.IndexOf('PO_NUMBER') + 1;
  mDeliveryDateCol := 0;
  if mNumberCol > 0 then begin
    AFirmICO := '24787426';
    mCodeCol := AHeaders.IndexOf('SUPPLIER_ITEM') + 1;
    mEANCol := AHeaders.IndexOf('EAN') + 1;
    mDescriptionCol := AHeaders.IndexOf('ITEM_DESCRIPTION') + 1;
    mQuantityCol := AHeaders.IndexOf('ORDERED_QUANTITY') + 1;
    mDeliveryDateCol := AHeaders.IndexOf('EXPECTED_DELIVERY_DATE') + 1;
  end else begin
    AFirmICO := '40230678';
    mCodeCol := AHeaders.IndexOf('Kód zboží') + 1;
    mEANCol := AHeaders.IndexOf('Čárový kód') + 1;
    mDescriptionCol := AHeaders.IndexOf('Text složky') + 1;
    mQuantityCol := AHeaders.IndexOf('Počet') + 1;
  end;
  if (mCodeCol = 0) or (mEANCol = 0) or (mDescriptionCol = 0) or (mQuantityCol = 0) then begin
    AErrors.Add('Hlavička prvního listu neodpovídá formátu PO ani Bartoň.');
    Exit;
  end;

  mLastRow := ASheet.UsedRange.Row + ASheet.UsedRange.Rows.Count - 1;
  if mLastRow < 2 then
    Exit;
  mProgressTotal := ' / ' + IntToStr(mLastRow - 1);
  WaitWin.StartProgress('Kontroluji položky XLSX…', '', mLastRow - 1);
  try
    for i := 2 to mLastRow do begin
      mEAN := ReadXLSXCell(ASheet, i, mEANCol);
      mCode := ReadXLSXCell(ASheet, i, mCodeCol);
      mDescription := ReadXLSXCell(ASheet, i, mDescriptionCol);
      mQuantityText := ReadXLSXCell(ASheet, i, mQuantityCol);
      if (mEAN <> '') or (mCode <> '') or (mDescription <> '') or (mQuantityText <> '') then begin
        mDeliveryDate := '';
        if mDeliveryDateCol > 0 then
          if not ReadDeliveryDate(ASheet.Cells[i, mDeliveryDateCol].Value, mDeliveryDate) then
            AErrors.Add('Řádek ' + IntToStr(i) + ': neplatné požadované datum dodání.');
        if mNumberCol > 0 then begin
          mOrderNumber := ReadXLSXCell(ASheet, i, mNumberCol);
          if mOrderNumber = '' then
            AErrors.Add('Řádek ' + IntToStr(i) + ': chybí číslo objednávky.')
          else if AExternalNumber = '' then
            AExternalNumber := mOrderNumber
          else if AExternalNumber <> mOrderNumber then
            AErrors.Add('Řádek ' + IntToStr(i) + ': soubor obsahuje více čísel objednávek.');
        end;

        if not ReadPositiveQuantity(mQuantityText, mQuantity) then
          AErrors.Add('Řádek ' + IntToStr(i) + ': množství musí být kladné číslo.')
        else if (mDescription = '') and (mCode = '') and (mEAN = '') then
          AErrors.Add('Řádek ' + IntToStr(i) + ': chybí popis i identifikace položky.')
        else begin
          if mDescription = '' then
            mDescription := mCode;
          if mDescription = '' then
            mDescription := mEAN;
          mStoreCardID := FindXLSXStoreCard(AOS, mEAN, mCode, AMatches, mUnitCode);
          ACardIDs.Add(mStoreCardID);
          AQuantities.Add(mQuantity);
          ARowTexts.Add(mDescription);
          AUnitCodes.Add(mUnitCode);
          ADeliveryDates.Add(mDeliveryDate);
        end;
      end;
      WaitWin.ChangeText(IntToStr(i - 1) + mProgressTotal);
      WaitWin.StepIt;
    end;
  finally
    WaitWin.Stop;
  end;
end;

procedure ReadXLSXItems(const AFileName: string; AOS: TNxCustomObjectSpace;
  AHeaders, AMatches, ACardIDs, AQuantities, ARowTexts, AUnitCodes, ADeliveryDates, AErrors: TStringList;
  var AFirmICO, AExternalNumber: string);
var
  mExcel, mWorkbook: Variant;
begin
  mExcel := CreateOleObject('Excel.Application');
  try
    mExcel.DisplayAlerts := False;
    mWorkbook := mExcel.Workbooks.Open(AFileName, 0, True);
    try
      ReadXLSXSheet(mWorkbook.Worksheets[1], AOS, AHeaders, AMatches, ACardIDs,
        AQuantities, ARowTexts, AUnitCodes, ADeliveryDates, AErrors, AFirmICO, AExternalNumber);
    finally
      mWorkbook.Close(False);
    end;
  finally
    mExcel.Quit;
  end;
end;

procedure ImportOrderItems(Sender: TComponent);
const
  cStoreID = '1210000101';
  cDivisionID = '2100000101';
var
  mSite: TDynSiteForm;
  mOS: TNxCustomObjectSpace;
  mOpenDlg: TOpenDialog;
  mGrid: TMultiGrid;
  mRows: TNxRowsObjectDataSet;
  mOrder, mNewRow: TNxCustomBusinessObject;
  mOrderRows: TNxCustomBusinessMonikerCollection;
  mLines, mFields, mMatches, mErrors: TStringList;
  mCardIDs, mRowTexts, mQuantities, mUnitCodes, mDeliveryDates, mInsertedRows: TStringList;
  mError, mProgressTotal, mSuccess: string;
  mFirmICO, mFirmID, mOriginalFirmID, mExternalNumber, mOriginalExternalNumber: string;
  mIsXLSX: Boolean;
  i, mLastPosIndex, mPosIndex, mTextRows: Integer;
begin
  mSite := Sender.DynSite;
  if not Assigned(mSite) then
    Exit;
  if not Assigned(mSite.ActiveDataSet) then
    Exit;
  if not (mSite.ActiveDataSet.State in [dsEdit, dsInsert]) then begin
    NxShowSimpleMessage('Nejprve otevřete objednávku k editaci nebo založte novou.', mSite);
    Exit;
  end;

  mGrid := TMultiGrid(mSite.FindChildControl('tabRows.grdRows'));
  if not Assigned(mGrid) then begin
    NxShowSimpleMessage('Nelze otevřít řádky aktuální objednávky.', mSite);
    Exit;
  end;
  mRows := TNxRowsObjectDataSet(mGrid.DataSource.DataSet);
  if not Assigned(mRows) then begin
    NxShowSimpleMessage('Nelze otevřít řádky aktuální objednávky.', mSite);
    Exit;
  end;

  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Vyberte soubor s položkami objednávky';
    mOpenDlg.Filter := 'Všechny soubory (*.*)|*.*|Soubory Excel (*.xlsx)|*.xlsx|Soubory CSV (*.csv)|*.csv';
    mOpenDlg.FilterIndex := 1;
    if not mOpenDlg.Execute then
      Exit;

    mIsXLSX := SameText(ExtractFileExt(mOpenDlg.FileName), '.xlsx');
    if not mIsXLSX and not SameText(ExtractFileExt(mOpenDlg.FileName), '.csv') then begin
      NxShowSimpleMessage('Vyberte soubor CSV nebo XLSX.', mSite);
      Exit;
    end;

    mOS := mSite.BaseObjectSpace;
    if NxIsEmptyOID(mOS.SQLSelectFirstAsString('select ID from Stores where Hidden = ''N'' and ID = ' +
      QuotedStr(cStoreID), '')) then begin
      NxShowSimpleMessage('Výchozí sklad ' + cStoreID + ' není dostupný.', mSite);
      Exit;
    end;
    if NxIsEmptyOID(mOS.SQLSelectFirstAsString('select ID from Divisions where Hidden = ''N'' and ID = ' +
      QuotedStr(cDivisionID), '')) then begin
      NxShowSimpleMessage('Výchozí středisko ' + cDivisionID + ' není dostupné.', mSite);
      Exit;
    end;

    mLines := TStringList.Create;
    mFields := TStringList.Create;
    mMatches := TStringList.Create;
    mErrors := TStringList.Create;
    mCardIDs := TStringList.Create;
    mRowTexts := TStringList.Create;
    mQuantities := TStringList.Create;
    mUnitCodes := TStringList.Create;
    mDeliveryDates := TStringList.Create;
    mInsertedRows := TStringList.Create;
    try
      mFirmICO := '27404684';
      mExternalNumber := '';
      if mIsXLSX then
        ReadXLSXItems(mOpenDlg.FileName, mOS, mFields, mMatches, mCardIDs, mQuantities,
          mRowTexts, mUnitCodes, mDeliveryDates, mErrors, mFirmICO, mExternalNumber)
      else
        ReadCSVItems(mOpenDlg.FileName, mOS, mLines, mFields, mMatches, mCardIDs,
          mQuantities, mUnitCodes, mErrors);

      if mErrors.Count > 0 then begin
        NxShowSimpleMessage('Import zastaven. Zkontrolujte soubor:' + #13#10 + mErrors.Text, mSite);
        Exit;
      end;
      if mCardIDs.Count = 0 then begin
        NxShowSimpleMessage('Soubor neobsahuje žádné položky.', mSite);
        Exit;
      end;

      mMatches.Clear;
      mOS.SQLSelect('select ID from Firms where Hidden = ''N'' and Firm_ID is null and OrgIdentNumber = ' +
        QuotedStr(mFirmICO), mMatches);
      if mMatches.Count = 0 then begin
        NxShowSimpleMessage('V adresáři chybí aktivní firma s IČO ' + mFirmICO + '.', mSite);
        Exit;
      end;
      if mMatches.Count > 1 then begin
        NxShowSimpleMessage('V adresáři je více aktivních firem s IČO ' + mFirmICO + '.', mSite);
        Exit;
      end;
      mFirmID := mMatches.Strings[0];

      mOrder := mSite.CurrentObject;
      mOriginalFirmID := mOrder.GetFieldValueAsString('Firm_ID');
      mOriginalExternalNumber := mOrder.GetFieldValueAsString('ExternalNumber');
      mOrderRows := mOrder.GetLoadedCollectionMonikerForFieldCode(mOrder.GetFieldCode('Rows'));
      mLastPosIndex := -1;
      for i := 0 to mOrderRows.Count - 1 do begin
        mPosIndex := mOrderRows.BusinessObject[i].GetFieldValueAsInteger('PosIndex');
        if mPosIndex > mLastPosIndex then
          mLastPosIndex := mPosIndex;
      end;

      mTextRows := 0;
      mRows.DisableControls;
      try
        mProgressTotal := ' / ' + IntToStr(mCardIDs.Count);
        WaitWin.StartProgress('Vkládám položky do objednávky…', '', mCardIDs.Count);
        try
          try
            if mFirmID <> mOriginalFirmID then
              mOrder.SetFieldValueAsString('Firm_ID', mFirmID);
            if (mExternalNumber <> '') and (mExternalNumber <> mOriginalExternalNumber) then
              mOrder.SetFieldValueAsString('ExternalNumber', mExternalNumber);
            for i := 0 to mCardIDs.Count - 1 do begin
              mNewRow := mOrderRows.AddNewObject;
              mInsertedRows.AddObject('', mNewRow);
              mNewRow.Prefill;
              if NxIsEmptyOID(mCardIDs.Strings[i]) then begin
                mNewRow.SetFieldValueAsInteger('RowType', 2);
                mNewRow.SetFieldValueAsString('Text', mRowTexts.Strings[i]);
                Inc(mTextRows);
              end else begin
                mNewRow.SetFieldValueAsInteger('RowType', 3);
                mNewRow.SetFieldValueAsString('Store_ID', cStoreID);
                mNewRow.SetFieldValueAsString('StoreCard_ID', mCardIDs.Strings[i]);
              end;
              mNewRow.SetFieldValueAsString('Division_ID', cDivisionID);
              mNewRow.SetFieldValueAsString('QUnit', mUnitCodes.Strings[i]);
              mNewRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mQuantities.Strings[i]));
              if mIsXLSX then
                if mDeliveryDates.Strings[i] <> '' then
                  mNewRow.SetFieldValueAsDateTime('DeliveryDate$DATE', StrToInt(mDeliveryDates.Strings[i]));
              mNewRow.SetFieldValueAsInteger('PosIndex', mLastPosIndex + i + 1);
              WaitWin.ChangeText(IntToStr(i + 1) + mProgressTotal);
              WaitWin.StepIt;
            end;
          except
            mError := ExceptionMessage;
            for i := mInsertedRows.Count - 1 downto 0 do begin
              mNewRow := TNxCustomBusinessObject(mInsertedRows.Objects[i]);
              mNewRow.MarkForDelete;
            end;
            if mOrder.GetFieldValueAsString('Firm_ID') <> mOriginalFirmID then
              mOrder.SetFieldValueAsString('Firm_ID', mOriginalFirmID);
            if mOrder.GetFieldValueAsString('ExternalNumber') <> mOriginalExternalNumber then
              mOrder.SetFieldValueAsString('ExternalNumber', mOriginalExternalNumber);
            RaiseException('Položky se nepodařilo vložit. ' + mError);
          end;
        finally
          WaitWin.Stop;
        end;
      finally
        try
          mSite.ActiveDataSet.UpdateFields;
          mRows.RefreshAndRestoreLastSelectedItem;
        finally
          mRows.EnableControls;
        end;
      end;
      mSuccess := 'Do objednávky bylo vloženo ' + IntToStr(mCardIDs.Count) + ' položek.';
      if mTextRows > 0 then
        mSuccess := mSuccess + #13#10 + 'Textové řádky bez jednoznačné skladové karty s jednotkou: ' +
          IntToStr(mTextRows) + '.';
      NxShowSimpleMessage(mSuccess + #13#10 + 'Objednávku můžete zkontrolovat a uložit.', mSite);
    finally
      mInsertedRows.Free;
      mDeliveryDates.Free;
      mUnitCodes.Free;
      mQuantities.Free;
      mRowTexts.Free;
      mCardIDs.Free;
      mErrors.Free;
      mMatches.Free;
      mFields.Free;
      mLines.Free;
    end;
  finally
    mOpenDlg.Free;
  end;
end;

begin
end.
