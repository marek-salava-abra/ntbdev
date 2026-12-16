function ImportXmlValue(ARow: Variant; ATag: string): string;
var
  mNodes, mNode: Variant;
begin
  Result := '';
  mNodes := ARow.selectNodes(ATag);
  if mNodes.length = 0 then
    Exit;
  mNode := mNodes.item(0);
  Result := Trim(mNode.text);
end;

function LoadPayrollXml(AXml: Variant; AFileName: string): Boolean;
var
  mStream, mXmlText: Variant;
  mHeader: string;
  mDeclarationEnd: Integer;
begin
  // Export VFP uvádí Windows-1252, ale české texty zapisuje ve Windows-1250.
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

function FindImportReferenceID(AObjectSpace: TNxCustomObjectSpace; ATable, ACondition: string): string;
begin
  Result := AObjectSpace.SQLSelectFirstAsString(
    'SELECT MIN(ID) FROM ' + ATable + ' WHERE Hidden = ''N'' AND (' + ACondition +
    ') HAVING COUNT(*) = 1', '');
  if NxIsEmptyOID(Result) then
    Result := '';
end;

function StageImportReference(AObjectSpace: TNxCustomObjectSpace; AColumns: TStringList;
  ATable, ACondition, ADescription: string): string;
var
  mID: string;
begin
  Result := '';
  mID := FindImportReferenceID(AObjectSpace, ATable, ACondition);
  if mID = '' then
    Result := ADescription + ' chybí nebo není jednoznačný.'
  else
    AColumns.Add(mID);
end;

function ImportPayroll(ASite: TDynSiteForm; Sender: TComponent): string;
const
  cDebitAccount = 0;
  cCreditAccount = 1;
  cDivision = 2;
  cProject = 3;
  cText = 4;
  cAmount = 5;
var
  mObjectSpace: TNxCustomObjectSpace;
  mRowsGrid: TMultiGrid;
  mRowsDataSet: TNxRowsObjectDataSet;
  mRow: TNxCustomBusinessObject;
  mOpenDialog: TOpenDialog;
  mXml, mXmlRows, mXmlRow, mParseError, mTextNodes, mTextNode: Variant;
  mColumns, mImportLines: TStringList;
  mIndex, mCount: Integer;
  mDebitCode, mCreditCode, mDivisionCode, mProjectCode, mAmountText: string;
  mFileName, mErrorLine, mErrorReason: string;
  mAmount: Extended;
