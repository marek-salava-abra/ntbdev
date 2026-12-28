const
  cReceiptStoreID = '2010000101';
  cZeroIfEmpty = 'ZERO_IF_EMPTY';

// procedure FormCreate_Hook(Self: TSiteForm);
// var
//   mAction: TBasicAction;
// begin
//   mAction := Self.GetNewAction;
//   mAction.ShowControl := True;
//   mAction.ShowMenuItem := True;
//   mAction.Caption := 'Import z XLS Exel';
//   mAction.Hint := 'XLS';
//   mAction.Category := 'tabList';
//   mAction.OnExecute := @ImportXLSStorecards;

//   mAction := Self.GetNewAction;
//   mAction.ShowControl := True;
//   mAction.ShowMenuItem := True;
//   mAction.Caption := 'Přepsat ceny příjemek z Excelu';
//   mAction.Hint := 'Přepíše jednotkové ceny podle kódu karty pouze na skladě ' + cReceiptStoreID;
//   mAction.Category := 'tabList';
//   mAction.OnExecute := @ImportReceiptPrices;

//   mAction := Self.GetNewAction;
//   mAction.ShowControl := True;
//   mAction.ShowMenuItem := True;
//   mAction.Caption := 'Ceny příjemek podle stavu – 10 karet';
//   mAction.Hint := 'Pro vybrané kódy použije cenu Q z řádku se stavem ve sloupci L';
//   mAction.Category := 'tabList';
//   mAction.OnExecute := @ImportStockedPrices;
// end;

procedure PrepareNewCard(mCard: TNxCustomBusinessObject; ACode, AName, AUnit: string);
const
  cStoreCardCategory_ID = '1000000101';
  cVATRate_ID = '02100X0000';
var
  mUnit: TNxCustomBusinessObject;
  mUnits: TNxCustomBusinessMonikerCollection;
begin
  if AUnit = '' then RaiseException('Chybí měrná jednotka.');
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
end;

function SaveCard(AOS: TNxCustomObjectSpace; ACode, AName, AUnit, AOldName: string;
  ACreate: Boolean): Boolean;
var
  mIDs: TStringList;
  mCard: TNxCustomBusinessObject;
  mOriginal, mText: string;
begin
  Result := False;
  mIDs := TStringList.Create;
  try
    AOS.SQLSelect('select ID from StoreCards where Hidden=''N'' and Code=' +
      QuotedStr(ACode), mIDs);
    if mIDs.Count > 1 then RaiseException('Více aktivních karet se stejným kódem.');
    mCard := AOS.CreateObject(Class_StoreCard);
    try
      if mIDs.Count = 0 then begin
        if not ACreate then RaiseException('Karta k přejmenování nenalezena.');
        PrepareNewCard(mCard, ACode, AName, AUnit);
      end else begin
        mCard.Load(mIDs.Strings[0], nil);
        mOriginal := mCard.GetFieldValueAsString('Name');
        if Trim(mOriginal) = AName then Exit;
        if ACreate then RaiseException('Kód již existuje pod jiným názvem.');
        if Trim(mOriginal) <> AOldName then
          RaiseException('Aktuální název neodpovídá sloupci AD.');
        mText := mCard.GetFieldValueAsString('InternalText');
        if mText <> '' then mText := mText + #13#10;
        mCard.SetFieldValueAsString('InternalText', mText + mOriginal);
        mCard.SetFieldValueAsString('Name', AName);
      end;
      mCard.Save;
      Result := True;
    finally
      mCard.Free;
    end;
  finally
    mIDs.Free;
  end;
end;

function ImportSheet(AOS: TNxCustomObjectSpace; ASheet: Variant): string;
const
  cRename = 'Shodný kód, jiný název';
  cCreate = 'Kód ani název nenalezen';
  cFirstRow = 8;
var
  mCodes, mRows, mErrors: TStringList;
  i, j, mRow, mLastRow, mCreated, mRenamed, mUnchanged, mRepeated: Integer;
  mStatus, mCode, mName, mUnit, mOldName: string;
  mCreate: Boolean;
