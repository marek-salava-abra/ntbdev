uses 'konstanty', 'funkce';

function Ambg_Mch_Export_Funkce_GetData_Firm(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT F.ID AS ID, ' +
                '       F.Firm_ID AS FIRM_ID, ' +
                '       F.Code AS CODE, ' +
                '       F.Name AS NAME, ' +
                '       F.OrgIdentNumber AS ICO, ' +
                '       F.VatIdentNumber AS DIC, ' +
                '       A.City AS CITY, ' +
                '       A.Street AS STREET, ' +
                '       A.PostCode AS POST_CODE, ' +
                '       A.Country AS COUNTRY, ' +
                '       A.PhoneNumber1 AS PHONE_NUMBER, ' +
                '       A.Email AS EMAIL, ' +
                '       D.Name AS DEALER, ' +
                '       F.X_AvgPaymentDays AS AVG_PAY_DAY ' +
                'FROM Firms F ' +
                'LEFT JOIN Addresses AS A ON (F.ResidenceAddress_ID = A.ID) ' +
                'LEFT JOIN DefRollData AS D ON (D.CLSID = ''MGBKSKZZWI04PD0USVYD0M0PCO'') AND (F.X_Dealer = D.ID) ' +
//                'WHERE (F.Hidden = ''N'') ' +
//                '      AND ' +
//                '      (F.Firm_ID IS NULL) ' +
                '';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Ambg_Mch_Export_Funkce_SaveData_Firm(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String);
  var
    mFileName: String;
    i:         Integer;
    mCsv:      TStringList;
    mRow:      String;
  begin

    mLog.Append('  proces ukladani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mLog.Append('    spolecnost: AMBG');

    mFileName:= Ambg_Mch_Export_Funkce_GetFileName('Firm', mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mData.First();
    mCsv:= TStringList.Create();

    mCsv.Add('ID;Kód;Název firmy;Město Sídla;Ulice sídla;PSČ;IČO;DIČ;Země DPH reg.;Tel;E-Mail;Dealer;Nadřazené ID;rezerva 2;rezerva 3');

    for i:= 0 to (mData.RecordCount() - 1) do
      begin
        mRow:= '';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('ID').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('CODE').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('NAME').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('CITY').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('STREET').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('POST_CODE').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('ICO').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('DIC').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('COUNTRY').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('PHONE_NUMBER').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('EMAIL').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('DEALER').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('FIRM_ID').AsString) + ';';
        mRow:= mRow + Ambg_Mch_Export_Funkce_StringPrepare(mData.FieldByName('AVG_PAY_DAY').AsString) + ';';

        mCsv.Add(mRow);

        mData.Next();

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

  end;

begin
end.