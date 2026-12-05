uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_IssuedInvoice(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
    mPeriod_ID: String;
  begin

    mLog.Append('  proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mPeriod_ID:= Mch_Export_Funkce_GetPeriodID(mObjectSpace, mPeriodCode);

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT II.ID AS II_ID, ' +
                '       DQ.Code AS DQ_CODE, ' +
                '       II.OrdNumber AS II_ORD_NUMBER, ' +
                '       P.Code AS P_CODE, ' +
                '       II.DocDate$Date AS II_DATUM, ' +
                '       II.VatAdmitDate$Date AS II_DATUM_PLNENI, ' +
                '       II.Firm_ID AS II_ZAKAZNIK_ID, ' +
                '       II.Country_ID AS II_ZEME_ID, ' +
                '       (II.LocalPaidAmount + II.LocalCreditAmount) AS II_ZAPLACENO, ' +
                '       (II.LocalAmount + II.LocalPaidCreditAmount - II.LocalPaidAmount - II.LocalCreditAmount) AS II_NEZAPLACENO, ' +
                '       PAY.II_PAYMENT_DATE AS II_DATUM_PLATBY, ' +
                '       II.LocalAmount AS II_OBRAT_PC_S_DPH, ' +
                '       II.LocalAmountWithoutVAT AS II_OBRAT_PC_BEZ_DPH, ' +
                '       II.Description AS II_DESC, ' +
                '       II.FirmOffice_ID AS II_FO_ID ' +
                'FROM IssuedInvoices II ' +
                'LEFT JOIN Periods P ON (II.Period_ID = P.ID) ' +
                'LEFT JOIN DocQueues DQ ON (II.DocQueue_ID = DQ.ID) ' +
                'LEFT JOIN ( ' +
                '              SELECT MAX(PFDW.DocDate$Date) AS II_PAYMENT_DATE, ' +
                '                     PFDW.PDocument_ID AS II_PAYMENT_DOC_ID ' +
                '              FROM PaymentsForDocument_VIEW PFDW ' +
                '              WHERE (PFDW.PDocumentType = ' +  QuotedStr('03') + ') ' +
                '              GROUP BY PFDW.PDocument_ID ' +
                ' ) AS PAY ON (PAY.II_PAYMENT_DOC_ID = II.ID) ' +
                'WHERE (II.Period_ID = ' + QuotedStr(mPeriod_ID) + ')';

    mSqlQuery:= 'SELECT MAX(FV_DATA.II_ID) AS II_ID, ' +
                '       MAX(FV_DATA.DQ_CODE) AS DQ_CODE, ' +
                '       MAX(FV_DATA.II_ORD_NUMBER) AS II_ORD_NUMBER, ' +
                '       MAX(FV_DATA.P_CODE) AS P_CODE, ' +
                '       MAX(FV_DATA.II_DATUM) AS II_DATUM, ' +
                '       MAX(FV_DATA.II_DATUM_PLNENI) AS II_DATUM_PLNENI, ' +
                '       MAX(FV_DATA.II_ZAKAZNIK_ID) AS II_ZAKAZNIK_ID, ' +
                '       MAX(FV_DATA.II_ZEME_ID) AS II_ZEME_ID, ' +
                '       MAX(FV_DATA.II_ZAPLACENO) AS II_ZAPLACENO, ' +
                '       MAX(FV_DATA.II_NEZAPLACENO) AS II_NEZAPLACENO, ' +
                '       MAX(FV_DATA.II_DATUM_PLATBY) AS II_DATUM_PLATBY, ' +
                '       MAX(FV_DATA.II_OBRAT_PC_S_DPH) AS II_OBRAT_PC_S_DPH, ' +
                '       MAX(FV_DATA.II_OBRAT_PC_BEZ_DPH) AS II_OBRAT_PC_BEZ_DPH, ' +
                '       MAX(FV_DATA.II_DESC) AS II_DESC, ' +
                '       SUM(BOD2.LocalTAmount) AS II_SKLADOVA_CENA_CELKEM, ' +
                '       MAX(FV_DATA.II_FO_ID) AS II_FO_ID ' +
                'FROM ' +
                '( ' + mSqlQuery + ') AS FV_DATA ' +
                'LEFT JOIN IssuedInvoices2 II2 ON (FV_DATA.II_ID = II2.Parent_ID) AND (II2.RowType = 3) ' +
                'LEFT JOIN StoreDocuments2 BOD2 ON (II2.ProvideRow_ID = BOD2.ID) ' +
                'GROUP BY FV_DATA.II_ID';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_IssuedInvoice(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName:= Mch_Export_Funkce_GetFileName('IssuedInvoice_Period_' + IntToStr(mPeriodCode), mFileNameDate);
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
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('DQ_CODE').AsString) + '-' +
                          Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_ORD_NUMBER').AsString) + '/' +
                          Mch_Export_Funkce_StringPrepare(mData.FieldByName('P_CODE').AsString) + ';';
            mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('II_DATUM').AsString)) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_ZAKAZNIK_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_SKLADOVA_CENA_CELKEM').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_ZEME_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_ZAPLACENO').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_NEZAPLACENO').AsString) + ';';
            mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('II_DATUM_PLATBY').AsString)) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_OBRAT_PC_BEZ_DPH').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_OBRAT_PC_S_DPH').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_DESC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_FO_ID').AsString) + ';';
            mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('II_DATUM_PLNENI').AsString));

            mCsv.Add(mRow);

            mData.Next();
          end;

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR1 + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_IssuedInvoice(var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName_1:= CONST_EXPORT_DIR1 + 'export_file_IssuedInvoice_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR1 + 'export_file_IssuedInvoice_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR2 + 'morel_static_data\document\' + 'export_file_IssuedInvoice_Period_' + IntToStr(mPeriodCode) + '_YYYY_MM_DD_part_001.csv';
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
        mHeader:= mHeader + 'Cislo dokladu;';
        mHeader:= mHeader + 'Datum;';
        mHeader:= mHeader + 'ID zakaznik;';
        mHeader:= mHeader + 'Skladová cena celkem;';
        mHeader:= mHeader + 'Země;';
        mHeader:= mHeader + 'Uhrazeno;';
        mHeader:= mHeader + 'Neuhrazeno;';
        mHeader:= mHeader + 'Datum poslední úhrady;';
        mHeader:= mHeader + 'Obrat v PC;';
        mHeader:= mHeader + 'Obrat v PC s DPH;';
        mHeader:= mHeader + 'Popis;';
        mHeader:= mHeader + 'Pobocka ID;';
        mHeader:= mHeader + 'Datum plneni';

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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'Faktury\Faktury_vydane_' + IntToStr(mPeriodCode) + '_export_file.csv';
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