begin
  if (Trim(VarToStr(ASheet.Cells[5, 2].Value2)) <> 'Kód') or
     (Trim(VarToStr(ASheet.Cells[5, 4].Value2)) <> 'Název') or
     (Trim(VarToStr(ASheet.Cells[5, 15].Value2)) <> 'M.j.') or
     (Trim(VarToStr(ASheet.Cells[5, 28].Value2)) <> 'Kontrola kódu a názvu') or
     (Trim(VarToStr(ASheet.Cells[5, 30].Value2)) <> 'Název v ABRA') then
    RaiseException('První list neodpovídá inventurnímu soupisu s porovnáním ABRA.');

  mLastRow := ASheet.UsedRange.Row + ASheet.UsedRange.Rows.Count - 1;
  if mLastRow < cFirstRow then RaiseException('Soupis neobsahuje položky.');
  mCreated := 0;
  mRenamed := 0;
  mUnchanged := 0;
  mRepeated := 0;
  mCodes := TStringList.Create;
  mRows := TStringList.Create;
  mErrors := TStringList.Create;
  try
    // Pro každý kód uložit první řádek. Nula označuje rozporné zadání.
    WaitWin.StartProgress('Kontrola inventurního soupisu', '', mLastRow - cFirstRow + 1);
    try
      for i := cFirstRow to mLastRow do begin
        WaitWin.StepIt;
        mStatus := Trim(VarToStr(ASheet.Cells[i, 28].Value2));
        if (mStatus <> cRename) and (mStatus <> cCreate) then Continue;
        mCode := Trim(VarToStr(ASheet.Cells[i, 2].Value2));
        if mCode = '' then begin
          mErrors.Add('Řádek ' + IntToStr(i) + ' – chybí kód.');
          Continue;
        end;
        j := mCodes.IndexOf(mCode);
        if j < 0 then begin
          mCodes.Add(mCode);
          mRows.Add(IntToStr(i));
          Continue;
        end;
        mRow := StrToInt(mRows.Strings[j]);
        if mRow = 0 then Continue;
        if (mStatus <> Trim(VarToStr(ASheet.Cells[mRow, 28].Value2))) or
           (Trim(VarToStr(ASheet.Cells[i, 4].Value2)) <> Trim(VarToStr(ASheet.Cells[mRow, 4].Value2))) or
           ((mStatus = cCreate) and (Trim(VarToStr(ASheet.Cells[i, 15].Value2)) <>
             Trim(VarToStr(ASheet.Cells[mRow, 15].Value2)))) then begin
          mRows.Strings[j] := '0';
          mErrors.Add(mCode + ' – rozdílné údaje na řádcích ' + IntToStr(mRow) + ' a ' + IntToStr(i) + '.');
        end else Inc(mRepeated);
      end;
    finally
      WaitWin.Stop;
    end;

    if mCodes.Count > 0 then begin
      WaitWin.StartProgress('Import skladových karet', '', mCodes.Count);
      try
        for j := 0 to mCodes.Count - 1 do begin
          mCode := mCodes.Strings[j];
          mRow := StrToInt(mRows.Strings[j]);
          WaitWin.ChangeText(IntToStr(j + 1) + ' / ' + IntToStr(mCodes.Count) + ' – ' + mCode);
          if mRow > 0 then begin
            try
              mCreate := Trim(VarToStr(ASheet.Cells[mRow, 28].Value2)) = cCreate;
              mName := Trim(VarToStr(ASheet.Cells[mRow, 4].Value2));
              if mName = '' then RaiseException('Chybí název.');
              mUnit := Trim(VarToStr(ASheet.Cells[mRow, 15].Value2));
              mOldName := Trim(VarToStr(ASheet.Cells[mRow, 30].Value2));
              if not SaveCard(AOS, mCode, mName, mUnit, mOldName, mCreate) then
                Inc(mUnchanged)
              else if mCreate then Inc(mCreated)
              else Inc(mRenamed);
            except
              mErrors.Add('Řádek ' + IntToStr(mRow) + ' (' + mCode + ') – ' + ExceptionMessage);
            end;
          end;
          WaitWin.StepIt;
        end;
      finally
        WaitWin.Stop;
      end;
    end;
    Result := 'Přejmenováno: ' + IntToStr(mRenamed) + #13#10 +
      'Založeno: ' + IntToStr(mCreated) + #13#10 +
      'Již odpovídá: ' + IntToStr(mUnchanged) + #13#10 +
      'Shodné duplicity: ' + IntToStr(mRepeated) + #13#10 +
      'Chyby a konflikty: ' + IntToStr(mErrors.Count);
    if mErrors.Count > 0 then Result := Result + #13#10#13#10 + mErrors.Text;
  finally
    mErrors.Free;
    mRows.Free;
    mCodes.Free;
  end;
