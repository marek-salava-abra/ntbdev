uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_Store(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT S.ID AS S_ID, ' +
                '       S.Code AS S_CODE, ' +
                '       S.Name AS S_NAME, ' +
                '       DRD_STORE_TYPE.Name AS S_TYPE_NAME, ' +
                '       DRD_DEALER.Name AS S_DEALER_NAME, ' +
                '       UD_B.StringFieldValue AS S_LAST_INVENTURA_DATE, ' +
                '       F.Code AS F_CODE, ' +
                '       P.Code AS P_CODE ' +
                'FROM Stores S ' +
                'LEFT JOIN Firms AS F ON (S.X_CUSTOMER_ID = F.ID) ' +
                'LEFT JOIN UserData AS UD_A ON (UD_A.CLSID = ' + QuotedStr(CONST_STORE_DEALER_CLSID) + ') AND (UD_A.FieldCode = ' + QuotedStr(CONST_STORE_DEALER_FIELD) + ') AND (S.ID = UD_A.ID) ' +
                'LEFT JOIN DefRollData AS DRD_DEALER ON (UD_A.StringFieldValue = DRD_DEALER.ID COLLATE Czech_CS_AS) ' +
                'LEFT JOIN UserData AS UD_B ON (UD_B.CLSID = ' + QuotedStr(CONST_STORE_INVENTURA_CLSID) + ') AND (UD_B.FieldCode = ' + QuotedStr(CONST_STORE_INVENTURA_FIELD) + ') AND (S.ID = UD_B.ID) ' +
                'LEFT JOIN DefRollData AS DRD_STORE_TYPE ON (S.X_TYPE = DRD_STORE_TYPE.ID) ' +
                'LEFT JOIN Periods AS P ON (S.FirstOpenPeriod_ID = P.ID) ';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_Store(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String);
  var
    mFirmName: String;
    mFileName: String;
    i:         Integer;
    mCsv:      TStringList;
    mRow:      String;
    mRO_ID:    String;
  begin

    mLog.Append('  proces ukladani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFirmName:= Mch_Export_Funkce_GetFirmName();
    mLog.Append('    spolecnost:' + mFirmName);

    mFileName:= Mch_Export_Funkce_GetFileName('Store', mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mData.First();
    mCsv:= TStringList.Create();
    for i:= 0 to (mData.RecordCount() - 1) do
      begin
        mRow:= '';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(1)) + ';';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(2)) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_ID').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_CODE').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_TYPE_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_DEALER_NAME').AsString) + ';';
        if(mData.FieldByName('S_LAST_INVENTURA_DATE').AsString <> '') then
          mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('S_LAST_INVENTURA_DATE').AsString)) + ';'
        else
          mRow:= mRow + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('F_CODE').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('P_CODE').AsString);

        mCsv.Add(mRow);

        mData.Next();
      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_Store(var mLog: TStringList; mFileNameDate: String);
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

    mLog.Append('  proces slucovani  dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFileName_1:= CONST_EXPORT_DIR + 'export_file_Store_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR + 'export_file_Store_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR + 'morel_static_data\store\' + 'export_file_Store_YYYY_MM_DD_part_001.csv';
    NxCopyFile(mFileName_3, mFileName_1);

    if((FileExists(mFileName_1) = True) and (FileExists(mFileName_2) = True)) then
      begin
        mLog.Append('    soubory 001,002 existuji, proces slucovani mozno provest');

        mFileContent_1:= TStringList.Create();
        mFileContent_1.LoadFromFile(mFileName_1);

        mFileContent_2:= TStringList.Create();
        mFileContent_2.LoadFromFile(mFileName_2);

        mHeader:= '';
        mHeader:= mHeader + 'MOREL Eyewear s.r.o.;';
        mHeader:= mHeader + 'AMBG LTD S.r.o.;';

        mHeader:= mHeader + 'ID;';
        mHeader:= mHeader + 'Kod skladu;';
        mHeader:= mHeader + 'Název skladu;';
        mHeader:= mHeader + 'Typ skladu;';
        mHeader:= mHeader + 'Dealer;';
        mHeader:= mHeader + 'Datum inventury;';
        mHeader:= mHeader + 'Rezerva 1;';
        mHeader:= mHeader + 'Rezerva 2';

        mFileContent:= TStringList.Create();
        mFileContent.Add(mHeader);

        for i:= 0 to (mFileContent_1.Count() - 1) do
          begin
            mFileContent.Add(mFileContent_1[i]);
          end;
        for i:= 0 to (mFileContent_2.Count() - 1) do
          begin
            mFileContent.Add(mFileContent_2[i]);
          end;

        mFileName:= CONST_FINAL_EXPORT_DIR + 'Sklady_export_file.csv';
        mFileContent.SaveToFile(mFileName, TEncoding.ANSI);
        mLog.Append('    byl vygenerovan soubor: ' + mFileName);

        mLog.Append('    mazu castecne soubory');
        DeleteFile(mFileName_1);
        DeleteFile(mFileName_2);

        mFileContent_1.Free();
        mFileContent_2.Free();
        mFileContent.Free();

      end
    else if (FileExists(mFileName_1) = False) then
      begin
        mLog.Append('    soubor 001 stale neni vytvoren, neni mozne soubory sloucit');
      end
    else if (FileExists(mFileName_2) = False) then
      begin
        mLog.Append('    soubor 002 stale neni vytvoren, neni mozne soubory sloucit');
      end;

    mLog.Append('    proces slucovani  dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

  end;

begin
end.