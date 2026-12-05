uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
    mPeriod_ID: String;
  begin

    mLog.Append('  proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mPeriod_ID:= Mch_Export_Funkce_GetPeriodID(mObjectSpace, mPeriodCode);

    mSqlResult:= TMemoryDataSet.Create(nil);

    mSqlQuery:= 'SELECT ' +
                '       F.Name AS F_NAME, ' +
                '       SD.DocDate$DATE AS DOC_DATE, ' +
                '       DT.NAME AS DOC_TYPE, ' +
                '       P.Code AS P_CODE, ' +
                '       DQ.CODE AS DQ_CODE, ' +
                '       SD.OrdNumber AS DOC_NUMBER, ' +
                '       S.Code AS S_CODE, ' +
                '       S.ID AS S_ID, ' +
                '       SU.Name AS CREATOR, ' +
                '       SU.ID AS CREATOR_ID, ' +
                '       SC.Code AS SC_CODE, ' +
                '       SC.ID AS SC_ID, ' +
                '       IIF(SD.DocumentType IN (' + CONST_TRANSFER_PLUS_QUANTITY_LIST + '), SD2.Quantity, -1 * SD2.Quantity) AS ROW_QUANTITY, ' +
                '       (SD2.LocalTAmount / SD2.Quantity) AS ROW_UNIT_PRICE, ' +
                '       SD2.LocalTAmount AS ROW_PRICE ' +
                'FROM StoreDocuments SD ' +
                'LEFT JOIN Firms AS F ON (SD.Firm_ID = F.ID) ' +
                'LEFT JOIN DocumentTypes AS DT ON (SD.DocumentType = DT.CODE COLLATE Czech_CS_AS) ' +
                'LEFT JOIN Periods AS P ON (SD.Period_ID = P.ID) ' +
                'LEFT JOIN DocQueues AS DQ ON (SD.DocQueue_ID = DQ.ID) ' +
                'LEFT JOIN SecurityUsers AS SU ON (SU.ID = SD.CreatedBy_ID) ' +
                'LEFT JOIN StoreDocuments2 AS SD2 ON (SD.ID = SD2.Parent_ID) ' +
                'LEFT JOIN Stores AS S ON (SD2.Store_ID = S.ID) ' +
                'LEFT JOIN StoreCards AS SC ON (SD2.StoreCard_ID = SC.ID) ' +
                'WHERE (SD.DocumentType IN (' + CONST_TRANSFER_ALL_LIST + ')) ' +
                '      AND ' +
                '      (SD.DocDate$DATE >= ' + CONST_START_DATE_REPORT + ') ' +
                '      AND ' +
                '      (SD2.Quantity > 0) ' +
                '      AND ' +
                '      (SD.Period_ID = ' + QuotedStr(mPeriod_ID) + ')';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_StoreCardTransfer(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
  var
    mFirmName: String;
    mFileName: String;
    i:         Integer;
    mCsv:      TStringList;
    mRow:      String;
    mRO_ID:    String;
  begin

    mLog.Append('  proces ukladani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFirmName:= Mch_Export_Funkce_GetFirmName();
    mLog.Append('    spolecnost:' + mFirmName);

    mFileName:= Mch_Export_Funkce_GetFileName('Transfer_Period_' + IntToStr(mPeriodCode), mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mCsv:= TStringList.Create();

    if(mData.RecordCount() > 0) then
      begin

        mData.First();

        for i:= 0 to (mData.RecordCount() - 1) do
          begin
            mRow:= '';
            mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(1)) + ';';
            mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(2)) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('F_NAME').AsString) + ';';
            mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('DOC_DATE').AsString)) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('DOC_TYPE').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('DQ_CODE').AsString) + '-' +
                          Mch_Export_Funkce_StringPrepare(mData.FieldByName('DOC_NUMBER').AsString) + '/' +
                          Mch_Export_Funkce_StringPrepare(mData.FieldByName('P_CODE').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('CREATOR_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ROW_QUANTITY').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ROW_UNIT_PRICE').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ROW_PRICE').AsString) + ';';
            mRow:= mRow + ';';

            mCsv.Add(mRow);

            mData.Next();
          end;

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName, TEncoding.ANSI);

    mLog.Append('    proces ukladani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
  var
    mFileName_1: String;
    mFileName_2: String;
    mFileName_3: String;
    mFileName: String;
    mFileContent_1: TStringList;
    mFileContent_2: TStringList;
    mFileContent: TStringList;
    mHeader: String;
    i: Integer;
  begin

    mLog.Append('  proces slucovani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFileName_1:= CONST_EXPORT_DIR + 'export_file_Transfer_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR + 'export_file_Transfer_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR + 'morel_static_data\store\' + 'export_file_Transfer_Period_' + IntToStr(mPeriodCode) + '_YYYY_MM_DD_part_001.csv';
    NxCopyFile(mFileName_3, mFileName_1);

    if((FileExists(mFileName_1) = True) and (FileExists(mFileName_2) = True)) then
      begin
        mLog.Append('    soubory 001,002 existuji, proces slucovani mozno provest');

        mHeader:= '';
        mHeader:= mHeader + 'MOREL Eyewear s.r.o.;';
        mHeader:= mHeader + 'AMBG LTD S.r.o.;';
        mHeader:= mHeader + 'Firma;';
        mHeader:= mHeader + 'Datum dokladu;';
        mHeader:= mHeader + 'Druh dokladu;';
        mHeader:= mHeader + 'Číslo dokladu;';
        mHeader:= mHeader + 'ID skladu;';
        mHeader:= mHeader + 'ID uživatele;';
        mHeader:= mHeader + 'ID výrobku;';
        mHeader:= mHeader + 'Počet ks;';
        mHeader:= mHeader + 'Nákupní cena ks na dokladu;';
        mHeader:= mHeader + 'Hodnota dokladu v skladových cenách;';
        mHeader:= mHeader + 'Rezerva 1;';
        mHeader:= mHeader + 'Rezerva 2';

        mFileContent:= TStringList.Create();
        mFileContent.Add(mHeader);

        mFileContent_1:= TStringList.Create();
        mFileContent_1.LoadFromFile(mFileName_1);
        for i:= 0 to (mFileContent_1.Count() - 1) do
          begin
            mFileContent.Add(mFileContent_1[i]);
          end;
        mFileContent_1.Free();
        DeleteFile(mFileName_1);

        mFileContent_2:= TStringList.Create();
        mFileContent_2.LoadFromFile(mFileName_2);
        for i:= 0 to (mFileContent_2.Count() - 1) do
          begin
            mFileContent.Add(mFileContent_2[i]);
          end;
        mFileContent_2.Free();
        DeleteFile(mFileName_2);

        mFileName:= CONST_FINAL_EXPORT_DIR + 'SkladovePohyby\' + 'SkladovePohyby_' + IntToStr(mPeriodCode) + '_export_file.csv';
        mFileContent.SaveToFile(mFileName, TEncoding.ANSI);
        mFileContent.Free();
        mLog.Append('    byl vygenerovan soubor: ' + mFileName);

        mLog.Append('    mazu castecne soubory');

      end
    else if (FileExists(mFileName_1) = False) then
      begin
        mLog.Append('    soubor 001 stale neni vytvoren, neni mozne soubory sloucit');
      end
    else if (FileExists(mFileName_2) = False) then
      begin
        mLog.Append('    soubor 002 stale neni vytvoren, neni mozne soubory sloucit');
      end;

    mLog.Append('    proces slucovani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

  end;

begin
end.