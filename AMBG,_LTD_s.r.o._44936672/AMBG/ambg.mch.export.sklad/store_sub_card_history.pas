uses 'konstanty', 'funkce';

{
CREATE TABLE AMBG_STORE_SUB_CARD_MOTH_AVG_DATA (
    STORE_ID varchar(10)  COLLATE Czech_CS_AS,
    STORE_CARD_ID varchar(10) COLLATE Czech_CS_AS,
    ROK integer,
    MESIC integer,
    DEN integer,
    AVG_COUNT integer,
    AVG_PRICE integer
);

CREATE INDEX idx_store_id ON AMBG_STORE_SUB_CARD_MOTH_AVG_DATA (STORE_ID);
CREATE INDEX idx_store_card_id ON AMBG_STORE_SUB_CARD_MOTH_AVG_DATA (STORE_CARD_ID);
}

function Mch_Export_Funkce_GetData_StoreSubCard_History(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList;): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT SC.Code AS SC_CODE, ' +
                '       S.Code AS S_CODE, ' +
                '       H_DATA.ROK AS H_ROK, ' +
                '       H_DATA.MESIC AS H_MESIC, ' +
                '       H_DATA.AVG_COUNT AS H_AVG_COUNT, ' +
                '       H_DATA.AVG_PRICE AS H_AVG_PRICE ' +
                'FROM AMBG_STORE_SUB_CARD_MOTH_AVG_DATA H_DATA ' +
                'LEFT JOIN Stores S ON (H_DATA.STORE_ID = S.ID) ' +
                'LEFT JOIN StoreCards SC ON (H_DATA.STORE_CARD_ID = SC.ID) ';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_StoreSubCard_History(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String);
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

    mFileName:= Mch_Export_Funkce_GetFileName('StoreSubCardHistory', mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mData.First();
    mCsv:= TStringList.Create();
    for i:= 0 to (mData.RecordCount() - 1) do
      begin
        mRow:= '';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(1)) + ';';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(2)) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_CODE').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_CODE').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('H_ROK').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('H_MESIC').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('H_AVG_COUNT').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('H_AVG_PRICE').AsString) + ';';
        mRow:= mRow + ';';

        mCsv.Add(mRow);

        mData.Next();
      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_StoreSubCard_History(var mLog: TStringList; mFileNameDate: String);
  var
    mFileName_1: String;
    mFileName_2: String;
    mFileName: String;
    mFileContent_1: TStringList;
    mFileContent_2: TStringList;
    mFileContent: TStringList;
    mHeader: String;
    i: Integer;
  begin

    mLog.Append('  proces slucovani  dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFileName_1:= CONST_EXPORT_DIR + 'export_file_StoreSubCardHistory_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR + 'export_file_StoreSubCardHistory_' + mFileNameDate + '_part_002.csv';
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
        mHeader:= mHeader + 'Kod výrobku;';
        mHeader:= mHeader + 'Kod skladu;';
        mHeader:= mHeader + 'Rok;';
        mHeader:= mHeader + 'Měsíc;';
        mHeader:= mHeader + 'Průměrná skladová zásoba ks;';
        mHeader:= mHeader + 'Průměrná celková skladová cena;';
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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'DilciSkladoveKartyMesicniPrumery_export_file.csv';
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

procedure Mch_Export_Funkce_CalculateData_StoreSubCard_History(mObjectSpace: TNxCustomObjectSpace; mLog: TStringList; mYear: Integer; mMonth: Integer; mDay: Integer);
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
    i: Integer;
    mStoreId: String;
    mStoreCardId: String;
    mActualQuantity: Integer;
    mActualPrice: Integer;
    mHistoryDay: Integer;
    mHistoryQuantity: Integer;
    mHistoryPrice: Integer;
    mNewQuantity: Integer;
    mNewPrice: Integer;
    mNewDay: Integer;
  begin

    mLog.Append('  proces vypoctu dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT SC.ID AS SC_ID, ' +
                '       S.ID AS S_ID, ' +
                '       SSC.Quantity AS SSC_QUANTITY, ' +
                '       SSC.AverageStorePrice AS SSC_AVERAGE_STORE_PRICE, ' +
                '       HISTORY_DATA.DEN AS H_DEN, ' +
                '       HISTORY_DATA.AVG_COUNT AS H_CNT, ' +
                '       HISTORY_DATA.AVG_PRICE AS H_PRICE ' +
                'FROM StoreSubCards SSC ' +
                'LEFT JOIN Stores S ON (SSC.Store_ID = S.ID) ' +
                'LEFT JOIN StoreCards SC ON (SSC.StoreCard_ID = SC.ID) ' +
                'LEFT JOIN AMBG_STORE_SUB_CARD_MOTH_AVG_DATA AS HISTORY_DATA ON (HISTORY_DATA.STORE_ID = SSC.Store_ID) ' +
                '                                                               AND ' +
                '                                                               (HISTORY_DATA.STORE_CARD_ID = SSC.StoreCard_ID) ' +
                '                                                               AND ' +
                '                                                               (HISTORY_DATA.ROK = ' + QuotedStr(IntToStr(mYear)) + ') ' +
                '                                                               AND ' +
                '                                                               (HISTORY_DATA.MESIC = ' + QuotedStr(IntToStr(mMonth)) + ') ';
    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mSqlResult.First();
    for i:= 0 to (mSqlResult.RecordCount() - 1) do
      begin

        mStoreId:= mSqlResult.FieldByName('S_ID').AsString;
        mStoreCardId:= mSqlResult.FieldByName('SC_ID').AsString;
        mActualQuantity:= Round(mSqlResult.FieldByName('SSC_QUANTITY').AsFloat);
        mActualPrice:= Round(mSqlResult.FieldByName('SSC_QUANTITY').AsFloat * mSqlResult.FieldByName('SSC_AVERAGE_STORE_PRICE').AsFloat);
        mHistoryDay:= Round(mSqlResult.FieldByName('H_DEN').AsFloat);
        mHistoryQuantity:= Round(mSqlResult.FieldByName('H_CNT').AsFloat);
        mHistoryPrice:= Round(mSqlResult.FieldByName('H_Price').AsFloat);

        if(mHistoryDay > 0) then

          begin
            mNewQuantity:= Round(((mHistoryQuantity * mHistoryDay) + mActualQuantity) / (mDay));
            mNewPrice:= Round(((mHistoryPrice * mHistoryDay) + mActualPrice) / (mDay));
            mNewDay:= mHistoryDay + 1;
            Mch_Export_Funkce_CalculateData_StoreSubCard_History_UpdateRecord(mObjectSpace, mYear, mMonth, mDay, mStoreId, mStoreCardId, mNewQuantity, mNewPrice);
          end

        else

          begin
            mNewQuantity:= mActualQuantity;
            mNewPrice:= mActualPrice;
            mNewDay:= mDay;
            Mch_Export_Funkce_CalculateData_StoreSubCard_History_CreateNewRecord(mObjectSpace, mYear, mMonth, mDay, mStoreId, mStoreCardId, mNewQuantity, mNewPrice);
          end;

        mSqlResult.Next();

      end;

    mLog.Append('    proces vypoctu dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_CalculateData_StoreSubCard_History_CreateNewRecord(mObjectSpace: TNxCustomObjectSpace; mYear: Integer; mMonth: Integer; mDay: Integer; mStoreId: String; mStoreCardId: String; mNewQuantity: Integer; mNewPrice: Integer);
  var
    mSqlQuery: String;
  begin
    mSqlQuery:= 'INSERT INTO AMBG_STORE_SUB_CARD_MOTH_AVG_DATA (STORE_ID, STORE_CARD_ID, ROK, MESIC, DEN, AVG_COUNT, AVG_PRICE) VALUES (' + QuotedStr(mStoreId) + ',' + QuotedStr(mStoreCardId) + ',' + QuotedStr(IntToStr(mYear)) + ',' + QuotedStr(IntToStr(mMonth)) + ',' + QuotedStr(IntToStr(mDay)) + ',' + QuotedStr(IntToStr(mNewQuantity)) + ',' + QuotedStr(IntToStr(mNewPrice)) + ')';
    mObjectSpace.SQLExecute(mSqlQuery);
  end;

procedure Mch_Export_Funkce_CalculateData_StoreSubCard_History_UpdateRecord(mObjectSpace: TNxCustomObjectSpace; mYear: Integer; mMonth: Integer; mDay: Integer; mStoreId: String; mStoreCardId: String; mNewQuantity: Integer; mNewPrice: Integer);
  var
    mSqlQuery: String;
  begin
    mSqlQuery:= 'UPDATE AMBG_STORE_SUB_CARD_MOTH_AVG_DATA SET DEN = ' + QuotedStr(IntToStr(mDay)) + ', AVG_COUNT = ' + QuotedStr(IntToStr(mNewQuantity)) + ', AVG_PRICE = ' + QuotedStr(IntToStr(mNewPrice)) + ' ' +
                'WHERE (STORE_ID = ' + QuotedStr(mStoreId) + ') ' +
                '      AND ' +
                '      (STORE_CARD_ID = ' + QuotedStr(mStoreCardId) + ') ' +
                '      AND ' +
                '      (ROK = ' + QuotedStr(IntToStr(mYear)) + ') ' +
                '      AND ' +
                '      (MESIC = ' + QuotedStr(IntToStr(mMonth)) + ') ';
    mObjectSpace.SQLExecute(mSqlQuery);
  end;

begin
end.




