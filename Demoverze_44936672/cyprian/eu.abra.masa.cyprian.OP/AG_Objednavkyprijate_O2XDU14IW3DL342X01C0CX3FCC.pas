const
  cStoreID = '2100000101';
  cDivisionID = '2100000101';
  cTextLength = 160;
  cIdentifierLength = 255;
  cBusOrderCodeLength = 20;
  cImportCaption = 'Import položek z XLSX';
  cImportHint = 'Doplní položky přijaté objednávky ze souboru';

function XLSCellText(AValue: Variant): string;
begin
  if VarIsError(AValue) then
    RaiseException('Buňka obsahuje chybu Excelu.');
  Result := Trim(VarToStr(AValue));
end;

function XLSNumber(AValue: Variant; const AColumn: string): Double;
begin
  if not VarIsNumeric(AValue) then
    RaiseException('Ve sloupci ' + AColumn + ' se očekává číslo.');
  Result := AValue;
end;

function FindImportID(AOS: TNxCustomObjectSpace; AMatches: TStringList;
  const ATable, ACode: string): string;
begin
  AMatches.Clear;
  AOS.SQLSelect('select ID from ' + ATable + ' where Hidden = ''N'' and Code = ' +
    QuotedStr(ACode), AMatches);
  if AMatches.Count <> 1 then
    RaiseException('Kód ' + ACode + ' nemá právě jeden aktivní záznam v ' + ATable + '.');
  Result := AMatches.Strings[0];
end;

function ReadDeliveryDate(AValue: Variant; ADate1904: Boolean): TDateTime;
var
  mSerial: Double;
begin
  Result := 0;
  if XLSCellText(AValue) = '' then
    Exit;
  mSerial := XLSNumber(AValue, 'L (Dat. dodání)');
  if ADate1904 then
    mSerial := mSerial + 1462
  else if (mSerial >= 1) and (mSerial < 60) then
    mSerial := mSerial + 1
  else if (mSerial >= 60) and (mSerial < 61) then
    RaiseException('Datum 29. 2. 1900 z Excelu není platné.');
  if (mSerial < 1) or (mSerial >= 2958466) then
    RaiseException('Datum dodání je mimo platný rozsah.');
  Result := Trunc(mSerial);
end;

procedure ReadOrderSheet(ASheet: Variant; ADate1904: Boolean;
  AOS: TNxCustomObjectSpace; AItems: TMemoryDataset);
var
  mUsed, mQuantity, mPrice, mDate: Variant;
  mMatches: TStringList;
  mIdentifier, mDescription, mCode, mBusOrderCode, mCardID, mUnitCode: string;
  mProgressTotal: string;
  mItemQuantity, mItemPrice: Double;
  mDeliveryDate: TDateTime;
  mRow, mLastRow: Integer;