end;

procedure ImportXLSStorecards(Sender: TComponent);
var
  mSite: TSiteForm;
  mOpenDlg: TOpenDialog;
  mExcel, mBook: Variant;
  mResult: string;
begin
  mSite := TComponent(Sender).Site;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import skladových karet podle porovnání s ABRA';
    mOpenDlg.Filter := 'Sešit Excel (*.xlsx)|*.xlsx';
    if not mOpenDlg.Execute then Exit;
    mExcel := CreateOleObject('Excel.Application');
    try
      mExcel.AutomationSecurity := 3;
      mExcel.DisplayAlerts := False;
      mBook := mExcel.Workbooks.Open(mOpenDlg.FileName, 0, True);
      try
        mResult := ImportSheet(mSite.BaseObjectSpace, mBook.Worksheets[1]);
      finally
        mBook.Close(False);
      end;
    finally
      mExcel.Quit;
    end;
  finally
    mOpenDlg.Free;
  end;
  NxShowSimpleMessage(mResult, mSite);
end;

// Ceny pro jednotky ABRA dodané samostatně k soupisu Holasovice.
function ReceiptPrice(ACode: string; AValue: Variant; ARow: Integer): Extended;
begin
  if ACode = '07-13301143' then Result := 48.49
  else if ACode = '07-13301146' then Result := 41.57
  else if ACode = '12-0070000' then Result := 53.99
  else if ACode = '12-0080800' then Result := 4558.20
  else if ACode = '12-0560200' then Result := 2760.00
  else if ACode = '28-0002029' then Result := 30410.00
  else begin
    if VarType(AValue) <> varDouble then
      RaiseException('V buňce Q' + IntToStr(ARow) + ' není číselná cena pro ' + ACode + '.');
    Result := AValue;
  end;
end;

procedure AddStockedCodes(ACodes: TStringList);
begin
  ACodes.Add('06-550047311');
  ACodes.Add('07-13100499');
  ACodes.Add('07-13100535');
  ACodes.Add('07-13301861');
  ACodes.Add('07-13301912');
  ACodes.Add('12-0003600');
  ACodes.Add('12-0600250');
  ACodes.Add('51-0000165');
  ACodes.Add('51-0000195');
  ACodes.Add('51-0010420');
end;

procedure ReadReceiptPrices(ASheet: Variant; ASelected: TStringList; ACodes, APrices, AConflicts, AZeroCodes: TStringList);
var
  i, j, mLastRow: Integer;
  mCode, mPrice: string;
  mValue: Variant;
  mStock: Extended;
