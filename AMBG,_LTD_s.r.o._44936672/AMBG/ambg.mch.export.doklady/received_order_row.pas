uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_ReceivedOrderRow(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
    mPeriod_ID: String;
  begin

    mLog.Append('  proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mPeriod_ID:= Mch_Export_Funkce_GetPeriodID(mObjectSpace, mPeriodCode);

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT RO.ID AS RO_ID, ' +
                '       RO2.ID AS RO2_ID, ' +
                '       RO2.BusTransaction_ID AS RO2_OBCH_PRIPAD, ' +
                '       RO2.BusProject_ID AS RO2_PROJEKT, ' +
                '       RO2.StoreCard_ID AS RO2_SKLADOVA_KARTA, ' +
                '       RO2.Store_ID AS RO2_SKLAD, ' +
                '       RO2.Quantity AS RO2_POCET_CELKEM, ' +
                '       RO2.DeliveredQuantity AS RO2_POCET_CERPANO, ' +
                '       (RO2.Quantity - RO2.DeliveredQuantity) AS RO2_POCET_NECERPANO, ' +
                '       RO2.LocalTAmountWithoutVat AS RO2_CENA_OBRAT_PC, ' +
                '       ((RO2.LocalTAmountWithoutVat / RO2.Quantity) * RO2.DeliveredQuantity) AS RO2_CENA_CERPANO_PC, ' +
                '       ((RO2.LocalTAmountWithoutVat / RO2.Quantity) * (RO2.Quantity - RO2.DeliveredQuantity)) AS RO2_CENA_NECERPANO_PC, ' +
                '       (SSC.PurchasePrice * SSC.PurchaseCurrRate) AS RO2_CENA_OBRAT_NC ' +
                'FROM ReceivedOrders RO ' +
                'LEFT JOIN ReceivedOrders2 RO2 ON (RO2.Parent_ID = RO.ID) ' +
                'LEFT JOIN Periods P ON (RO.Period_ID = P.ID) ' +
                'LEFT JOIN DocQueues DQ ON (RO.DocQueue_ID = DQ.ID) ' +
                'LEFT JOIN StoreSubCards SSC ON (SSC.Store_ID = RO2.Store_ID) AND (SSC.StoreCard_ID = RO2.StoreCard_ID) ' +

                'WHERE (RO.Period_ID = ' + QuotedStr(mPeriod_ID) + ') AND (RO2.RowType = 3)';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_ReceivedOrderRow(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName:= Mch_Export_Funkce_GetFileName('ReceivedOrderRow_Period_' + IntToStr(mPeriodCode), mFileNameDate);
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
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_OBCH_PRIPAD').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_SKLADOVA_KARTA').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_SKLAD').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_POCET_CELKEM').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_CENA_OBRAT_NC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_CENA_OBRAT_PC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_POCET_CERPANO').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_POCET_NECERPANO').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_CENA_CERPANO_PC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_CENA_NECERPANO_PC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RO2_PROJEKT').AsString);

            mCsv.Add(mRow);

            mData.Next();
          end;

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR1 + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_ReceivedOrderRow(var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName_1:= CONST_EXPORT_DIR1 + 'export_file_ReceivedOrderRow_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR1 + 'export_file_ReceivedOrderRow_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR2 + 'morel_static_data\document\' + 'export_file_ReceivedOrderRow_Period_' + IntToStr(mPeriodCode) + '_YYYY_MM_DD_part_001.csv';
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

        mHeader:= mHeader + 'ID objednavka prijata;';
        mHeader:= mHeader + 'ID objednavka prijata radek;';
        mHeader:= mHeader + 'ID obchodni pripad;';
        mHeader:= mHeader + 'ID skladove karty;';
        mHeader:= mHeader + 'ID skladu;';
        mHeader:= mHeader + 'Celkem KS;';
        mHeader:= mHeader + 'Obrat v NC;';
        mHeader:= mHeader + 'Obrat v PC;';
        mHeader:= mHeader + 'Cerpano KS;';
        mHeader:= mHeader + 'Necerpano KS;';
        mHeader:= mHeader + 'Cerpano v PC;';
        mHeader:= mHeader + 'Necerpano v PC;';
        mHeader:= mHeader + 'Projekt';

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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'ObjednavkyPrijate_Radky\Objednavky_prijate_detail_' + IntToStr(mPeriodCode) + '_export_file.csv';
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