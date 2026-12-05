uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_ReceivedOrder(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
    mPeriod_ID: String;
  begin

    mLog.Append('  proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mPeriod_ID:= Mch_Export_Funkce_GetPeriodID(mObjectSpace, mPeriodCode);

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT RO.ID AS RO_ID, ' +
                '       DQ.Code AS DQ_CODE, ' +
                '       RO.OrdNumber AS RO_ORD_NUMBER, ' +
                '       P.Code AS P_CODE, ' +
                '       RO.DocDate$Date AS RO_DATUM, ' +
                '       IIF(RO.IsAvailableForDelivery = ''A'',''ANO'',''NE'') AS RO_CERPATELNY, ' +
                '       RO.Firm_ID AS RO_ZAKAZNIK_ID, ' +
                '       RO.X_DuvodNezpracovani AS RO_DUVOD, ' +
                '       IIF(RO.Closed = ''A'',''ANO'',''NE'') AS RO_VYRIZENO, ' +
                '       RO.CreatedBy_ID AS RO_VYTVORIL_ID, ' +
                '       RO.CorrectedBy_ID AS RO_OPRAVIL_ID, ' +
                '       RO.LocalAmount AS RO_CENA_S_DPH ' +
                'FROM ReceivedOrders RO ' +
                'LEFT JOIN Periods P ON (RO.Period_ID = P.ID) ' +
                'LEFT JOIN DocQueues DQ ON (RO.DocQueue_ID = DQ.ID) ' +
                'WHERE (RO.Period_ID = ' + QuotedStr(mPeriod_ID) + ')';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_ReceivedOrder(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName:= Mch_Export_Funkce_GetFileName('ReceivedOrder_Period_' + IntToStr(mPeriodCode), mFileNameDate);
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
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('DQ_CODE').AsString) + '-' +
                          Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_ORD_NUMBER').AsString) + '/' +
                          Mch_Export_Funkce_StringPrepare(mData.FieldByName('P_CODE').AsString) + ';';
            mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('RO_DATUM').AsString)) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_CERPATELNY').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_ZAKAZNIK_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_DUVOD').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_VYRIZENO').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_VYTVORIL_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_OPRAVIL_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO_CENA_S_DPH').AsString);

            mCsv.Add(mRow);

            mData.Next();
          end;

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR1 + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_ReceivedOrder(var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName_1:= CONST_EXPORT_DIR1 + 'export_file_ReceivedOrder_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR1 + 'export_file_ReceivedOrder_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR2 + 'morel_static_data\document\' + 'export_file_ReceivedOrder_Period_' + IntToStr(mPeriodCode) + '_YYYY_MM_DD_part_001.csv';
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
        mHeader:= mHeader + 'Cislo objednavky;';
        mHeader:= mHeader + 'Datum;';
        mHeader:= mHeader + 'Cerpatelnost;';
        mHeader:= mHeader + 'ID zakaznik;';
        mHeader:= mHeader + 'Duvod;';
        mHeader:= mHeader + 'Vyrizeni;';
        mHeader:= mHeader + 'ID vytvoril;';
        mHeader:= mHeader + 'ID opravil;';
        mHeader:= mHeader + 'Cena celkem s DPH';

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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'ObjednavkyPrijate\Objednavky_prijate_' + IntToStr(mPeriodCode) + '_export_file.csv';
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

    mLog.Append('    proces slucovani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

  end;

begin
end.