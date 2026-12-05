uses 'konstanty', 'funkce';

function Ambg_Mch_Export_Funkce_GetData_FirmOffice(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT F.ID AS F_ID, ' +
                '       FO.ID AS ID, ' +
                '       FO.Name AS NAME, ' +
                '       A.City AS CITY, ' +
                '       A.Street AS STREET, ' +
                '       A.PostCode AS POST_CODE, ' +
                '       A.PhoneNumber1 AS PHONE_NUMBER, ' +
                '       A.Email AS EMAIL, ' +
                '       A.GPS AS GPS ' +
                'FROM Firms F ' +
                'LEFT JOIN FirmOffices AS FO ON (F.ID = FO.Parent_ID)' +
                'LEFT JOIN Addresses AS A ON (FO.Address_ID = A.ID) ' +
//                'WHERE (F.Hidden = ''N'') ' +
//                '      AND ' +
//                '      (F.Firm_ID IS NULL) ' +
                '';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Ambg_Mch_Export_Funkce_SaveData_FirmOffice(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String);
  var
    mFileName: String;
    i:         Integer;
    mCsv:      TStringList;
    mRow:      String;
  begin

    mLog.Append('  proces ukladani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mLog.Append('    spolecnost: AMBG');

    mFileName:= Ambg_Mch_Export_Funkce_GetFileName('FirmOffice', mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mData.First();
    mCsv:= TStringList.Create();

    mCsv.Add('Firma ID;Název provozovny;Město;Ulice;PSČ;Tel;E-Mail;Provozovna ID;rezerva 2;rezerva 3');

    for i:= 0 to (mData.RecordCount() - 1) do
      begin
        mRow:= '';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('F_ID').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('NAME').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('CITY').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('STREET').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('POST_CODE').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('PHONE_NUMBER').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('EMAIL').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('ID').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('GPS').AsString) + ';';

        mCsv.Add(mRow);

        mData.Next();

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

  end;

begin
end.