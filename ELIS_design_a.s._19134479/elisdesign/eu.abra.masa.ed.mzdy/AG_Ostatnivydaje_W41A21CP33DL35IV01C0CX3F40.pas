const
  cImportTitle = 'Import mezd';
  cExpenseClass = '1DHHWWVMXVD13ACQ03KIU0CLP4';
  cExpenseSite = 'W41A21CP33DL35IV01C0CX3F40';
  cPayrollAccount = '331000';
  cPayrollDivision = 'CZ';
  cPayrollDocQueue = 'Mzdy';
  cFirmNameColumn = 0;
  cVarSymbolColumn = 1;
  cAmountColumn = 2;

function SelectPayrollFile(Sender: TComponent): string;
var
  mDialog: TFileOpenDialog;
begin
  Result := '';
  mDialog := TFileOpenDialog.Create(Sender);
  try
    mDialog.Title := cImportTitle;
    mDialog.FileName := 'PRIK_MZU_VYP202611.XML';
    if mDialog.Execute then
      Result := mDialog.FileName;
  finally
    mDialog.Free;
  end;
end;

function SelectPayrollDocDate(ASite: TSiteForm; var ADocDate: TDateTime): Boolean;
var
  mForm: TForm;
  mLabel: TLabel;
  mDateEdit: TDateEdit;
  mOK, mCancel: TButton;
begin
  Result := False;
  mForm := TForm.Create(ASite);
  try
    mForm.Caption := cImportTitle;
    mForm.BorderStyle := bsDialog;
    mForm.Position := poScreenCenter;
    mForm.ClientWidth := 272;
    mForm.ClientHeight := 96;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum dokladu';
    mLabel.Left := 16;
    mLabel.Top := 20;

    mDateEdit := TDateEdit.Create(mForm);
    mDateEdit.Parent := mForm;
    mDateEdit.Left := 128;
    mDateEdit.Top := 16;
    mDateEdit.Width := 128;
    mDateEdit.Date := StartOfTheMonth(Date) - 1;

    mOK := TButton.Create(mForm);
    mOK.Parent := mForm;
    mOK.Caption := 'OK';
    mOK.Left := 88;
    mOK.Top := 56;
    mOK.Width := 80;
    mOK.Default := True;
    mOK.ModalResult := mrOK;

    mCancel := TButton.Create(mForm);
    mCancel.Parent := mForm;
    mCancel.Caption := 'Storno';
    mCancel.Left := 176;
    mCancel.Top := 56;
    mCancel.Width := 80;
    mCancel.Cancel := True;
    mCancel.ModalResult := mrCancel;

    while NxShowModal(mForm, ASite) = mrOK do begin
      ADocDate := mDateEdit.Date;
      if ADocDate > 0 then begin
        Result := True;
        Exit;
      end;
      NxShowMessage(cImportTitle, 'Zadejte platné datum dokladu.', mdError, False, ASite);
    end;
  finally
    mForm.Free;
  end;
end;

function LoadPayrollExpenseXml(AXml: Variant; AFileName: string): Boolean;
var
  mStream, mXmlText: Variant;
  mHeader: string;
  mDeclarationEnd: Integer;
begin
  // Mzdový export VFP deklaruje Windows-1252 a zapisuje české texty ve Windows-1250.
  mStream := CreateOleObject('ADODB.Stream');
  mStream.Type := 2;
  mStream.Charset := 'windows-1250';
  mStream.Open;
  try
    mStream.LoadFromFile(AFileName);
    mHeader := LowerCase(mStream.ReadText(256));
    mDeclarationEnd := Pos('?>', mHeader);
    if (Pos('<?xml ', mHeader) = 1) and (mDeclarationEnd > 0) and
      (Pos('windows-1252', Copy(mHeader, 1, mDeclarationEnd - 1)) > 0) then begin
      mStream.Position := 0;
      mXmlText := mStream.ReadText(-1);
      Result := AXml.loadXML(mXmlText);
      Exit;
    end;
  finally
    mStream.Close;
  end;
  Result := AXml.load(AFileName);
end;

function PayrollXmlValue(ARow: Variant; ATag: string): string;
var
  mNode: Variant;