begin
  if not SameText(XLSCellText(ASheet.Cells[1, 1].Value2), 'Identifikátor') or
     not SameText(XLSCellText(ASheet.Cells[1, 3].Value2), 'Kód skl.karty') or
     not SameText(XLSCellText(ASheet.Cells[1, 8].Value2), 'Zakázka') or
     not SameText(XLSCellText(ASheet.Cells[1, 9].Value2), 'Počet') or
     not SameText(XLSCellText(ASheet.Cells[1, 10].Value2), 'J.cena') or
     not SameText(XLSCellText(ASheet.Cells[1, 12].Value2), 'Dat. dodání') then
    RaiseException('První list nemá očekávané záhlaví objednávky.');

  mUsed := ASheet.UsedRange;
  mLastRow := mUsed.Row + mUsed.Rows.Count - 1;
  if mLastRow < 2 then
    Exit;
  mProgressTotal := ' / ' + IntToStr(mLastRow - 1);
  mMatches := TStringList.Create;
  try
    WaitWin.StartProgress('Kontroluji položky XLSX…', '', mLastRow - 1);
    try
      for mRow := 2 to mLastRow do begin
        WaitWin.ChangeText(IntToStr(mRow - 1) + mProgressTotal);
        WaitWin.StepIt;
        try
          mIdentifier := XLSCellText(ASheet.Cells[mRow, 1].Value2);
          mCode := XLSCellText(ASheet.Cells[mRow, 3].Value2);
          mDescription := XLSCellText(ASheet.Cells[mRow, 4].Value2);
          mBusOrderCode := XLSCellText(ASheet.Cells[mRow, 8].Value2);
          mQuantity := ASheet.Cells[mRow, 9].Value2;
          mPrice := ASheet.Cells[mRow, 10].Value2;
          mDate := ASheet.Cells[mRow, 12].Value2;
          if (mCode = '') and (mDescription = '') and (mIdentifier = '') and
             (mBusOrderCode = '') and (XLSCellText(mQuantity) = '') and
             (XLSCellText(mPrice) = '') and (XLSCellText(mDate) = '') then
            Continue;
          if Length(mIdentifier) > cIdentifierLength then
            RaiseException('Identifikátor je příliš dlouhý.');
          if Length(mBusOrderCode) > cBusOrderCodeLength then
            RaiseException('Kód zakázky je delší než 20 znaků.');

          mCardID := '';
          mUnitCode := '';
          mItemQuantity := 0;
          mItemPrice := 0;
          if (XLSCellText(mQuantity) = '') and (XLSCellText(mPrice) = '') then begin
            if mDescription = '' then
              mDescription := mIdentifier;
            if mDescription = '' then
              RaiseException('Chybí text řádku nebo množství a jednotková cena.');
            if Length(mDescription) > cTextLength then
              RaiseException('Text řádku je delší než 160 znaků.');
          end else begin
            mDescription := '';
            mItemQuantity := XLSNumber(mQuantity, 'I (Počet)');
            mItemPrice := XLSNumber(mPrice, 'J (J.cena)');
            if mItemQuantity <= 0 then
              RaiseException('Množství musí být větší než nula.');
            if mCode = '' then
              RaiseException('Chybí kód skladové karty.');
            mCardID := FindImportID(AOS, mMatches, 'StoreCards', mCode);
            mUnitCode := Trim(AOS.SQLSelectFirstAsString(
              'select MainUnitCode from StoreCards where ID = ' + QuotedStr(mCardID), ''));
            if mUnitCode = '' then
              RaiseException('Skladová karta ' + mCode + ' nemá hlavní jednotku.');
          end;

          mDeliveryDate := ReadDeliveryDate(mDate, ADate1904);
          AItems.AppendRecord([mRow, mIdentifier, mDescription, mCardID, mUnitCode,
            mBusOrderCode, mItemQuantity, mItemPrice, mDeliveryDate]);
        except
          RaiseException('Řádek Excelu ' + IntToStr(mRow) + ': ' + ExceptionMessage);
        end;
      end;
    finally
      WaitWin.Stop;
    end;
  finally
    mMatches.Free;
  end;
end;

procedure ReadExcelFile(const AFileName: string; AOS: TNxCustomObjectSpace;
  AItems: TMemoryDataset);
var
  mExcel, mWorkbook: Variant;
begin
  mExcel := CreateOleObject('Excel.Application');
  try
    mExcel.DisplayAlerts := False;
    mExcel.AutomationSecurity := 3;
    mWorkbook := mExcel.Workbooks.Open(AFileName, 0, True);
    try
      ReadOrderSheet(mWorkbook.Worksheets[1], mWorkbook.Date1904, AOS, AItems);
    finally
      mWorkbook.Close(False);
    end;
  finally
    mExcel.Quit;
  end;
end;

procedure FindBusOrders(AOS: TNxCustomObjectSpace; const ACode: string; AMatches: TStringList);
begin
  AMatches.Clear;
  AOS.SQLSelect('select ID from BusOrders where Hidden = ''N'' and Code = ' +
    QuotedStr(ACode), AMatches);
