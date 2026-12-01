
procedure Create_report(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mContext: TNxContext;
  mIDs: TStrings;
  mDynSourceID, mExportID, mFileName, mSQL: String;
  mCommand: Integer;
  mFTP: TFTP;
begin



   Success := True;
  LogInfoStr := '';
  mContext := NxCreateContext(OS);
  mDynSourceID := 'FY5DDOKGHVE1342Y01C0CX3FCC';
  mExportID := '1L10000101' ;//'2TM0000101';
  mCommand := 0;
   mFileName := 'D:\E_SHOP\export\Stav_Skladu.xml';     //pozor, cesta je vzhledem k autoserveru

  mSQL:='SELECT id FROM StoreSubCards WHERE (Store_ID = ' + QuotedStr('1120000101') + ') and id=' + quotedstr('6FTL000101') ;





  try
    mIDs := TStringList.Create;
    OS.SQLSelect(mSQL,mIDs);
//    showmessage(inttostr(mids.count));
    NxExportByIDs(mContext, mIDs, mDynSourceID, mExportID, mCommand, '', mFileName);
  finally
    mIDs.Free;
  end;





        mFTP := TFTP.Create;
          try
            // pasivní režim komunikace není třeba explicitně nastavovat, defaultní hodnot je True
            //mFTP.Passive := True;
            // nastavíme přístupové parametry spojení
            mFTP.Host := 'lipoelastic-medical-products.com.uvirt35.active24.cz';
            mFTP.Username:= 'lipoelasti7';
            mFTP.Password:= 'z1m7OqTEBC';


            mFTP.Connect;   // otevřeme spojení na FTP server
                  try
                       mFTP.Put('D:\E_SHOP\export\Stav_Skladu.xml','Stav_Skladu.xml');
                  finally
                    // uzavřeme spojení na FTP server
                    mFTP.Disconnect;
                  end;
          finally
            mFTP.Free;
          end;
  //finally
  //  mIDs.Free;
  //end;
end;




begin
end.