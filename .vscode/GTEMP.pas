procedure InitSite_Hook(Self: TSiteForm);
var
  mAction:TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actAddSupplier';
  mAction.Caption := '## Import dodavatelských kódů ##';
  mAction.Hint := 'Doplní dodavatelské údaje skladových karet ze souboru Excel';
  mAction.Category := 'tabList';
  mAction.OnExecute := @UpdateSuppliers;
end;

procedure AddImportLabel(AForm: TForm; const ACaption: string; ATop: Integer);
var
  mLabel: TLabel;
begin
  mLabel := TLabel.Create(AForm);
  mLabel.Parent := AForm;
  mLabel.Caption := ACaption;
  mLabel.Left := 16;
  mLabel.Top := ATop + 4;
end;

function AddColumnPicker(AForm: TForm; const ACaption: string; ATop: Integer;
  AHeaders: TStringList): TComboBox;
begin
  AddImportLabel(AForm, ACaption, ATop);
  Result := TComboBox.Create(AForm);
  Result.Parent := AForm;
  Result.Left := 200;
  Result.Top := ATop;
  Result.Width := 290;
  Result.Style := csDropDownList;
  Result.Items.Add('0 – nepoužít');
  Result.Items.AddStrings(AHeaders);
  Result.ItemIndex := 0;
end;

function SelectSupplierImport(ASite: TSiteForm; AHeaders: TStringList;
  var AFirmID: string; var AOwnCol, ASupplierCol, ANameCol: Integer): Boolean;
var
  mForm: TForm;
  mFirm: TRollComboEdit;
  mOwnCol, mSupplierCol, mNameCol: TComboBox;
  mOK, mCancel: TButton;
begin
  Result := False;
  mForm := TForm.Create(ASite);
  try
    mForm.Caption := 'Import dodavatelských kódů';
    mForm.BorderStyle := bsDialog;
    mForm.Position := poScreenCenter;
    mForm.ClientWidth := 506;
    mForm.ClientHeight := 184;

    AddImportLabel(mForm, 'Dodavatel', 16);
    mFirm := TRollComboEdit.Create(mForm);
    mFirm.Parent := mForm;
    mFirm.Left := 200;
    mFirm.Top := 16;
    mFirm.Width := 290;
    mFirm.ClassID := Roll_Firms;
    mFirm.TextField := 'Name';
    mFirm.Prefilling := pmNone;
    mFirm.Complete := True;

    mOwnCol := AddColumnPicker(mForm, 'Sloupec vlastního kódu', 48, AHeaders);
    mSupplierCol := AddColumnPicker(mForm, 'Sloupec dodavatelského kódu', 80, AHeaders);
    mNameCol := AddColumnPicker(mForm, 'Sloupec dodavatelského názvu', 112, AHeaders);

    mOK := TButton.Create(mForm);
    mOK.Parent := mForm;
    mOK.Caption := 'Importovat';
    mOK.Left := 318;
    mOK.Top := 147;
    mOK.Width := 82;
    mOK.Default := True;
    mOK.ModalResult := mrOK;

    mCancel := TButton.Create(mForm);
    mCancel.Parent := mForm;
    mCancel.Caption := 'Zrušit';
    mCancel.Left := 408;
    mCancel.Top := 147;
    mCancel.Width := 82;
    mCancel.Cancel := True;
    mCancel.ModalResult := mrCancel;

    while mForm.ShowModal(ASite) = mrOK do begin
      AFirmID := mFirm.DataText;
      AOwnCol := mOwnCol.ItemIndex;
      ASupplierCol := mSupplierCol.ItemIndex;
      ANameCol := mNameCol.ItemIndex;
      if NxIsEmptyOID(AFirmID) then
        NxShowSimpleMessage('Vyberte firmu dodavatele.', ASite)
      else if (AOwnCol < 1) or (ASupplierCol < 1) then
        NxShowSimpleMessage('Vyberte sloupec vlastního i dodavatelského kódu.', ASite)
      else begin
        Result := True;
        Exit;
      end;
    end;
  finally
    mForm.Free;
  end;
