uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_ReceivedOrder(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT DQ.Code AS DQ_CODE, ' +
                '       RO.OrdNumber AS RO_ORD_NUMBER, ' +
                '       P.Code AS P_CODE, ' +
                '       RO.X_DuvodNezpracovani AS RO_X_DUVOD_NEZPRACOVANI, ' +
                '       RO.Closed AS RO_CLOSED ' +
                'FROM ReceivedOrders RO ' +
                'LEFT JOIN Periods AS P ON (RO.Period_ID = P.ID) ' +
                'LEFT JOIN DocQueues AS DQ ON (RO.DocQueue_ID = DQ.ID) ' +
                'WHERE (RO.DocDate$DATE >= ' + CONST_START_DATE_REPORT + ')';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;

  end;

procedure Mch_Export_Funkce_SaveData_ReceivedOrder(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String);
  var
    mFirmName: String;
    mFileName: String;
    i:         Integer;
    mCsv:      TStringList;
    mRow:      String;
    mRO_ID:    String;
    mClosed:   String;
  begin

    mLog.Append('  proces ukladani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFirmName:= Mch_Export_Funkce_GetFirmName();
    mLog.Append('    spolecnost:' + mFirmName);

    mFileName:= Mch_Export_Funkce_GetFileName('ReceivedOrder', mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mData.First();
    mCsv:= TStringList.Create();
    for i:= 0 to (mData.RecordCount() - 1) do
      begin

        mClosed:= 'Nevyřízeno';
        if(mData.FieldByName('RO_CLOSED').AsString = 'A') then mClosed:= 'Vyřízeno';

        mRow:= '';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(1)) + ';';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(2)) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('DQ_CODE').AsString) + '-' +
                      Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_ORD_NUMBER').AsString) + '/' +
                      Mch_Export_Funkce_StringPrepare(mData.FieldByName('P_CODE').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_X_DUVOD_NEZPRACOVANI').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mClosed) + ';';

        mCsv.Add(mRow);

        mData.Next();
      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

  end;

procedure Mch_Export_Funkce_ImplodeFiles_ReceivedOrder(var mLog: TStringList; mFileNameDate: String);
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

    mFileName_1:= CONST_EXPORT_DIR + 'export_file_ReceivedOrder_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR + 'export_file_ReceivedOrder_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR + 'morel_static_data\store\' + 'export_file_ReceivedOrder_YYYY_MM_DD_part_001.csv';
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
        mHeader:= mHeader + 'Číslo objednávky;';
        mHeader:= mHeader + 'Důvod nezpracování;';
        mHeader:= mHeader + 'Rezerva 1;';
        mHeader:= mHeader + 'Rezerva 2;';
        mHeader:= mHeader + 'Rezerva 3;';
        mHeader:= mHeader + 'Rezerva 4;';
        mHeader:= mHeader + 'Rezerva 5;';
        mHeader:= mHeader + 'Rezerva 6;';
        mHeader:= mHeader + 'Rezerva 7;';
        mHeader:= mHeader + 'Rezerva 8;';
        mHeader:= mHeader + 'Rezerva 9;';
        mHeader:= mHeader + 'Rezerva 10';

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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'ObjednavkyPrijate_export_file.csv';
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