begin
  Result := '';
  mNode := ARow.selectSingleNode(ATag);
  if not (VarIsNull(mNode) or VarIsEmpty(mNode)) then
    Result := Trim(mNode.text);
end;

function PreparePayrollPayment(ARow: Variant; AColumns: TStringList): string;
const
  cPrefix = 'Výplata:';
var
  mFirmName, mVarSymbol, mAmountText: string;
  mAmount: Extended;
  mIndex: Integer;
begin
  Result := '';
  mFirmName := PayrollXmlValue(ARow, 'u_poznam');
  if Pos(cPrefix, mFirmName) = 1 then
    mFirmName := Trim(Copy(mFirmName, Length(cPrefix) + 1, Length(mFirmName)));
  if mFirmName = '' then begin
    Result := 'V tagu u_poznam chybí název firmy.';
    Exit;
  end;

  mVarSymbol := PayrollXmlValue(ARow, 'u_variabl');
  if (mVarSymbol = '') or (Length(mVarSymbol) > 10) then begin
    Result := 'Tag u_variabl musí obsahovat variabilní symbol o délce 1 až 10 číslic.';
    Exit;
  end;
  for mIndex := 1 to Length(mVarSymbol) do
    if Pos(Copy(mVarSymbol, mIndex, 1), '0123456789') = 0 then begin
      Result := 'Tag u_variabl obsahuje nečíselný znak.';
      Exit;
    end;

  mAmountText := PayrollXmlValue(ARow, 'u_castka');
  if mAmountText = '' then begin
    Result := 'V tagu u_castka chybí částka.';
    Exit;
  end;
  mAmount := NxIBStrToFloat(mAmountText);
  AColumns.Clear;
  AColumns.Add(mFirmName);
  AColumns.Add(mVarSymbol);
  AColumns.Add(NxFloatToIBStr(mAmount));
end;

function FindPayrollDocQueue(AOS: TNxCustomObjectSpace): string;
var
  mDocTypes: TStringList;
  mDocType, mQueueCondition: string;
  mIndex: Integer;
begin
  Result := '';
  mQueueCondition := ' FROM DocQueues WHERE Hidden = ''N'' AND OutOfUse = ''N'' AND ' +
    '(UPPER(Code) = UPPER(' + QuotedStr(cPayrollDocQueue) + ') OR ' +
    'UPPER(Name) = UPPER(' + QuotedStr(cPayrollDocQueue) + '))';
  mDocTypes := TStringList.Create;
  try
    AOS.SQLSelect('SELECT DISTINCT DocumentType' + mQueueCondition, mDocTypes);
    for mIndex := 0 to mDocTypes.Count - 1 do begin
      mDocType := Trim(mDocTypes.Strings[mIndex]);
      if NxDocTypeToGUID(mDocType) = cExpenseClass then begin
        Result := AOS.SQLSelectFirstAsString('SELECT MIN(ID)' + mQueueCondition +
          ' AND DocumentType = ' + QuotedStr(mDocType) + ' HAVING COUNT(*) = 1', '');
        Exit;
      end;
    end;
  finally
    mDocTypes.Free;
  end;
end;

function FindOrCreatePayrollFirm(AOS: TNxCustomObjectSpace; AFirmName: string): string;
var
  mFirm: TNxCustomBusinessObject;
  mCondition: string;