begin
  if (Trim(VarToStr(ASheet.Cells[5, 2].Value2)) <> 'Kód') or
     (Trim(VarToStr(ASheet.Cells[5, 4].Value2)) <> 'Název') or
     (Pos('Jedn. VNC', VarToStr(ASheet.Cells[4, 17].Value2)) <> 1) then
    RaiseException('Na prvním listu chybí očekávané záhlaví v B5, D5 nebo Q4.');

  mLastRow := ASheet.UsedRange.Row + ASheet.UsedRange.Rows.Count - 1;
  if mLastRow < 8 then RaiseException('Prázdný soupis.');
  if ASelected.Count > 0 then
    if Trim(VarToStr(ASheet.Cells[5, 13].Value2)) <> 'Stav' then
      RaiseException('Na prvním listu chybí záhlaví Stav v M5.');
  WaitWin.StartProgress('Načítám jednotkové ceny z Excelu', '', mLastRow - 7);
  try
    for i := 8 to mLastRow do begin
      WaitWin.StepIt;
      mCode := Trim(VarToStr(ASheet.Cells[i, 2].Value2));
      if mCode = '' then Continue;
      // Poznámky pod tabulkou mají vyplněný jen sloupec B.
      if Trim(VarToStr(ASheet.Cells[i, 4].Value2)) = '' then Continue;
      if ASelected.Count > 0 then begin
        if ASelected.IndexOf(mCode) < 0 then Continue;
        // Záhlaví je v M5, stav v L. Nuly v soupisu jsou uložené jako text.
        mValue := ASheet.Cells[i, 12].Value2;
        if VarType(mValue) = varDouble then
          mStock := mValue
        else if not TryStrToFloat(Trim(VarToStr(mValue)), mStock) then
          RaiseException('Neplatný stav v buňce L' + IntToStr(i) + '.');
        if mStock < 0 then RaiseException('Záporný stav v buňce L' + IntToStr(i) + '.');
        // Nulový řádek je jen náhradní možnost. Kladný stav má vždy přednost.
        if mStock = 0 then begin
          if ACodes.IndexOf(mCode) < 0 then begin
            ACodes.Add(mCode);
            APrices.Add(cZeroIfEmpty);
          end;
          Continue;
        end;
      end;
      mValue := ASheet.Cells[i, 17].Value2;
      // Pro příznak rozhoduje původní Q i u kódů s ručně zadanou cenou.
      if VarType(mValue) = varDouble then
        if mValue = 0 then
          if AZeroCodes.IndexOf(mCode) < 0 then AZeroCodes.Add(mCode);
      mPrice := FloatToStr(ReceiptPrice(mCode, mValue, i));
      j := ACodes.IndexOf(mCode);
      if j < 0 then begin
        ACodes.Add(mCode);
        APrices.Add(mPrice);
      end else if APrices.Strings[j] = cZeroIfEmpty then begin
        APrices.Strings[j] := mPrice;
      end else if (APrices.Strings[j] <> '') and (APrices.Strings[j] <> mPrice) then begin
        // Prázdný řetězec označuje konflikt. Nulová cena je platná.
        APrices.Strings[j] := '';
        AConflicts.Add(mCode);
      end;
    end;
  finally
    WaitWin.Stop;
  end;
end;

function UpdateReceipt(AOS: TNxCustomObjectSpace; AID: string; ACodes, APrices, AZeroCodes: TStringList): Integer;
var
  mReceipt, mRow: TNxCustomBusinessObject;
  mCardID: string;
  mComplete: Boolean;
  mRows: TNxCustomBusinessMonikerCollection;
  i, j: Integer;
begin
  Result := 0;
  mReceipt := AOS.CreateObject(Class_ReceiptCard);
  try
    mReceipt.Load(AID, nil);
    mRows := mReceipt.GetLoadedCollectionMonikerForFieldCode(mReceipt.GetFieldCode('Rows'));
    for i := 0 to mRows.Count - 1 do begin
      mRow := mRows.BusinessObject[i];
      if mRow.GetFieldValueAsString('Store_ID') <> cReceiptStoreID then Continue;
      mCardID := mRow.GetFieldValueAsString('StoreCard_ID');
      if NxIsEmptyOID(mCardID) then Continue;
      j := ACodes.IndexOf(Trim(mRow.GetFieldValueAsString('StoreCard_ID.Code')));
      if j < 0 then Continue;
      if APrices.Strings[j] = '' then Continue;
      mComplete := (APrices.Strings[j] <> cZeroIfEmpty) and (AZeroCodes.IndexOf(ACodes.Strings[j]) >= 0);
      if not mComplete then
        mComplete := AOS.SQLSelectFirstAsString(
          'select StoreCard_ID from StoreSubCards where Store_ID=' + QuotedStr(cReceiptStoreID) +
          ' and StoreCard_ID=' + QuotedStr(mCardID) + ' and Quantity=0', '') <> '';
      if APrices.Strings[j] = cZeroIfEmpty then begin
        if not mComplete then Continue;
        mRow.SetFieldValueAsFloat('UnitPrice', 0);
      end else
        mRow.SetFieldValueAsFloat('UnitPrice', StrToFloat(APrices.Strings[j]));
      if mComplete then
        mRow.SetFieldValueAsBoolean('CompletePrices', True);
      Inc(Result);
    end;
    if Result > 0 then mReceipt.Save;
  finally
    mReceipt.Free;
  end;
