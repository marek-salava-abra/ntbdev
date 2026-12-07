{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mWinHTTP:Variant;
begin
  if not(NxIsBlank(self.GetFieldValueAsString('X_LP_Tracking_URL')))
       and not(NxIsBlank(self.GetFieldValueAsString('X_LP_OrderNumber')))
       and not(self.GetFieldValueAsBoolean('X_MailSent')) then begin
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('POST', 'https://olejspol.cz/notifikace?extnr=' + self.GetFieldValueAsString('X_LP_OrderNumber'));
    mWinHTTP.Send();

  end;
end;

begin
end.