end;

function SelectBusOrder(ASite: TDynSiteForm; const ACode: string; AMatches: TStringList): string;
var
  mForm: TForm;
  mLabel: TLabel;
  mPicker: TRollComboEdit;
  mOK, mCancel: TButton;
  mSelectedID: string;
begin
  Result := '';
  mForm := TForm.Create(ASite);
  try
    mForm.Caption := 'Výběr zakázky';
    mForm.Position := poScreenCenter;
    mForm.BorderStyle := bsDialog;
    mForm.ClientWidth := 440;
    mForm.ClientHeight := 112;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.SetBounds(12, 12, 416, 18);
    mLabel.Caption := 'Vyberte zakázku s kódem ' + ACode + '.';

    mPicker := TRollComboEdit.Create(mForm);
    mPicker.Parent := mForm;
    mPicker.SetBounds(12, 38, 416, 24);
    mPicker.ClassID := Roll_BusOrders;
    mPicker.Prefilling := pmNone;
    mPicker.ForcedField := True;
    mPicker.Complete := True;
    mPicker.TextField := 'Name';
    mPicker.Parameters.Add('_Allowed=' + AMatches.CommaText);

    mOK := TButton.Create(mForm);
    mOK.Parent := mForm;
    mOK.SetBounds(260, 74, 80, 26);
    mOK.Caption := 'Vybrat';
    mOK.Default := True;
    mOK.ModalResult := mrOk;

    mCancel := TButton.Create(mForm);
    mCancel.Parent := mForm;
    mCancel.SetBounds(348, 74, 80, 26);
    mCancel.Caption := 'Storno';
    mCancel.Cancel := True;
    mCancel.ModalResult := mrCancel;

    while mForm.ShowModal(ASite) = mrOk do begin
      mSelectedID := mPicker.DataText;
      if AMatches.IndexOf(mSelectedID) >= 0 then begin
        Result := mSelectedID;
        Exit;
      end;
      NxShowSimpleMessage('Vyberte jednu z nabízených zakázek.', ASite);
    end;
  finally
    mForm.Free;
  end;
end;

function CreateImportBusOrder(AOS: TNxCustomObjectSpace; AOrder: TNxCustomBusinessObject;
  const ACode: string): string;
var
  mBusOrder: TNxCustomBusinessObject;
  mFirmID: string;
  mDocDate: TDateTime;
begin
  mBusOrder := AOS.CreateObject(Class_BusOrder);
  try
    mBusOrder.New;
    mBusOrder.Prefill;
    mBusOrder.SetFieldValueAsString('Code', ACode);
    mBusOrder.SetFieldValueAsString('Name', ACode);
    mBusOrder.SetFieldValueAsString('Division_ID', cDivisionID);
    mFirmID := AOrder.GetFieldValueAsString('Firm_ID');
    if not NxIsEmptyOID(mFirmID) then
      mBusOrder.SetFieldValueAsString('Firm_ID', mFirmID);
    mDocDate := AOrder.GetFieldValueAsDateTime('DocDate$DATE');
    if mDocDate > 0 then
      mBusOrder.SetFieldValueAsDateTime('Date$DATE', mDocDate);
    mBusOrder.Save;
    Result := mBusOrder.OID;
  finally
    mBusOrder.Free;
  end;
end;

function ResolveImportBusOrders(ASite: TDynSiteForm; AOrder: TNxCustomBusinessObject;
  AItems: TMemoryDataset; ACodes, AIDs: TStringList): Boolean;
var
  mOS: TNxCustomObjectSpace;
  mMatches: TStringList;
  mCode, mID, mError: string;
  mHasMissing: Boolean;
  i: Integer;