begin
  Result := '';
  if not ASite.Edit then begin
    Result := 'Pro import mezd otevřete interní doklad k opravě.';
    Exit;
  end;

  mRowsGrid := TMultiGrid(ASite.FindChildControl('tabRows.grdRows'));
  if not Assigned(mRowsGrid) then begin
    Result := 'Mřížka řádků interního dokladu není dostupná.';
    Exit;
  end;
  if not Assigned(mRowsGrid.DataSource) then begin
    Result := 'Zdroj dat řádků interního dokladu není dostupný.';
    Exit;
  end;
  mRowsDataSet := TNxRowsObjectDataSet(mRowsGrid.DataSource.DataSet);
  if not Assigned(mRowsDataSet) then begin
    Result := 'Dataset řádků interního dokladu není dostupný.';
    Exit;
  end;
  NxCheckBrowseMode(mRowsDataSet);

  mOpenDialog := TOpenDialog.Create(Sender);
  try
    mOpenDialog.Title := 'Import mezd';
    mOpenDialog.Filter := 'Soubory XML (*.xml)|*.xml';
    mOpenDialog.FileName := 'UCTO_MZD.XML';
    if not mOpenDialog.Execute then
      Exit;
    mFileName := mOpenDialog.FileName;
  finally
    mOpenDialog.Free;
  end;
  if not FileExists(mFileName) then begin
    Result := 'Soubor pro import mezd nebyl nalezen. ' + mFileName;
    Exit;
  end;
  mXml := CreateOleObject('Msxml2.DOMDocument.6.0');
  mXml.async := False;
  if not LoadPayrollXml(mXml, mFileName) then begin
    mParseError := mXml.parseError;
    mErrorLine := VarToStr(mParseError.line);
    mErrorReason := Trim(VarToStr(mParseError.reason));
    Result := Format('Načtení XML selhalo na řádku %s. %s', [mErrorLine, mErrorReason]);
    Exit;
  end;
  mXmlRows := mXml.selectNodes('/VFPData/q_exp');
  mCount := mXmlRows.length;
  if mCount = 0 then begin
    Result := 'XML neobsahuje žádné řádky VFPData/q_exp.';
    Exit;
  end;

  mObjectSpace := ASite.BaseObjectSpace;
  mColumns := TStringList.Create;
  try
    mColumns.Delimiter := ';';
    mColumns.StrictDelimiter := True;
    mImportLines := TStringList.Create;
    try
      WaitWin.StartProgress('Import mezd', '', 2 * mCount);
      try
        for mIndex := 0 to mCount - 1 do begin
          WaitWin.ChangeText(Format('Kontrola řádku %s / %s', [IntToStr(mIndex + 1), IntToStr(mCount)]));
          mXmlRow := mXmlRows.item(mIndex);
          try
            mDebitCode := ImportXmlValue(mXmlRow, 'md');
            mCreditCode := ImportXmlValue(mXmlRow, 'dal');
            mDivisionCode := ImportXmlValue(mXmlRow, 'stkod');
            mProjectCode := ImportXmlValue(mXmlRow, 'zkkod');
            mAmountText := ImportXmlValue(mXmlRow, 'celkem');
            mTextNodes := mXmlRow.selectNodes('popis');
            if (mDebitCode = '') or (mCreditCode = '') or (mDivisionCode = '') or (mAmountText = '') then
              mErrorReason := 'Tagy md, dal, stkod a celkem musí být vyplněné.'
            else if mTextNodes.length = 0 then
              mErrorReason := 'Chybí XML tag <popis>.'
            else begin
              mAmount := NxIBStrToFloat(mAmountText);
              mDivisionCode := IntToStr(StrToInt(mDivisionCode));
              mColumns.Clear;
              mErrorReason := StageImportReference(mObjectSpace, mColumns, 'Accounts',
                'Code = ' + QuotedStr(mDebitCode), 'Účet MD ' + mDebitCode);
              if mErrorReason = '' then
                mErrorReason := StageImportReference(mObjectSpace, mColumns, 'Accounts',
                  'Code = ' + QuotedStr(mCreditCode), 'Účet Dal ' + mCreditCode);
              if mErrorReason = '' then
                mErrorReason := StageImportReference(mObjectSpace, mColumns, 'Divisions',
                  'Name LIKE ' + QuotedStr('%(' + mDivisionCode + ')%'), 'Středisko pro stkod ' + mDivisionCode);
              if mErrorReason = '' then begin
                if (mProjectCode = '') or (mProjectCode = '0') then
                  mColumns.Add('')
                else begin
                  mProjectCode := IntToStr(StrToInt(mProjectCode));
                  mErrorReason := StageImportReference(mObjectSpace, mColumns, 'BusProjects',
                    'Name LIKE ' + QuotedStr('%(' + mProjectCode + ')%'),
                    'Projekt s číslem (' + mProjectCode + ') v názvu');
                end;
              end;
              if mErrorReason = '' then begin
                mTextNode := mTextNodes.item(0);
                mColumns.Add(Trim(mTextNode.text));
                mColumns.Add(NxFloatToIBStr(mAmount));
                mImportLines.Add(mColumns.DelimitedText);
              end;
            end;
          except
            mErrorReason := ExceptionMessage;
            if mErrorReason = '' then
              mErrorReason := 'Kontrola řádku selhala.';
          end;
          if mErrorReason <> '' then begin
            Result := Format('Řádek XML %s. %s', [IntToStr(mIndex + 1), mErrorReason]);
            Exit;
          end;
          WaitWin.StepIt;
        end;

        mRowsDataSet.DisableControls;
        try
          for mIndex := 0 to mCount - 1 do begin
            WaitWin.ChangeText(Format('Vkládání řádku %s / %s', [IntToStr(mIndex + 1), IntToStr(mCount)]));
            mColumns.DelimitedText := mImportLines.Strings[mIndex];
            mAmount := NxIBStrToFloat(mColumns.Strings[cAmount]);
            try
              mRow := mRowsDataSet.CreateBusinessObject;
              try
                mRow.Prefill;
                mRow.SetFieldValueAsString('DebitAccount_ID', mColumns.Strings[cDebitAccount]);
                mRow.SetFieldValueAsString('CreditAccount_ID', mColumns.Strings[cCreditAccount]);
                mRow.SetFieldValueAsString('DebitDivision_ID', mColumns.Strings[cDivision]);
                mRow.SetFieldValueAsString('CreditDivision_ID', mColumns.Strings[cDivision]);
                mRow.SetFieldValueAsString('DebitBusProject_ID', mColumns.Strings[cProject]);
                mRow.SetFieldValueAsString('CreditBusProject_ID', mColumns.Strings[cProject]);
                mRow.SetFieldValueAsString('Text', mColumns.Strings[cText]);
                mRow.SetFieldValueAsFloat('TAmount', mAmount);
                mRow.SetFieldValueAsFloat('LocalTAmount', mAmount);
              finally
                mRow.Free;
              end;
            except
              Result := Format('Chyba při vkládání řádku XML %s. %s',
                [IntToStr(mIndex + 1), ExceptionMessage]);
              Exit;
            end;
            WaitWin.StepIt;
          end;
        finally
          try
            ASite.ActiveDataSet.UpdateFields;
            mRowsDataSet.RefreshAndRestoreLastSelectedItem;
          finally
            mRowsDataSet.EnableControls;
          end;
        end;
      finally
        WaitWin.Stop;
      end;
    finally
      mImportLines.Free;
    end;
  finally
    mColumns.Free;
  end;
end;

procedure ImportMzdy(Sender: TComponent);
var
  mSite: TDynSiteForm;
  mError: string;
begin
  mSite := TDynSiteForm(TComponent(Sender).DynSite);
  try
    mError := ImportPayroll(mSite, Sender);
  except
    mError := ExceptionMessage;
  end;
  if mError <> '' then
    NxShowMessage('Import mezd', mError, mdError, False, mSite);
end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  mBAction: TBasicAction;
begin
  mBAction := Self.GetNewAction;
  mBAction.ShowControl := True;
  mBAction.ShowMenuItem := True;
  mBAction.Name := 'actImportMzdy';
  mBAction.Caption := 'Import mezd';
  mBAction.Category := 'tabDetail';
  mBAction.OnExecute := @ImportMzdy;
end;

begin
end.
