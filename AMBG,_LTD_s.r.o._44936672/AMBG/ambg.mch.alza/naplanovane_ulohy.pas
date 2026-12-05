uses 'create_xml',
     'create_product_xml';

procedure Ambg_Mch_Create_Alza_Xml(mObjectSpace: TNxCustomObjectSpace; var mSuccess: Boolean; var mLogInfoStr: String);
  var
    mLog: TStringList;
  begin

    mLog:= TStringList.Create();

    try

      mLog:= Mch_CreateAlza_Xml_Proces_Run(mObjectSpace);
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

procedure Ambg_Mch_Create_Alza_Product_Xml(mObjectSpace: TNxCustomObjectSpace; var mSuccess: Boolean; var mLogInfoStr: String);
  var
    mLog: TStringList;
  begin

    mLog:= TStringList.Create();

    try

      mLog:= Mch_CreateAlza_Product_Xml_Proces_Run(mObjectSpace);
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