uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_IssuedCreditNoteRow(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
    mPeriod_ID: String;
  begin

    mLog.Append('  proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mPeriod_ID:= Mch_Export_Funkce_GetPeriodID(mObjectSpace, mPeriodCode);

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT ICN.ID AS ICN_ID, ' +
                '       ICN2.ID AS ICN2_ID, ' +
                '       ICN2.StoreCard_ID AS ICN2_SKLADOVA_KARTA, ' +
                '       ICN2.Quantity AS ICN2_POCET_CELKEM, ' +
                '       II2.Parent_ID AS II_ID, ' +
                '       II2.ID AS II2_ID, ' +
                '       ICN2.BusTransaction_ID AS ICN2_OBCH_PRIPAD_ID, ' +
                '       ICN2.LocalTAmountWithoutVAT AS ICN2_OBRAT_PC, ' +
                '       ((BOD2.LocalTAmount / BOD2.Quantity) * II2.Quantity) AS BOD2_SKLADOVA_CENA ' +
                'FROM IssuedCreditNotes ICN ' +
                'LEFT JOIN IssuedCreditNotes2 ICN2 ON (ICN2.Parent_ID = ICN.ID) ' +
                'LEFT JOIN IssuedInvoices2 II2 ON (ICN2.RSource_ID = II2.ID) ' +
                'LEFT JOIN StoreDocuments2 BOD2 ON (II2.ProvideRow_ID = BOD2.ID) ' +
                'WHERE (ICN.Period_ID = ' + QuotedStr(mPeriod_ID) + ') AND (ICN2.RowType = 3)';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_IssuedCreditNoteRow(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName:= Mch_Export_Funkce_GetFileName('IssuedCreditNoteRow_Period_' + IntToStr(mPeriodCode), mFileNameDate);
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
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ICN_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ICN2_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ICN2_SKLADOVA_KARTA').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ICN2_POCET_CELKEM').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ICN2_OBCH_PRIPAD_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II2_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('ICN2_OBRAT_PC').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('BOD2_SKLADOVA_CENA').AsString);

            mCsv.Add(mRow);

            mData.Next();
          end;

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR1 + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat ( ' + IntToStr(mPeriodCode) + ' ) byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_IssuedCreditNoteRow(var mLog: TStringList; mFileNameDate: String; mPeriodCode: Integer);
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

    mFileName_1:= CONST_EXPORT_DIR1 + 'export_file_IssuedCreditNoteRow_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR1 + 'export_file_IssuedCreditNoteRow_Period_' + IntToStr(mPeriodCode) + '_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR2 + 'morel_static_data\document\' + 'export_file_IssuedCreditNoteRow_Period_' + IntToStr(mPeriodCode) + '_YYYY_MM_DD_part_001.csv';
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

        mHeader:= mHeader + 'ID dobropis fv;';
        mHeader:= mHeader + 'ID dobropis fv radek;';
        mHeader:= mHeader + 'ID skladove karty;';
        mHeader:= mHeader + 'Celkem KS;';
        mHeader:= mHeader + 'ID faktury;';
        mHeader:= mHeader + 'ID Obchodní případ;';
        mHeader:= mHeader + 'ID Faktura řádek;';
        mHeader:= mHeader + 'Obrat v PC;';
        mHeader:= mHeader + 'Skladová cena řádku';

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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'Dobropisy_Radky\Dobropisy_faktur_vydanych_detail_' + IntToStr(mPeriodCode) + '_export_file.csv';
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