end;

function UpdateSupplierForCode(AOS: TNxCustomObjectSpace; AMatches: TStringList;
  const AFirmID, AFirmICO, AOwnCode, AExternalCode, AExternalName: string;
  var ARemoved: Integer): string;
const
  cExternalCodeLength = 40;
  cExternalNameLength = 100;
var
  mCardID, mSupplierID, mSupplierSQL, mFirmMatch, mExternalCode, mExternalName: string;
  mSupplier, mDuplicate: TNxCustomBusinessObject;
  i, mRemoved: Integer;
  mNeedsSave: Boolean;
begin
  Result := '';
  ARemoved := 0;
  AMatches.Clear;
  AOS.SQLSelect('select ID from StoreCards where Hidden = ''N'' and Code = ' +
    QuotedStr(AOwnCode), AMatches);
  if AMatches.Count <> 1 then begin
    if AMatches.Count = 0 then
      Result := 'Skladová karta nebyla nalezena.'
    else
      Result := 'Vlastní kód odpovídá více skladovým kartám.';
    Exit;
  end;
  mCardID := AMatches.Strings[0];

  mExternalCode := LeftStr(AExternalCode, cExternalCodeLength);
  mExternalName := LeftStr(AExternalName, cExternalNameLength);
  mSupplierSQL := 'select s.ID from Suppliers s join Firms f on f.ID = s.Firm_ID ' +
    'where s.StoreCard_ID = ' + QuotedStr(mCardID) + ' and (';
  mFirmMatch := 'f.ID = ' + QuotedStr(AFirmID) + ' or f.Firm_ID = ' + QuotedStr(AFirmID);
  mRemoved := 0;

  AOS.StartTransaction(taReadCommited);
  try
    AMatches.Clear;
    AOS.SQLSelect(mSupplierSQL + mFirmMatch + ') order by ' +
      'case when f.ID = ' + QuotedStr(AFirmID) + ' then 0 else 1 end, s.ID', AMatches);
    mSupplierID := '';
    if AMatches.Count > 0 then
      mSupplierID := AMatches.Strings[0];

    if AFirmICO <> '' then begin
      AMatches.Clear;
      AOS.SQLSelect(mSupplierSQL + mFirmMatch + ' or trim(f.OrgIdentNumber) = ' +
        QuotedStr(AFirmICO) + ')', AMatches);
    end;
    for i := 0 to AMatches.Count - 1 do begin
      if AMatches.Strings[i] <> mSupplierID then begin
        mDuplicate := AOS.CreateObject(Class_Supplier);
        try
          mDuplicate.ExplicitTransaction := True;
          mDuplicate.Load(AMatches.Strings[i], nil);
          mDuplicate.Delete;
          Inc(mRemoved);
        finally
          mDuplicate.Free;
        end;
      end;
    end;

    mSupplier := AOS.CreateObject(Class_Supplier);
    try
      mSupplier.ExplicitTransaction := True;
      if NxIsEmptyOID(mSupplierID) then begin
        mSupplier.New;
        mSupplier.Prefill;
        mSupplier.SetFieldValueAsString('StoreCard_ID', mCardID);
        mSupplier.SetFieldValueAsString('Firm_ID', AFirmID);
        mSupplier.SetFieldValueAsString('QUnit', AOS.SQLSelectFirstAsString(
          'select MainUnitCode from StoreCards where ID = ' + QuotedStr(mCardID), ''));
        mNeedsSave := True;
      end else begin
        mSupplier.Load(mSupplierID, nil);
        mNeedsSave := (mSupplier.GetFieldValueAsString('ExternalNumber') <> mExternalCode) or
          ((mExternalName <> '') and (mSupplier.GetFieldValueAsString('Name') <> mExternalName));
        if mSupplier.GetFieldValueAsString('Firm_ID') <> AFirmID then begin
          mSupplier.SetFieldValueAsString('Firm_ID', AFirmID);
          mNeedsSave := True;
        end;
      end;
      if mNeedsSave then begin
        mSupplier.SetFieldValueAsString('ExternalNumber', mExternalCode);
        if mExternalName <> '' then
          mSupplier.SetFieldValueAsString('Name', mExternalName);
        mSupplier.Save;
      end;
    finally
      mSupplier.Free;
    end;
    AOS.Commit;
    ARemoved := mRemoved;
  except
    Result := ExceptionMessage;
    AOS.RollBack;
  end;
