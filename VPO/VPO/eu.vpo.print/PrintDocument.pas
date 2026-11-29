{Print}

function Print(AReportHelper:TNxQRScriptHelper;FileName:String;Directory:String;PrinterName:String): string;

begin

 NxShellExecute('printto',FileName,'"'+GetDefaultPrinterName+'"',Directory);
 Result:='';
end;

function GetDefaultPrinterName: String;
var
  mRegistry: TRegistry;
  mDW: DWORD;
begin
  mRegistry := TRegistry.Create(($001F0000 or $0001 or $0002 or $0004 or $0008 or $0010 or $0020) and not $00100000); //KEY_ALL_ACCESS?
  Result := '';
  with mRegistry do try
    mDW := $80000001;
    RootKey := -2147483647; //HKEY_CURRENT_USER
    if OpenKey('Software\Microsoft\Windows NT\CurrentVersion\Windows', False) then begin
      Result := ReadString('Device');
      Result := Copy(Result, 1, Pos(',', Result)-1);
      CloseKey;
    end
    else
      RaiseException('Nemohu otevřít klíč registrů.');
  finally
    Free;
  end;
end;

begin
end.