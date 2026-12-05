uses 'firm', 'firm_office', 'funkce';

function Ambg_Mch_Export_Proces_Run(mObjectSpace: TNxCustomObjectSpace): TStringList;

  var
    mLog: TStringList;
    mData: TMemoryDataset;
    mFileNameDate: String;
    mYear: Integer;
    mMonth: Integer;
    mDay: Integer;

  begin

    // tvorim log
    mLog:= TStringList.Create();

    mFileNameDate:= getFormatedDateTimeLog('yyyy_mm_dd');

    // firmy
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Firmy - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Ambg_Mch_Export_Funkce_GetData_Firm(mObjectSpace, mLog, mFileNameDate);
    Ambg_Mch_Export_Funkce_SaveData_Firm(mData, mLog, mFileNameDate);
    mData.Free();

    // provozovny
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Provozovny - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Ambg_Mch_Export_Funkce_GetData_FirmOffice(mObjectSpace, mLog, mFileNameDate);
    Ambg_Mch_Export_Funkce_SaveData_FirmOffice(mData, mLog, mFileNameDate);
    mData.Free();

    mLog.Append('***********************************************************');
    mLog.Append('**** Firmy - proces byl ukončen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');

    Result:= mLog;

  end;

begin
end.