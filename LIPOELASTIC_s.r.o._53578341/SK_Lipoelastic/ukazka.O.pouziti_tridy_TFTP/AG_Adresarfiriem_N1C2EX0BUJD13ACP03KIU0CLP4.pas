procedure ftp_OnExecute(Sender: TObject);
var
  mParent: TForm;
  mFTP: TFTP;
  mList: TStringList;
  mStream: TMemoryStream;
  mBytes: TBytes;
begin
  mParent := TComponent(Sender).Site.GetParentForm;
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

      mList := TStringList.Create;          // *** přečteme obsah rootu otevřeného FTP bez detailů
      try
        mFTP.MakeDir('StoreBatch');        // *** vytvoříme adresář ...
//        mFTP.ChangeDir('StoreBatch');        // nastavíme nový adresář jako aktuální
        mStream := TMemoryStream.Create;          // *** připravíme stream k uložení do souboru na FTP serveru
        try
          mStream.WriteString('erlklh hj ghergj herkjg hkejh gkewjr ghjkew hgkwjegr hkwrgjkwjhgkwrjgjk', TEncoding.ANSI.GetCodePage);

          // *** nastavíme stream na začátek a uložíme jeho data streamu do souboru v aktuálním adresáři
          mStream.Position := 0;
          //mFTP.PutFromStream(mStream, 'StoreBatch.txt');
          mFTP.Put('StoreBatch.txt','StoreBatch.txt');
  //        mFTP.List(mList); ShowMessage('Obsah adresáře StoreBatch:'#13#10#13#10 + mList.Text, mParent);// přečteme obsah aktuálního adresáře


   //       mStream.Clear; mFTP.GetToStream('StoreBatch.txt', mStream); // *** načteme soubor z FTP do streamu
   //       mStream.Position := 0;

   //       ShowMessage('Obsah souboru StoreBatch.txt přečteného z FTP serveru:'#13#10#13#10 +  '"' + TEncoding.ANSI.GetString(mStream.GetBytes) + '".', mParent);   // *** zobrazíme přečtená data

          // *** vymažeme soubor FTP_TEST.txt z FTP serveru
          //mFTP.Delete('FTP_TEST.txt');
          // *** přepneme se zpět do rootu, vymažeme adresář FTP_TEST
          //mFTP.ChangeDirUp;
          //mFTP.RemoveDir('StoreBatch');
        finally
          mStream.Free;
        end;
      finally
        mList.Free;
      end;
    finally
      // uzavřeme spojení na FTP server
      mFTP.Disconnect;
    end;
  finally
    mFTP.Free;
  end;
  ShowMessage('HOTOVO.', mParent);
end;

{
Vyvolává se po vytvoření instance formuláře.
}
procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  // Vytorime novou jednoduchou akci
  mAction := Self.GetNewAction;
  // Nastavime, aby se tato akce zobrazovala jako tlacitko
  mAction.ShowControl := True;
  // Nastavime Name, aby tlacitko neblikalo
  mAction.Name := 'actFTP';
  // Nastavime, aby se tato akce zobrazila v menu
  mAction.ShowMenuItem := True;
  // Nastavime nadpis tlacitka
  mAction.Caption := 'FTP';
  // Nastavime hint
  mAction.Hint := 'ukázka práce s třídou TFTP';
  // Nastavime, aby se tato akce nabizela na zalozce Seznam
  mAction.Category := 'tabList';
  // Nastavime udalost, ktera se vykona pri spusteni teto akce
  mAction.OnExecute := @ftp_OnExecute;
end;

begin
end.