begin
  Result := False;
  mOS := ASite.BaseObjectSpace;
  mHasMissing := False;
  mMatches := TStringList.Create;
  try
    AItems.First;
    while not AItems.Eof do begin
      mCode := AItems.FieldByName('BusOrderCode').AsString;
      if (mCode <> '') and (ACodes.IndexOf(mCode) < 0) then begin
        FindBusOrders(mOS, mCode, mMatches);
        mID := '';
        if mMatches.Count = 0 then
          mHasMissing := True
        else if mMatches.Count = 1 then
          mID := mMatches.Strings[0]
        else begin
          mID := SelectBusOrder(ASite, mCode, mMatches);
          if mID = '' then
            Exit;
        end;
        ACodes.Add(mCode);
        AIDs.Add(mID);
      end;
      AItems.Next;
    end;

    // Všechny výběry musí být potvrzené před prvním uložením zakázky.
    if mHasMissing then begin
      mOS.StartTransaction(taSerializable);
      try
        for i := 0 to ACodes.Count - 1 do
          if AIDs.Strings[i] = '' then begin
            mCode := ACodes.Strings[i];
            FindBusOrders(mOS, mCode, mMatches);
            if mMatches.Count = 0 then
              AIDs.Strings[i] := CreateImportBusOrder(mOS, AOrder, mCode)
            else if mMatches.Count = 1 then
              AIDs.Strings[i] := mMatches.Strings[0]
            else
              RaiseException('Mezitím vzniklo více zakázek s tímto kódem. Opakujte import.');
          end;
        mOS.Commit;
      except
        mError := ExceptionMessage;
        if mOS.InTransaction then
          mOS.RollBack;
        RaiseException('Zakázku ' + mCode + ' se nepodařilo založit. ' + mError);
      end;
    end;
    Result := True;
  finally
    mMatches.Free;
  end;
end;

procedure AppendOrderRows(ASite: TDynSiteForm; AOrder: TNxCustomBusinessObject;
  ARowsDataSet: TNxRowsObjectDataSet; AItems: TMemoryDataset; ABusOrderCodes, ABusOrderIDs: TStringList);
var
  mRows: TNxCustomBusinessMonikerCollection;
  mInserted: TStringList;
  mRow: TNxCustomBusinessObject;
  mCardID, mIdentifier, mBusOrderCode: string;
  mDeliveryDate: TDateTime;
  i, mLastPos, mPos: Integer;
  mError, mProgressTotal: string;
begin
  mRows := AOrder.GetLoadedCollectionMonikerForFieldCode(AOrder.GetFieldCode('Rows'));
  mLastPos := -1;
  for i := 0 to mRows.Count - 1 do begin
    mPos := mRows.BusinessObject[i].GetFieldValueAsInteger('PosIndex');
    if mPos > mLastPos then
      mLastPos := mPos;
  end;

  mInserted := TStringList.Create;
  try
    ARowsDataSet.DisableControls;
    try
      mProgressTotal := ' / ' + IntToStr(AItems.RecordCount);
      WaitWin.StartProgress('Vkládám položky do objednávky…', '', AItems.RecordCount);
      try
        try
          AItems.First;
          while not AItems.Eof do begin
            mCardID := AItems.FieldByName('CardID').AsString;
            mIdentifier := AItems.FieldByName('Identifier').AsString;
            mBusOrderCode := AItems.FieldByName('BusOrderCode').AsString;
            mDeliveryDate := AItems.FieldByName('DeliveryDate').AsFloat;
            mRow := mRows.AddNewObject;
            mInserted.AddObject('', mRow);
            mRow.Prefill;
            if mCardID = '' then begin
              mRow.SetFieldValueAsInteger('RowType', 0);
              mRow.SetFieldValueAsString('Text', AItems.FieldByName('Description').AsString);
            end else begin
              mRow.SetFieldValueAsInteger('RowType', 3);
              mRow.SetFieldValueAsString('Store_ID', cStoreID);
              mRow.SetFieldValueAsString('StoreCard_ID', mCardID);
              mRow.SetFieldValueAsString('QUnit', AItems.FieldByName('UnitCode').AsString);
              mRow.SetFieldValueAsFloat('UnitQuantity', AItems.FieldByName('Quantity').AsFloat);
            end;
            mRow.SetFieldValueAsString('Division_ID', cDivisionID);
            if mBusOrderCode <> '' then
              mRow.SetFieldValueAsString('BusOrder_ID',
                ABusOrderIDs.Strings[ABusOrderCodes.IndexOf(mBusOrderCode)]);
            if mIdentifier <> '' then
              mRow.SetFieldValueAsString('U_identifikator', mIdentifier);
            if mDeliveryDate <> 0 then
              mRow.SetFieldValueAsDateTime('DeliveryDate$DATE', mDeliveryDate);
            if mCardID <> '' then
              mRow.SetFieldValueAsFloat('UnitPrice', AItems.FieldByName('Price').AsFloat);
            mRow.SetFieldValueAsInteger('PosIndex', mLastPos + mInserted.Count);
            WaitWin.ChangeText(IntToStr(mInserted.Count) + mProgressTotal);
            WaitWin.StepIt;
            AItems.Next;
          end;
        except
          mError := ExceptionMessage;
          for i := mInserted.Count - 1 downto 0 do begin
            mRow := TNxCustomBusinessObject(mInserted.Objects[i]);
            mRow.MarkForDelete;
          end;
          RaiseException('Řádek Excelu ' + AItems.FieldByName('ExcelRow').AsString + ': ' + mError);
        end;
      finally
        WaitWin.Stop;
      end;
    finally
      try
        ASite.ActiveDataSet.UpdateFields;
        ARowsDataSet.RefreshAndRestoreLastSelectedItem;
      finally
        ARowsDataSet.EnableControls;
      end;
    end;
  finally
    mInserted.Free;
  end;
