uses 'store_card', 'store', 'store_sub_card_actual', 'issued_order', 'reclaim', 'transfer', 'store_sub_card_history', 'received_order';

function Mch_Export_Proces_Run(mObjectSpace: TNxCustomObjectSpace): TStringList;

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

    // skladove karty
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Skladové karty - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_StoreCard(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_StoreCard(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_StoreCard(mLog, mFileNameDate);
    mData.Free();

    // aktualni dilci skladove karty
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Dílčí skladové karty - aktuální stav - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_StoreSubCard_Actual(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_StoreSubCard_Actual(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_StoreSubCard_Actual(mLog, mFileNameDate);
    mData.Free();

    // sklady
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Sklady - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_Store(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_Store(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_Store(mLog, mFileNameDate);
    mData.Free();

    // skladove pohyby
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Skladove pohyby - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
      // 2018
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2018);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2018);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2018);
      mData.Free();
      // 2019
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2019);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2019);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2019);
      mData.Free();
      // 2020
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2020);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2020);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2020);
      mData.Free();
      // 2021
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2021);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2021);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2021);
      mData.Free();
      // 2022
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2022);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2022);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2022);
      mData.Free();
      // 2023
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2023);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2023);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2023);
      mData.Free();
      // 2024
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2024);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2024);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2024);
      mData.Free();
      // 2025
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2025);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2025);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2025);
      mData.Free();
      // 2026
      mData:= Mch_Export_Funkce_GetData_StoreCardTransfer(mObjectSpace, mLog, mFileNameDate, 2026);
      Mch_Export_Funkce_SaveData_StoreCardTransfer(mData, mLog, mFileNameDate, 2026);
      Mch_Export_Funkce_ImplodeFiles_StoreCardTransfer(mLog, mFileNameDate, 2026);
      mData.Free();

    // objednavky vydane
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Objednavky vydane - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_IssuedOrder(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_IssuedOrder(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_IssuedOrder(mLog, mFileNameDate);
    mData.Free();

    // objednavky prijate
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Objednavky prijate - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_ReceivedOrder(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_ReceivedOrder(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_ReceivedOrder(mLog, mFileNameDate);
    mData.Free();

    // reklamace
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Reklamace - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_Reclaim(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_Reclaim(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_Reclaim(mLog, mFileNameDate);
    mData.Free();

    // historie dilcich skladovych karet
    {
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Dílčí skladové karty - historie - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mYear:= YearOf(Now());
    mMonth:= MonthOf(Now());
    mDay:= DayOf(Now());
    Mch_Export_Funkce_CalculateData_StoreSubCard_History(mObjectSpace, mLog, mYear, mMonth, mDay);
    mData:= Mch_Export_Funkce_GetData_StoreSubCard_History(mObjectSpace, mLog);
    Mch_Export_Funkce_SaveData_StoreSubCard_History(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_StoreSubCard_History(mLog, mFileNameDate);
    }
    mLog.Append('***********************************************************');
    mLog.Append('**** Skladové karty - proces byl ukončen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');

    Result:= mLog;

  end;

begin
end.