end;

procedure ApplyReceiptPrices(ASite: TSiteForm; ASelectionInfo: string; ACodes, APrices, AConflicts, AZeroCodes: TStringList);
var
  mDocs: TStringList;
  mFilter, mInfo, mErrors: string;
  i, mSaved, mLines, mCount, mFailed, mZeros: Integer;
begin
  mFilter := '';
  mZeros := 0;
  for i := 0 to ACodes.Count - 1 do begin
    if APrices.Strings[i] = '' then Continue;
    if AZeroCodes.IndexOf(ACodes.Strings[i]) >= 0 then Inc(mZeros);
    if mFilter <> '' then mFilter := mFilter + ',';
    mFilter := mFilter + QuotedStr(ACodes.Strings[i]);
  end;
  if mFilter = '' then begin
    NxShowSimpleMessage('Žádný kód s jednoznačnou cenou.' + #13#10 + ASelectionInfo, ASite);
    Exit;
  end;
  mDocs := TStringList.Create;
  try
    ASite.BaseObjectSpace.SQLSelect(
      'select distinct d.ID from StoreDocuments d ' +
      'join StoreDocuments2 r on r.Parent_ID=d.ID ' +
      'join StoreCards sc on sc.ID=r.StoreCard_ID ' +
      'where d.DocumentType=''20'' and r.Store_ID=' + QuotedStr(cReceiptStoreID) +
      ' and sc.Code in (' + mFilter + ')', mDocs);
    mInfo := ASelectionInfo + 'Sklad: ' + cReceiptStoreID + #13#10 + 'Počet příjemek: ' + IntToStr(mDocs.Count) + #13#10 +
      'Kódy s nulovou cenou v soupisu: ' + IntToStr(mZeros) + #13#10;
    if AConflicts.Count > 0 then
      mInfo := mInfo + 'Vynechané kódy s různými cenami:' + #13#10 + AConflicts.Text;
    if mDocs.Count = 0 then begin
      NxShowSimpleMessage(mInfo, ASite);
      Exit;
    end;
    if NxMessageBox('Přepsat ceny příjemek?', mInfo + #13#10 +
      'Přepsat i vyplněné jednotkové ceny ve všech obdobích na skladě ' + cReceiptStoreID + '? ' +
      'Při nulové ceně ve sloupci Q nebo nulovém stavu dílčí karty se označí Kompletní ceny. ' +
      'Ceny se zapíší bez přepočtu měny a jednotek. Každá příjemka se uloží samostatně.',
      mdConfirm, mdbYesNo, 1, 0, False, ASite) <> mrYes then Exit;

    mSaved := 0;
    mLines := 0;
    mFailed := 0;
    mErrors := '';
    WaitWin.StartProgress('Přepisuji ceny na příjemkách', '', mDocs.Count);
    try
      for i := 0 to mDocs.Count - 1 do begin
        WaitWin.ChangeText(IntToStr(i + 1) + ' / ' + IntToStr(mDocs.Count));
        try
          mCount := UpdateReceipt(ASite.BaseObjectSpace, mDocs.Strings[i], ACodes, APrices, AZeroCodes);
          if mCount > 0 then begin
            Inc(mSaved);
            Inc(mLines, mCount);
          end;
        except
          Inc(mFailed);
          if mFailed <= 10 then
            mErrors := mErrors + #13#10 + mDocs.Strings[i] + ' – ' + ExceptionMessage;
        end;
        WaitWin.StepIt;
      end;
    finally
      WaitWin.Stop;
    end;
    if mFailed > 10 then mErrors := mErrors + #13#10 + 'Zobrazeno prvních 10 chyb.';
    NxShowSimpleMessage(ASelectionInfo + 'Uložené příjemky: ' + IntToStr(mSaved) + ' / ' + IntToStr(mDocs.Count) +
      #13#10 + 'Přepsané řádky: ' + IntToStr(mLines) +
      #13#10 + 'Vynechané kódy s různými cenami: ' + IntToStr(AConflicts.Count) +
      #13#10 + 'Chyby příjemek: ' + IntToStr(mFailed) + mErrors, ASite);
  finally
    mDocs.Free;
  end;
end;

function StockedPriceSummary(ASelected, ACodes, APrices: TStringList): string;
var
  i, j: Integer;
  mCode, mDetail: string;
begin
  Result := '';
  for i := 0 to ASelected.Count - 1 do begin
    mCode := ASelected.Strings[i];
    j := ACodes.IndexOf(mCode);
    if j < 0 then mDetail := 'vynecháno, kód v soupisu nenalezen'
    else if APrices.Strings[j] = cZeroIfEmpty then mDetail := '0 Kč jen při nulovém stavu v ABRA'
    else if APrices.Strings[j] = '' then mDetail := 'vynecháno, různé ceny'
    else mDetail := APrices.Strings[j] + ' Kč';
    Result := Result + mCode + ' – ' + mDetail + #13#10;
  end;
end;

procedure RunReceiptImport(Sender: TComponent; AStockedOnly: Boolean);
var
  mSite: TSiteForm;
  mOpenDlg: TOpenDialog;
  mExcel, mBook: Variant;
  mCodes, mPrices, mConflicts, mZeroCodes, mSelected: TStringList;
  mSelectionInfo: string;
begin
  mSite := TComponent(Sender).Site;
  mOpenDlg := TOpenDialog.Create(Sender);
  mCodes := TStringList.Create;
  mPrices := TStringList.Create;
  mConflicts := TStringList.Create;
  mZeroCodes := TStringList.Create;
  mSelected := TStringList.Create;
  try
    if AStockedOnly then begin
      AddStockedCodes(mSelected);
      mOpenDlg.Title := 'Ceny příjemek podle stavu – 10 karet';
    end else
      mOpenDlg.Title := 'Jednotkové ceny příjemek – inventurní soupis Holasovice';
    mOpenDlg.Filter := 'Sešit Excel (*.xlsx)|*.xlsx';
    if not mOpenDlg.Execute then Exit;
    mExcel := CreateOleObject('Excel.Application');
    try
      mExcel.AutomationSecurity := 3;
      mExcel.DisplayAlerts := False;
      mBook := mExcel.Workbooks.Open(mOpenDlg.FileName, 0, True);
      try
        ReadReceiptPrices(mBook.Worksheets[1], mSelected, mCodes, mPrices, mConflicts, mZeroCodes);
      finally
        mBook.Close(False);
      end;
    finally
      mExcel.Quit;
    end;
    mSelectionInfo := StockedPriceSummary(mSelected, mCodes, mPrices);
    ApplyReceiptPrices(mSite, mSelectionInfo, mCodes, mPrices, mConflicts, mZeroCodes);
  finally
    mSelected.Free;
    mZeroCodes.Free;
    mConflicts.Free;
    mPrices.Free;
    mCodes.Free;
    mOpenDlg.Free;
  end;
end;

procedure ImportReceiptPrices(Sender: TComponent);
begin
  RunReceiptImport(Sender, False);
end;

procedure ImportStockedPrices(Sender: TComponent);
begin
  RunReceiptImport(Sender, True);
end;

begin
end.