end;

procedure ImportIntoCurrentOrder(ASite: TDynSiteForm; ASender: TComponent);
var
  mDialog: TFileOpenDialog;
  mOrder: TNxCustomBusinessObject;
  mGrid: TMultiGrid;
  mRowsDataSet: TNxRowsObjectDataSet;
  mOS: TNxCustomObjectSpace;
  mItems: TMemoryDataset;
  mBusOrderCodes, mBusOrderIDs: TStringList;
  mFileName: string;
begin
  mDialog := TFileOpenDialog.Create(ASender);
  try
    mDialog.Title := 'Vyberte Excel s položkami objednávky';
    mDialog.Filter := 'Soubory Excel (*.xlsx)|*.xlsx';
    if not mDialog.Execute(ASite) then
      Exit;
    mFileName := mDialog.FileName;
  finally
    mDialog.Free;
  end;
  if not SameText(ExtractFileExt(mFileName), '.xlsx') then
    RaiseException('Vyberte soubor ve formátu XLSX.');

  mOS := ASite.BaseObjectSpace;
  if NxIsEmptyOID(mOS.SQLSelectFirstAsString(
    'select ID from Stores where Hidden = ''N'' and ID = ' + QuotedStr(cStoreID), '')) then
    RaiseException('Sklad ' + cStoreID + ' není dostupný.');
  if NxIsEmptyOID(mOS.SQLSelectFirstAsString(
    'select ID from Divisions where Hidden = ''N'' and ID = ' + QuotedStr(cDivisionID), '')) then
    RaiseException('Středisko ' + cDivisionID + ' není dostupné.');

  mItems := nil;
  mBusOrderCodes := nil;
  mBusOrderIDs := nil;
  try
    mItems := TMemoryDataset.Create(nil);
    mItems.FieldDefs.Add('ExcelRow', ftInteger, 0, False);
    mItems.FieldDefs.Add('Identifier', ftWideString, cIdentifierLength, False);
    mItems.FieldDefs.Add('Description', ftWideString, cTextLength, False);
    mItems.FieldDefs.Add('CardID', ftString, 10, False);
    mItems.FieldDefs.Add('UnitCode', ftWideString, 5, False);
    mItems.FieldDefs.Add('BusOrderCode', ftWideString, cBusOrderCodeLength, False);
    mItems.FieldDefs.Add('Quantity', ftFloat, 0, False);
    mItems.FieldDefs.Add('Price', ftFloat, 0, False);
    mItems.FieldDefs.Add('DeliveryDate', ftFloat, 0, False);
    mItems.Open;
    ReadExcelFile(mFileName, mOS, mItems);
    if mItems.RecordCount = 0 then
      RaiseException('Soubor neobsahuje žádné položky.');
    mBusOrderCodes := TStringList.Create;
    mBusOrderCodes.CaseSensitive := True;
    mBusOrderIDs := TStringList.Create;
    mOrder := ASite.CurrentObject;
    if not Assigned(mOrder) then
      RaiseException('Nelze otevřít aktuální objednávku.');
    if not ResolveImportBusOrders(ASite, mOrder, mItems, mBusOrderCodes, mBusOrderIDs) then
      Exit;

    if not Assigned(ASite.ActiveDataSet) then
      RaiseException('Nelze otevřít aktivní objednávku.');
    if not (ASite.ActiveDataSet.State in [dsEdit, dsInsert]) then
      RaiseException('Objednávka už není otevřena k editaci.');
    mGrid := TMultiGrid(ASite.FindChildControl('tabRows.grdRows'));
    if not Assigned(mGrid) then
      RaiseException('Nelze otevřít řádky aktuální objednávky.');
    if not Assigned(mGrid.DataSource) then
      RaiseException('Nelze otevřít řádky aktuální objednávky.');
    mRowsDataSet := TNxRowsObjectDataSet(mGrid.DataSource.DataSet);
    if not Assigned(mRowsDataSet) then
      RaiseException('Nelze otevřít řádky aktuální objednávky.');
    AppendOrderRows(ASite, mOrder, mRowsDataSet, mItems, mBusOrderCodes, mBusOrderIDs);
    NxShowSimpleMessage('Vloženo řádků: ' + IntToStr(mItems.RecordCount) +
      '. Objednávku můžete zkontrolovat a uložit.', ASite);
  finally
    mBusOrderIDs.Free;
    mBusOrderCodes.Free;
    mItems.Free;
  end;
