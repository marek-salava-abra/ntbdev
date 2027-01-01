const
  CRLF = #13#10;
  
procedure OnClickCashDrawer(Sender: TButton; Index: Integer);
var
  mSite: TSiteForm;
  osMain: TNxCustomObjectSpace;
begin
  mSite := (TComponent(Sender).DynSite);
  osMain := TDynSiteForm(mSite).BaseObjectSpace;
  case Index of
    0: OpenDrawer(osMain);
    2: SetDrawer(osMain);
    3: CreateTables(osMain);
  end;
end;

procedure OpenDrawer(OS: TNxCustomObjectSpace);
var
  MAC: string;
  Port: string;
  PortOK: boolean;
begin
  PortOK := false;
  MAC := GetMAC;
  if MAC_OK(MAC) then begin
    Port := GetPort(OS, MAC);
    if Port_OK(Port) then begin
      PortOK := true;
      NxDllCallA('VCD', 'OpenDrawer', 'p(s)', [Port]);
    end;
  end;
  if not PortOK then begin
    ShowMessage('Na tomto počítači není nakonfigurován port pro pokladní zásuvku!'
       + CRLF + 'Bude spuštěno nastavení.');
    SetDrawer(OS);
  end;
end;

procedure SetDrawer(OS: TNxCustomObjectSpace);
var
  ComPortList: String;
  MAC: string;
  Port: string;
begin
  MAC := GetMAC;
  Port := GetPort(OS, MAC);
  // sel by udelat formular s listboxem, kde by se vybral port, ale na to nemam cas:
  ComPortList := NxDllCallA('VCD', 'GetActivePorts', 'f(s):s', ['']);
  ShowMessage('Dostupné sériové porty:' + CRLF + ComPortList);
  if InputQuery('Vyberte sériový port pokladní zásuvky', 'Port:', Port) then begin
    SetPort(OS, MAC, Port);
  end;
end;

procedure CreateTables(OS: TNxCustomObjectSpace);
begin
  try
    OS.SQLExecute('CREATE GENERATOR GEN_VCD_SETTINGS_ID');
  finally
    try
      OS.SQLExecute('CREATE DOMAIN COMPORT AS'
                  + ' VARCHAR(6) CHARACTER SET win1250'
                  + ' COLLATE PXW_CSY');
    finally
      try
        OS.SQLExecute('CREATE TABLE VCD_SETTINGS ('
                    + ' ID    INTEGERID NOT NULL ,'
                    + ' MAC   NODE,'
                    + ' PORT  COMPORT'
                    + ' )');
      finally
        OS.SQLExecute('CREATE OR ALTER TRIGGER VCD_SETTINGS_BI FOR VCD_SETTINGS' +#13#10+
                     ' ACTIVE BEFORE INSERT POSITION 0' +#13#10+
                     ' as' +#13#10+
                     ' begin' +#13#10+
                     '   if ((NEW.ID IS NULL) or (NEW.ID = 0)) then' +#13#10+
                     '     new.id = gen_id(gen_vcd_settings_id,1);' +#13#10+
                     ' end');
      end;
    end;
  end;
end;

function GetPort(OS: TNxCustomObjectSpace; MAC: string): string;
var
  ResSL: TStringList;
begin
  result := '';
  ResSL := TStringList.Create;
  try
    OS.SQLSelect('select Port from VCD_SETTINGS where MAC=' + QuotedStr(MAC), ResSL);
    if ResSL.Count > 0 then result := ResSL[0];
  finally
    ResSL.Free;
  end;
end;

procedure SetPort(OS: TNxCustomObjectSpace; MAC, Port: string);
begin
  try
    OS.SQLExecute('update or insert into  VCD_SETTINGS (MAC, Port) values (' + QuotedStr(MAC) + ', ' + QuotedStr(Port) + ') matching (MAC)');
  except
    ShowMessage(ExceptionMessage);
  end;
end;

function GetMAC: string;
begin
  // vubec se neuvazuje, ze by pocitac nemel sitove rozhrani
  result := NxDllCallA('VCD', 'GetMACaddress', 'f(s):s', ['']);
end;

function MAC_OK(MAC: string): boolean;
begin
  if (MAC <> '') and (MAC <> '000000000000') and (length(MAC) = 12)
    then result := true
    else result := false;
end;

function Port_OK(Port: string): boolean;
begin
  if Pos('COM', AnsiUpperCase(Port)) > 0
    then result := true
    else result := false;
end;

begin
end.