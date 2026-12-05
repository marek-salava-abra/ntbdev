uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_IssuedInvoiceRow(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
    mPeriod_ID: String;
  begin

    mLog.Append('  proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mPeriod_ID:= Mch_Export_Funkce_GetPeriodID(mObjectSpace, mPeriodCode);

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT II.ID AS II_ID, ' +
                '       II2.ID AS II2_ID, ' +
                '       II2.StoreCard_ID AS II2_SKLADOVA_KARTA, ' +
                '       II2.Store_ID AS II2_SKLAD, ' +
                '       II2.BusTransaction_ID AS II2_OBCH_PRIPAD, ' +
                '       II2.BusProject_ID AS II2_PROJEKT, ' +
                '       II2.Quantity AS II2_POCET_CELKEM, ' +
                '       (SSC.PurchasePrice * SSC.PurchaseCurrRate) AS II2_CENA_OBRAT_NC, ' +
                '       II2.LocalTAmountWithoutVat AS II2_CENA_OBRAT_PC, ' +
                '       II2.LocalTAmount AS II2_CENA_OBRAT_PC_S_DPH, ' +
                '       (II2.UnitPrice * (1.00 - (0.01 * II2.RowDiscount))) AS II2_CENA_PC_KS, ' +
                '       II2.ProvideRow_ID AS II2_DODACI_LIST_RADEK_ID, ' +
                '       ((BOD2.LocalTAmount / BOD2.Quantity) * II2.Quantity) AS BOD2_SKLADOVA_CENA, ' +
                '       II2.RowDiscount AS II2_SLEVA_RADEK ' +
                'FROM IssuedInvoices II ' +
                'LEFT JOIN IssuedInvoices2 II2 ON (II2.Parent_ID = II.ID) ' +
                'LEFT JOIN StoreDocuments2 BOD2 ON (II2.ProvideRow_ID = BOD2.ID) ' +
                'LEFT JOIN Periods P ON (II.Period_ID = P.ID) ' +
                'LEFT JOIN DocQueues DQ ON (II.DocQueue_ID = DQ.ID) ' +
                'LEFT JOIN StoreSubCards SSC ON (SSC.Store_ID = II2.Store_ID) AND (SSC.StoreCard_ID = II2.StoreCard_ID) ' +
                'WHERE (II.Period_ID = ' + QuotedStr(mPeriod_ID) + ') AND (II2.RowType = 3)';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_IssuedInvoiceRow(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName:= Mch_Export_Funkce_GetFileName('IssuedInvoiceRow_Period_' + IntToStr(mPeriodCode), mFileNameDate);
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
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_SKLADOVA_KARTA').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_SKLAD').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_OBCH_PRIPAD').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_POCET_CELKEM').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_CENA_OBRAT_NC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_CENA_OBRAT_PC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('BOD2_SKLADOVA_CENA').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_CENA_PC_KS').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_CENA_OBRAT_PC_S_DPH').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_DODACI_LIST_RADEK_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_PROJEKT').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_SLEVA_RADEK').AsString);
            mCsv.Add(mRow);

            mData.Next();
          end;

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR1 + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_IssuedInvoiceRow(var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName_1:= CONST_EXPORT_DIR1 + 'export_file_IssuedInvoiceRow_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR1 + 'export_file_IssuedInvoiceRow_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR2 + 'morel_static_data\document\' + 'export_file_IssuedInvoiceRow_Period_' + IntToStr(mPeriodCode) + '_YYYY_MM_DD_part_001.csv';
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

        mHeader:= mHeader + 'ID faktura vydana;';
        mHeader:= mHeader + 'ID faktura vydana radek;';
        mHeader:= mHeader + 'ID skladove karty;';
        mHeader:= mHeader + 'ID skladu;';
        mHeader:= mHeader + 'ID obchodni pripad;';
        mHeader:= mHeader + 'Celkem KS;';
        mHeader:= mHeader + 'Obrat v NC;';
        mHeader:= mHeader + 'Obrat v PC;';
        mHeader:= mHeader + 'Skladová cena řádku;';
        mHeader:= mHeader + 'Obrat v PC/KS;';
        mHeader:= mHeader + 'Obrat v PC s DPH;';
        mHeader:= mHeader + 'ID dodaci list radek;';
        mHeader:= mHeader + 'Projekt;';
        mHeader:= mHeader + 'Řádková sleva';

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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'Faktury_Radky\Faktury_vydane_detail_' + IntToStr(mPeriodCode) + '_export_file.csv';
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