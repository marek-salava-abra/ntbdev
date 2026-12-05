uses 'konstanty', 'funkce';

procedure Mch_Export_Funkce_RenameFile_IssuedInvoice();
  var
    mFileName_00: String;
    mFileName_01: String;
    mFileName_02: String;
  begin

    mFileName_00:= CONST_EXPORT_DIR + 'pohledavky_00.csv';
    mFileName_01:= CONST_EXPORT_DIR + 'pohledavky_01.csv';
    mFileName_02:= CONST_EXPORT_DIR + 'pohledavky_02.csv';

    if(FileExists(mFileName_02)) then DeleteFile(mFileName_02);
    if(FileExists(mFileName_01)) then RenameFile(mFileName_01, mFileName_02);
    if(FileExists(mFileName_00)) then RenameFile(mFileName_00, mFileName_01);

  end;

function Mch_Export_Funkce_GetData_IssuedInvoice(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT II.ID AS II_ID, ' +
                '       II.Firm_ID AS F_ID, ' +
                '       (II.LocalAmount + II.LocalPaidCreditAmount) AS CELKEM, ' +
                '       (II.LocalPaidAmount + II.LocalCreditAmount) AS UHRAZENO ' +
                'FROM IssuedInvoices II ' +
                'WHERE ((II.LocalAmount + II.LocalPaidCreditAmount - II.LocalPaidAmount - II.LocalCreditAmount) > 0)';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_IssuedInvoice(mData: TMemoryDataset; var mLog: TStringList);
  var
    mFirmName: String;
    mFileName: String;
    i:         Integer;
    mCsv:      TStringList;
    mRow:      String;
    mRO_ID:    String;
  begin

    mLog.Append('  proces ukladani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFileName:= 'pohledavky_00.csv';
    mLog.Append('    jmeno souboru:' + mFileName);

    mCsv:= TStringList.Create();

    mCsv.Add('ID dokladu;ID firmy;Celkem;Uhrazeno;Datum');


    if(mData.RecordCount() > 0) then
      begin

        mData.First();

        for i:= 0 to (mData.RecordCount() - 1) do
          begin
            mRow:= '';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('II_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('F_ID').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('CELKEM').AsString) + ';';
            mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('UHRAZENO').AsString) + ';';
            mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd', Now());
            mCsv.Add(mRow);
            mData.Next();
          end;

      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

begin
end.