end;

procedure ShowSupplierImportResult(ASite: TSiteForm; AProcessed, ARemoved: Integer; AIssues: TStringList);
var
  mSaveDlg: TFileSaveDialog;
  mSummary: string;
begin
  mSummary := 'Zpracováno ' + IntToStr(AProcessed) + ' položek. Přeskočeno ' + IntToStr(AIssues.Count) + '.';
  if ARemoved > 0 then
    mSummary := mSummary + #13#10 + 'Odstraněné duplicitní záznamy dodavatelů: ' + IntToStr(ARemoved) + '.';
  if AIssues.Count <= 20 then begin
    if AIssues.Count > 0 then
      mSummary := mSummary + #13#10 + AIssues.Text;
    NxShowSimpleMessage(mSummary, ASite);
    Exit;
  end;

  AIssues.Insert(0, '');
  AIssues.Insert(0, mSummary);
  mSaveDlg := TFileSaveDialog.Create(ASite);
  try
    mSaveDlg.Title := 'Uložení úplného logu importu dodavatelů';
    mSaveDlg.Filter := 'Textový soubor (*.txt)|*.txt';
    mSaveDlg.DefaultExtension := 'txt';
    mSaveDlg.FileName := 'import_dodavatelu_log.txt';
    mSaveDlg.Options := [ofOverwritePrompt];
    while mSaveDlg.Execute do begin
      try
        AIssues.SaveToFile(mSaveDlg.FileName, TEncoding.UTF8);
      except
        NxShowSimpleMessage('Log se nepodařilo uložit. ' + ExceptionMessage, ASite);
        Continue;
      end;
      NxShowSimpleMessage(mSummary + #13#10 + 'Log uložen do ' + mSaveDlg.FileName, ASite);
      Exit;
    end;
    NxShowSimpleMessage(mSummary + #13#10 + 'Uložení logu bylo zrušeno.', ASite);
  finally
    mSaveDlg.Free;
  end;
end;

procedure ImportSupplierSheet(ASite: TSiteForm; ASheet: Variant);
var
  mOS: TNxCustomObjectSpace;
  mHeaders, mMatches, mIssues: TStringList;
  mFirmID, mFirmICO, mOwnCode, mExternalCode, mExternalName, mError: string;
  mOwnCol, mSupplierCol, mNameCol, mLastCol, mLastRow, i, mProcessed, mRemoved, mRowRemoved: Integer;
begin
  mLastRow := ASheet.UsedRange.Row + ASheet.UsedRange.Rows.Count - 1;
  if mLastRow < 2 then begin
    NxShowSimpleMessage('První list neobsahuje položky pod hlavičkou.', ASite);
    Exit;
  end;

  mHeaders := TStringList.Create;
  mMatches := TStringList.Create;
  mIssues := TStringList.Create;
  try
    mLastCol := ASheet.UsedRange.Column + ASheet.UsedRange.Columns.Count - 1;
    for i := 1 to mLastCol do
      mHeaders.Add(IntToStr(i) + ' – ' + Trim(VarToStr(ASheet.Cells[1, i].Value2)));
    if not SelectSupplierImport(ASite, mHeaders, mFirmID, mOwnCol, mSupplierCol, mNameCol) then
      Exit;

    mOS := ASite.BaseObjectSpace;
    mFirmID := mOS.SQLSelectFirstAsString('select f.ID from Firms f join Firms selectedfirm ' +
      'on f.ID = coalesce(selectedfirm.Firm_ID, selectedfirm.ID) where f.Hidden = ''N'' ' +
      'and selectedfirm.ID = ' + QuotedStr(mFirmID), '');
    if NxIsEmptyOID(mFirmID) then begin
      NxShowSimpleMessage('Vybraná firma nemá dostupný aktuální záznam.', ASite);
      Exit;
    end;
    mFirmICO := Trim(mOS.SQLSelectFirstAsString('select OrgIdentNumber from Firms where ID = ' +
      QuotedStr(mFirmID), ''));

    mProcessed := 0;
    mRemoved := 0;
    WaitWin.StartProgress('Importuji dodavatelské kódy…', '', mLastRow - 1);
    try
      for i := 2 to mLastRow do begin
        mOwnCode := Trim(VarToStr(ASheet.Cells[i, mOwnCol].Value2));
        mExternalCode := Trim(VarToStr(ASheet.Cells[i, mSupplierCol].Value2));
        mExternalName := '';
        if mNameCol > 0 then
          mExternalName := Trim(VarToStr(ASheet.Cells[i, mNameCol].Value2));

        if (mOwnCode <> '') or (mExternalCode <> '') or (mExternalName <> '') then begin
          mError := '';
          if (mOwnCode = '') or (mExternalCode = '') then
            mError := 'Chybí vlastní nebo dodavatelský kód.'
          else
            try
              mError := UpdateSupplierForCode(mOS, mMatches, mFirmID, mFirmICO,
                mOwnCode, mExternalCode, mExternalName, mRowRemoved);
            except
              mError := ExceptionMessage;
            end;
          if mError = '' then begin
            Inc(mProcessed);
            Inc(mRemoved, mRowRemoved);
          end else
            mIssues.Add('Řádek ' + IntToStr(i) + ' (' + mOwnCode + '): ' + mError);
        end;
        WaitWin.ChangeText(IntToStr(i - 1) + ' / ' + IntToStr(mLastRow - 1));
        WaitWin.StepIt;
      end;
    finally
      WaitWin.Stop;
    end;

    ShowSupplierImportResult(ASite, mProcessed, mRemoved, mIssues);
  finally
    mIssues.Free;
    mMatches.Free;
    mHeaders.Free;
  end;
end;

procedure UpdateSuppliers(Sender: TComponent);
var
  mSite: TSiteForm;
  mOpenDlg: TFileOpenDialog;
  mExcel, mWorkbook: Variant;
  mFileName, mExtension: string;
begin
  mSite := Sender.BusRollSite;
  if not Assigned(mSite) then
    Exit;
  mOpenDlg := TFileOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Vyberte soubor s dodavatelskými kódy';
    mOpenDlg.Filter := 'Všechny soubory (*.*)|*.*|Excel (*.xlsx)|*.xlsx|Excel 97–2003 (*.xls)|*.xls';
    if not mOpenDlg.Execute then
      Exit;
    mFileName := mOpenDlg.FileName;
  finally
    mOpenDlg.Free;
  end;

  mExtension := ExtractFileExt(mFileName);
  if not SameText(mExtension, '.xlsx') and not SameText(mExtension, '.xls') then begin
    NxShowSimpleMessage('Vyberte soubor XLSX nebo XLS.', mSite);
    Exit;
  end;

  mExcel := CreateOleObject('Excel.Application');
  try
    mExcel.DisplayAlerts := False;
    mExcel.AutomationSecurity := 3;
    mWorkbook := mExcel.Workbooks.Open(mFileName, 0, True);
    try
      ImportSupplierSheet(mSite, mWorkbook.Worksheets[1]);
    finally
      mWorkbook.Close(False);
    end;
  finally
    mExcel.Quit;
  end;
end;

begin
end.
