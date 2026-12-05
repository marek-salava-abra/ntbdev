uses 'issued_invoice';

function Mch_Export_Proces_Run(mObjectSpace: TNxCustomObjectSpace): TStringList;

  var
    mLog: TStringList;
    mData: TMemoryDataset;
    mDay: Integer;
  begin

    // tvorim log
    mLog:= TStringList.Create();

    // faktury vydane - pohledavky
    mLog.Append('');
    mLog.Append('');
    mLog.Append('***********************************************************');
    mLog.Append('**** IssuedInvoice - proces byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
    mLog.Append('***********************************************************');

    // musi to byt pouze pondeli to znamena 1..Ne, 2..Po, ..... 7..So
    mDay:= DayOfWeek(Now());
//  if(mDay > 0) then
    if(mDay = 2) then
      begin
        mLog.Append('**** Je pondělí export se řeší ****');
        Mch_Export_Funkce_RenameFile_IssuedInvoice();
        mData:= Mch_Export_Funkce_GetData_IssuedInvoice(mObjectSpace, mLog);
        Mch_Export_Funkce_SaveData_IssuedInvoice(mData, mLog);
        mData.Free();
      end
    else
      begin
        mLog.Append('**** Není pondělí export se neřeší ****');
      end;

    Result:= mLog;

  end;

begin
end.