end;

procedure XLSImport(Sender: TComponent);
var
  mSite: TDynSiteForm;
begin
  mSite := nil;
  try
    mSite := Sender.DynSite;
    if not Assigned(mSite) then
      RaiseException('Nelze zjistit aktivní agendu přijatých objednávek.');
    if not Assigned(mSite.ActiveDataSet) then
      RaiseException('Nelze otevřít aktivní objednávku.');
    if not (mSite.ActiveDataSet.State in [dsEdit, dsInsert]) then begin
      NxShowSimpleMessage('Nejprve otevřete objednávku k editaci nebo založte novou.', mSite);
      Exit;
    end;
    ImportIntoCurrentOrder(mSite, Sender);
  except
    NxShowSimpleMessage('Import z Excelu se nezdařil.' + #13#10 + ExceptionMessage, mSite);
  end;
end;

procedure XLSImportOnUpdate(Sender: TObject);
var
  mAction: TAction;
  mSite: TDynSiteForm;
  mEnabled: Boolean;
begin
  mAction := TAction(Sender);
  mSite := mAction.DynSite;
  mEnabled := False;
  if Assigned(mSite) then
    if Assigned(mSite.ActiveDataSet) then
      mEnabled := mSite.ActiveDataSet.State in [dsEdit, dsInsert];
  mAction.Enabled := mEnabled;
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actCyprianImportXLSX';
  mAction.Caption := cImportCaption;
  mAction.Hint := cImportHint;
  mAction.Category := 'tabDetail';
  mAction.Enabled := False;
  mAction.OnExecute := @XLSImport;
  mAction.OnUpdate := @XLSImportOnUpdate;
  mAction.ShortCut := TextToShortCut('Ctrl+Q');
end;

begin
end.
