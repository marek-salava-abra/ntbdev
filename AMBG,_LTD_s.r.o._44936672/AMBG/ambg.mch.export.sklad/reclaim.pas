uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_Reclaim(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT ' +
                '       F.Name AS F_NAME, ' +
                '       F.ID AS F_ID, ' +
                '       CA.RealStart$Date AS CA_REAL_START, ' +
                '       CA.RealEnd$Date AS CA_REAL_END, ' +
                '       SU.Name AS RESOLVED_NAME, ' +
                '       DRD_STATUS.Name AS STATUS, ' +
                '       CAQ.Name AS QUEUE, ' +
                '       BT.Name AS BT_NAME, ' +
                '       RECLAIM_PARAM_FAULT_TYPE.Name AS FAULT_NAME, ' +
                '       RECLAIM_PARAM_FAULT_TYPE.Code AS FAULT_CODE, ' +
                '       RECLAIM_PARAM_GOOD_TYPE.Name AS GOOD_TYPE_NAME, ' +
                '       SC.Code AS SC_CODE, ' +
                '       SC.ID AS SC_ID, ' +
                '       S.Code AS S_CODE, ' +
                '       S.ID AS S_ID ' +
                'FROM CrmActivities AS CA ' +
                'LEFT JOIN Firms AS F ON (CA.Firm_ID = F.ID) ' +
                'LEFT JOIN SecurityUsers AS SU ON (CA.ResolvedBy_ID = SU.ID) ' +
                'LEFT JOIN UserData AS UD_A ON (UD_A.CLSID = ' + QuotedStr(CONST_RECLAIM_STATUS_CLSID) + ') AND (UD_A.FieldCode = ' + QuotedStr(CONST_RECLAIM_STATUS_FIELD) + ') AND (CA.ID = UD_A.ID) ' +
                'LEFT JOIN DefRollData AS DRD_STATUS ON (UD_A.StringFieldValue = DRD_STATUS.ID COLLATE Czech_CS_AS) ' +
                'LEFT JOIN CrmActivityQueues AS CAQ ON (CAQ.ID = CA.ActQueue_ID) ' +
                'LEFT JOIN BusTransactions AS BT ON (CA.BusTransaction_ID = BT.ID) ' +

                'LEFT JOIN DefRollData AS RECLAIM_PARAM ON (RECLAIM_PARAM.CLSID = ' + QuotedStr(CONST_RECLAIM_PARAMS_CLSID) + ') AND (RECLAIM_PARAM.X_Activity_ID = CA.ID) ' +
                'LEFT JOIN StoreCards SC ON (RECLAIM_PARAM.X_StoreCard_ID = SC.ID) ' +
                'LEFT JOIN Stores S ON (RECLAIM_PARAM.X_Store_ID = S.ID) ' +
                'LEFT JOIN DefRollData AS RECLAIM_PARAM_GOOD_TYPE ON (RECLAIM_PARAM_GOOD_TYPE.CLSID = ' + QuotedStr(CONST_RECLAIM_PARAMS_GOOD_TYPE_CLSID) + ') AND (RECLAIM_PARAM_GOOD_TYPE.ID = RECLAIM_PARAM.X_GoodsType_ID) ' +
                'LEFT JOIN DefRollData AS RECLAIM_PARAM_FAULT_TYPE ON (RECLAIM_PARAM_FAULT_TYPE.CLSID = ' + QuotedStr(CONST_RECLAIM_PARAMS_FAULT_TYPE_CLSID) + ') AND (RECLAIM_PARAM_FAULT_TYPE.ID = RECLAIM_PARAM.X_Fault_ID) ' +
                'WHERE CA.ActivityArea_ID = ' + QuotedStr(CONST_RECLAIM_ACT_AREA_ID) + ' ';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_Reclaim(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String);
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

    mFileName:= Mch_Export_Funkce_GetFileName('Reclaim', mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mData.First();
    mCsv:= TStringList.Create();
    for i:= 0 to (mData.RecordCount() - 1) do
      begin
        mRow:= '';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(1)) + ';';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(2)) + ';';

        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('F_ID').AsString) + ';';
        if(mData.FieldByName('CA_REAL_START').AsString <> '') then
          mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('CA_REAL_START').AsString)) + ';'
        else
          mRow:= mRow + ';';
        if(mData.FieldByName('CA_REAL_END').AsString <> '') then
          mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('CA_REAL_END').AsString)) + ';'
        else
          mRow:= mRow + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('RESOLVED_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('STATUS').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('QUEUE').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('BT_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('FAULT_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('GOOD_TYPE_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_ID').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('S_ID').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('FAULT_CODE').AsString) + ';';

        mCsv.Add(mRow);

        mData.Next();
      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName,TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_Reclaim(var mLog: TStringList; mFileNameDate: String);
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

    mFileName_1:= CONST_EXPORT_DIR + 'export_file_Reclaim_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR + 'export_file_Reclaim_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR + 'morel_static_data\store\' + 'export_file_Reclaim_YYYY_MM_DD_part_001.csv';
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
        mHeader:= mHeader + 'ID firmy;';
        mHeader:= mHeader + 'Datum zahájení skutečnost;';
        mHeader:= mHeader + 'Datum dokončení skutečnost;';
        mHeader:= mHeader + 'Vyřešil;';
        mHeader:= mHeader + 'Stav;';
        mHeader:= mHeader + 'Řada aktivity;';
        mHeader:= mHeader + 'Obchodní případ;';
        mHeader:= mHeader + 'Typ závady;';
        mHeader:= mHeader + 'Typ zboží;';
        mHeader:= mHeader + 'ID výrobku;';
        mHeader:= mHeader + 'ID skladu;';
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

        mFileName:= CONST_FINAL_EXPORT_DIR + 'Reklamace_export_file.csv';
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