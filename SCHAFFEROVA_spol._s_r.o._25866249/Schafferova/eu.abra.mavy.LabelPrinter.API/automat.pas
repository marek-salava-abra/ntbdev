uses 'eu.abra.mavy.libs.common', 'eu.abra.mavy.LabelPrinter.API.fce' ;
procedure  AutoUpdateStateFromLP(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mList: TSTringList;
begin
  Success := True;
  LogInfoStr := #13#10;
  mList:= TStringList.Create;
  try
    SQLMultiSelect(OS,'SELECT ID FROM PDMIssuedDocs WHERE docdate$date>'+NxFloatToIBStr(Date-11)+' and X_LP_DeliveredAt= 0 and X_LP_ExternalID <> '''' ' ,mList);
    LogInfoStr:= LogInfoStr + 'Počet záznamů odeslané pošty ke kontrole stavu: '+IntToStr(mList.Count)+#13#10;
    if mList.Count > 0 then begin
      try
        Success:= ImportFromLP(OS,mList,LogInfoStr);
      Except
        LogInfoStr:= LogInfoStr + 'Nastala neočekávaná chyba při zpracování autmoatické úlohy: ' + ExceptionMessage;
        Success:= False;
      end;
    end;
  finally
    mList.Free;
  end;
end;

begin
end.