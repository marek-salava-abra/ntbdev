procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actExportPricelist';
  mAction.Caption := '#Exportovat Ceník#';
  mAction.Hint := 'Exportuje ceník do CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ExportPricelist;
end;

procedure ExportPricelist(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mListCodes: TStringList;
  mListIDs: TStringList;
  mListData: TStringList;
  i, j: Integer;
  mHeader: String;
  mSQLCodes: String;
  mSQLIDs: String;
  mSQLData: String;
  mBO: TNxCustomBusinessObject;
  mSaveDlg: TSaveDialog;
  mfilepath: String;
  mCSVContent: TStringList;
  mCurrentSC: String;
  mCurrentCodes: array of String;
  mCurrentAmounts: array of Double;
  mStorecardID, mStorecardCode: String;
  mPriceID: String;
  mAmount: String;
  k: Integer;
  mLine: String;
  mParts: TStringList;
begin
  mSite := TComponent(Sender).BusRollSite;
  mOS := mSite.BaseObjectSpace;

  mListCodes := TStringList.Create;
  mListIDs := TStringList.Create;
  mListData := TStringList.Create;
  mCSVContent := TStringList.Create;
  mParts := TStringList.Create;
  try
    mSQLCodes := 'SELECT Code FROM pricedefinitions WHERE Hidden = ''N'' ORDER BY Code';
    mOS.SQLSelect(mSQLCodes, mListCodes);

    mHeader := 'Kód skladové karty;Název skl. karty';

    for i := 0 to mListCodes.Count - 1 do
    begin
      mHeader := mHeader + ';' + mListCodes.Strings[i];
    end;

    mSQLIDs := 'SELECT ID FROM pricedefinitions WHERE Hidden = ''N'' ORDER BY Code';
    mOS.SQLSelect(mSQLIDs, mListIDs);

    mBO := TBusRollSiteForm(mSite).CurrentObject;

    if Assigned(mBO) then
    begin
      mSaveDlg := TSaveDialog.Create(Sender);
      try
        mSaveDlg.Filter := 'CSV soubory (*.csv)|*.csv|Všechny soubory (*.*)|*.*';
        mSaveDlg.DefaultExt := '.csv';
        if mSaveDlg.Execute then
          mfilepath := mSaveDlg.FileName
        else
          Exit;
      finally
        mSaveDlg.Free;
      end;

      // Přidání hlavičky do CSV
      mCSVContent.Add(mHeader);

      // SQL dotaz pro data
      mSQLData := 'SELECT ' +
        'sc.code as storecard_code, ' +
        'sc.name as storecard_name, ' +
        'sp2.price_id, ' +
        'sp2.amount ' +
        'FROM storeprices sp ' +
        'JOIN storeprices2 sp2 ON sp.id = sp2.parent_id ' +
        'JOIN pricelistvalidities plv ON sp.pricelistvalidity_id = plv.id ' +
        'JOIN storecards sc ON sp.storecard_id = sc.id ' +
        'WHERE plv.parent_id = ''' + mBO.OID + ''' ' +
        'AND plv.validfromdate$date = ( ' +
        '  SELECT MAX(plv2.validfromdate$date) ' +
        '  FROM pricelistvalidities plv2 ' +
        '  JOIN storeprices sp_inner ON plv2.id = sp_inner.pricelistvalidity_id ' +
        '  WHERE sp_inner.storecard_id = sp.storecard_id ' +
        '  AND plv2.parent_id = ''' + mBO.OID + ''' ' +
        ') ' +
        'ORDER BY sc.code, sp2.price_id';

      mOS.SQLSelect(mSQLData, mListData);

      // Zpracování výsledků a vytvoření CSV řádků
      mCurrentSC := '';
      SetLength(mCurrentAmounts, mListIDs.Count);

      WaitWin.StartProgress('Generuji CSV...', '', mListData.Count);

      for i := 0 to mListData.Count - 1 do
      begin

        // Parsování řádku: storecard_id;storecard_code;price_id;amount
        mParts.Clear;
        mParts.Delimiter := ';';
        mParts.DelimitedText := mListData.Strings[i];

        if mParts.Count >= 4 then
        begin
          mStorecardID := mParts[0];
          mStorecardCode := mParts[1];
          mPriceID := mParts[2];
          mAmount := mParts[3];

          // Pokud se změnila skladová karta, ulož předchozí řádek
          if (mCurrentSC <> mStorecardID) and (mCurrentSC <> '') then
          begin
            mLine := mCurrentSC + ';' + mStorecardCode;
            for k := 0 to mListIDs.Count - 1 do
            begin
              mLine := mLine + ';' + FloatToStr(mCurrentAmounts[k]);
              mCurrentAmounts[k] := 0;
            end;
            mCSVContent.Add(mLine);
          end;

          mCurrentSC := mStorecardID;

          // Najdi index price_id v seznamu mListIDs
          for j := 0 to mListIDs.Count - 1 do
          begin
            if mListIDs.Strings[j] = mPriceID then
            begin
              mCurrentAmounts[j] := StrToFloatDef(mAmount, 0);
              Break;
            end;
          end;
        end;
        WaitWin.StepIt;
      end;

      // Ulož poslední řádek
      if mCurrentSC <> '' then
      begin
        mLine := mCurrentSC + ';' + mStorecardCode;
        for k := 0 to mListIDs.Count - 1 do
        begin
          mLine := mLine + ';' + FloatToStr(mCurrentAmounts[k]);
        end;
        mCSVContent.Add(mLine);
      end;

      WaitWin.Stop;

      // Uložení CSV do souboru
      mCSVContent.SaveToFile(mfilepath, TEncoding.ANSI);
      NxShowSimpleMessage('Export hotov: ' + mfilepath, mSite);
    end
    else
    begin
      NxShowSimpleMessage('není vybraný ceník', mSite);
      Exit;
    end;

  finally
    mListCodes.Free;
    mListIDs.Free;
    mListData.Free;
    mCSVContent.Free;
    mParts.Free;
  end;
end;

begin
end.