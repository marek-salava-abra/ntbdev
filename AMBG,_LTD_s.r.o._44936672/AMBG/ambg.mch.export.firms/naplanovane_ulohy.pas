uses 'procesy';


procedure Ambg_Mch_Export_Firm_Automat(mObjectSpace: TNxCustomObjectSpace; var mSuccess: Boolean; var mLogInfoStr: String);

  var
    mLog: TStringList;

  begin

    mLog:= TStringList.Create();

    try

      mLog:= Ambg_Mch_Export_Proces_Run(mObjectSpace);
      mSuccess:= True;
      mLogInfoStr:= mLog.Text;
      mLog.Free();

    except

      mSuccess:= False;
      mLog.Add('**************************');
      mLog.Add('Nastala zavazna chyba');
      mLog.Add(ExceptionMessage);
      mLogInfoStr:= mLog.Text;
      mLog.Free();

    end;

  end;

begin
end.