begin
  mCondition := ' FROM Firms F JOIN Addresses A ON A.ID = F.ResidenceAddress_ID' +
    ' WHERE F.Firm_ID IS NULL AND F.Hidden = ''N'' AND UPPER(F.Name) = UPPER(' +
    QuotedStr(AFirmName) + ')' +
    ' AND TRIM(A.Street) = '''' AND TRIM(A.City) = '''' AND TRIM(A.PostCode) = ''''';
  Result := AOS.SQLSelectFirstAsString('SELECT MIN(F.ID)' + mCondition + ' HAVING COUNT(*) > 0', '');
  if not NxIsEmptyOID(Result) then
    Exit;

  mFirm := AOS.CreateObject(Class_Firm);
  try
    mFirm.New;
    mFirm.Prefill;
    mFirm.SetFieldValueAsString('Name', AFirmName);
    mFirm.Save;
    Result := mFirm.OID;
  finally
    mFirm.Free;
  end;
end;

function SavePayrollExpense(AOS: TNxCustomObjectSpace; ADocDate: TDateTime; AQueueID,
  AFirmID, AAccountID, ADivisionID, ADescription, AVarSymbol: string; AAmount: Extended): string;
var
  mExpense, mRow: TNxCustomBusinessObject;
  mRows: TNxCustomBusinessMonikerCollection;
begin
  mExpense := AOS.CreateObject(cExpenseClass);
  try
    mExpense.New;
    mExpense.Prefill;
    mExpense.SetFieldValueAsString('DocQueue_ID', AQueueID);
    mExpense.SetFieldValueAsString('Firm_ID', AFirmID);
    mExpense.SetFieldValueAsDateTime('DocDate$DATE', ADocDate);
    mExpense.SetFieldValueAsDateTime('AccDate$DATE', ADocDate);
    mExpense.SetFieldValueAsBoolean('VATDocument', False);
    mExpense.SetFieldValueAsString('Description', ADescription);
    mExpense.SetFieldValueAsString('VarSymbol', AVarSymbol);

    mRows := mExpense.GetLoadedCollectionMonikerForFieldCode(mExpense.GetFieldCode('Rows'));
    mRow := mRows.AddNewObject;
    mRow.Prefill;
    mRow.SetFieldValueAsString('Text', ADescription);
    mRow.SetFieldValueAsString('Division_ID', ADivisionID);
    mRow.SetFieldValueAsFloat('TAmount', AAmount);
    mRow.SetFieldValueAsString('Account_ID', AAccountID);
    mExpense.SetFieldValueAsString('Account_ID', AAccountID);

    mExpense.Save;
    Result := mExpense.OID;
  finally
    mExpense.Free;
  end;
end;

function ImportPayrollExpenses(AOS: TNxCustomObjectSpace; AFileName, AQueueID: string;
  ADocDate: TDateTime; ADocIDs: TStringList): string;
var
  mXml, mXmlRows, mParseError: Variant;
  mColumns, mPayments: TStringList;
  mAccountID, mDivisionID, mFirmID, mDocID, mDescription, mError, mContext: string;
  mRowCount, mIndex: Integer;
  mCommitted: Boolean;
begin
  Result := '';
  mContext := '';
  try
    mXml := CreateOleObject('Msxml2.DOMDocument.6.0');
    mXml.async := False;
    if not LoadPayrollExpenseXml(mXml, AFileName) then begin
      mParseError := mXml.parseError;
      Result := 'Načtení XML selhalo na řádku ' + VarToStr(mParseError.line) + '. ' +
        Trim(VarToStr(mParseError.reason));
      Exit;
    end;
    mXmlRows := mXml.selectNodes('/VFPData/q_exp');
    mRowCount := mXmlRows.length;
    if mRowCount = 0 then begin
      Result := 'XML neobsahuje žádné řádky VFPData/q_exp.';
      Exit;
    end;

    mAccountID := AOS.SQLSelectFirstAsString('SELECT MIN(ID) FROM Accounts WHERE Hidden = ''N'' AND Code = ' +
      QuotedStr(cPayrollAccount) + ' HAVING COUNT(*) = 1', '');
    if NxIsEmptyOID(mAccountID) then begin
      Result := 'Účet ' + cPayrollAccount + ' chybí nebo není jednoznačný.';
      Exit;
    end;
    mDivisionID := AOS.SQLSelectFirstAsString('SELECT MIN(ID) FROM Divisions WHERE Hidden = ''N'' AND Code = ' +
      QuotedStr(cPayrollDivision) + ' HAVING COUNT(*) = 1', '');
    if NxIsEmptyOID(mDivisionID) then begin
      Result := 'Středisko ' + cPayrollDivision + ' chybí nebo není jednoznačné.';
      Exit;
    end;

    mDescription := 'Mzda k výplatě ' + FormatDateTime('mm"/"yyyy', ADocDate);
    mColumns := TStringList.Create;
    try
      mColumns.Delimiter := ';';
      mColumns.StrictDelimiter := True;
      mPayments := TStringList.Create;
      try
        WaitWin.StartProgress(cImportTitle, '', 2 * mRowCount);
        try
          for mIndex := 0 to mRowCount - 1 do begin
            mContext := 'Řádek XML ' + IntToStr(mIndex + 1) + '. ';
            WaitWin.ChangeText('Kontrola řádku ' + IntToStr(mIndex + 1) + ' / ' + IntToStr(mRowCount));
            mError := PreparePayrollPayment(mXmlRows.item(mIndex), mColumns);
            if mError <> '' then begin
              Result := mContext + mError;
              Exit;
            end;
            mPayments.Add(mColumns.DelimitedText);
            WaitWin.StepIt;
          end;

          mContext := '';
          AOS.StartTransaction(taReadCommited);
          mCommitted := False;
          try
            for mIndex := 0 to mPayments.Count - 1 do begin
              mContext := 'Řádek XML ' + IntToStr(mIndex + 1) + '. ';
              WaitWin.ChangeText('Ukládání dokladu ' + IntToStr(mIndex + 1) + ' / ' + IntToStr(mRowCount));
              mColumns.DelimitedText := mPayments.Strings[mIndex];
              mFirmID := FindOrCreatePayrollFirm(AOS, mColumns.Strings[cFirmNameColumn]);
              mDocID := SavePayrollExpense(AOS, ADocDate, AQueueID, mFirmID, mAccountID, mDivisionID,
                mDescription, mColumns.Strings[cVarSymbolColumn], NxIBStrToFloat(mColumns.Strings[cAmountColumn]));
              ADocIDs.Add(QuotedStr(mDocID));
              WaitWin.StepIt;
            end;
            mContext := '';
            AOS.Commit;
            mCommitted := True;
          finally
            if not mCommitted then begin
              ADocIDs.Clear;
              AOS.RollBack;
            end;
          end;
        finally
          WaitWin.Stop;
        end;
      finally
        mPayments.Free;
      end;
    finally
      mColumns.Free;
    end;
  except
    Result := mContext + ExceptionMessage;
    if Result = '' then
      Result := 'Import ostatních výdajů selhal.';
  end;
end;

procedure ImportMzdy(Sender: TComponent);
var
  mSite: TSiteForm;
  mObjectSpace: TNxCustomObjectSpace;
  mDocIDs: TStringList;
  mDocDate: TDateTime;
  mFileName, mQueueID, mError: string;
begin
  mSite := TComponent(Sender).DynSite;
  try
    mFileName := SelectPayrollFile(Sender);
    if mFileName = '' then
      Exit;
    if not SelectPayrollDocDate(mSite, mDocDate) then
      Exit;
    mObjectSpace := mSite.BaseObjectSpace;
    mQueueID := FindPayrollDocQueue(mObjectSpace);
    if NxIsEmptyOID(mQueueID) then begin
      NxShowMessage(cImportTitle, 'Aktivní řada ostatních výdajů „' + cPayrollDocQueue +
        '“ nebyla nalezena jednoznačně.', mdError, False, mSite);
      Exit;
    end;
    mDocIDs := TStringList.Create;
    try
      mError := ImportPayrollExpenses(mObjectSpace, mFileName, mQueueID, mDocDate, mDocIDs);
      if mError <> '' then begin
        NxShowMessage(cImportTitle, mError, mdError, False, mSite);
        Exit;
      end;
      if mDocIDs.Count > 0 then
        mSite.ShowSite(cExpenseSite, True, 'QueryByUserDynSQLCondition;A.ID in (' +
          mDocIDs.CommaText + ');Import mezd');
    finally
      mDocIDs.Free;
    end;
  except
    NxShowMessage(cImportTitle, ExceptionMessage, mdError, False, mSite);
  end;
end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  mBAction: TBasicAction;
begin
  mBAction := Self.GetNewAction;
  mBAction.ShowControl := True;
  mBAction.ShowMenuItem := True;
  mBAction.Name := 'actImportMzdy';
  mBAction.Caption := cImportTitle;
  mBAction.Category := 'tabList';
  mBAction.OnExecute := @ImportMzdy;
end;

begin
end.
