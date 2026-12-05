uses 'security_user', 'bus_transaction', 'bus_project', 'country', 'received_order', 'received_order_row', 'issued_invoice', 'issued_invoice_row', 'issued_credit_note', 'issued_credit_note_row', 'bill_of_delivery', 'bill_of_delivery_row', 'issued_order', 'issued_order_row';

function Mch_Export_Proces_Run(mObjectSpace: TNxCustomObjectSpace): TStringList;

  var
    mLog: TStringList;
    mData: TMemoryDataset;
    mFileNameDate: String;
    mYear: Integer;
    mMonth: Integer;
    mDay: Integer;
    mYearAct: Integer;
    mYearMin: Integer;
    mYearMax: Integer;
  begin

    mYearMin:= 2018;
    mYearMax:= 2026;

    // tvorim log
    mLog:= TStringList.Create();

    mFileNameDate:= getFormatedDateTimeLog('yyyy_mm_dd');

    // uzivatele
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** SecurityUser - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_SecurityUser(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_SecurityUser(mObjectSpace, mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_SecurityUser(mLog, mFileNameDate);
    mData.Free();

    // obchodni pripad
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** BusTransaction - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_BusTransaction(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_BusTransaction(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_BusTransaction(mLog, mFileNameDate);
    mData.Free();

    // projekty
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** BusProject - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_BusProject(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_BusProject(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_BusProject(mLog, mFileNameDate);
    mData.Free();

    // zeme
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** Country - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    mData:= Mch_Export_Funkce_GetData_Country(mObjectSpace, mLog, mFileNameDate);
    Mch_Export_Funkce_SaveData_Country(mData, mLog, mFileNameDate);
    Mch_Export_Funkce_ImplodeFiles_Country(mLog, mFileNameDate);
    mData.Free();

    // objednavky prijate
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** ReceivedOrder - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_ReceivedOrder(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_ReceivedOrder(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_ReceivedOrder(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // objednavky prijate radky
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** ReceivedOrderRow - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_ReceivedOrderRow(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_ReceivedOrderRow(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_ReceivedOrderRow(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // faktury vydane
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** IssuedInvoice - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_IssuedInvoice(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_IssuedInvoice(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_IssuedInvoice(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // faktury vydane radky
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** IssuedInvoiceRow - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_IssuedInvoiceRow(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_IssuedInvoiceRow(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_IssuedInvoiceRow(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // dobropisy faktury vydane
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** IssuedCreditNote - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_IssuedCreditNote(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_IssuedCreditNote(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_IssuedCreditNote(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // dobropisy faktury vydane radky
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** IssuedCreditNoteRow - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_IssuedCreditNoteRow(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_IssuedCreditNoteRow(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_IssuedCreditNoteRow(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // dodaci listy
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** BillOfDelivery - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_BillOfDelivery(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_BillOfDelivery(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_BillOfDelivery(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // dobropisy faktury vydane radky
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** BillOfDeliveryRow - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_BillOfDeliveryRow(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_BillOfDeliveryRow(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_BillOfDeliveryRow(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // objednavky vydane
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** IssuedOrder - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_IssuedOrder(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_IssuedOrder(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_IssuedOrder(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    // objednavky vydane radky
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** IssuedOrderRow - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');
    for mYearAct:= mYearMin to mYearMax do
      begin
        mData:= Mch_Export_Funkce_GetData_IssuedOrderRow(mObjectSpace, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_SaveData_IssuedOrderRow(mData, mLog, mFileNameDate, mYearAct);
        Mch_Export_Funkce_ImplodeFiles_IssuedOrderRow(mLog, mFileNameDate, mYearAct);
        mData.Free();
      end;

    Result:= mLog;

  end;

begin
end.