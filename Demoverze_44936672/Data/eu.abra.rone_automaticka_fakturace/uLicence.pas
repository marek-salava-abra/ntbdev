const
  //U_Licence_ident z firemní G4
  cLicGuid = '{9CEEAB42-9EC9-4425-A26D-A96CB1243095}';
  cPackageName = 'Hromadné zpracování dokladů: FV, ZLV'+#13#10;
  cIsVisual = true;
  cIsNotVisual = false;

{
  Zkontroluje zda je platná licence.
}
procedure CheckLicence(self: TNxWebServicesHelper);
var
  s: string;
begin
  if not TestLicence(cIsNotVisual, s) then
    RaiseException('Stav licence: '+#13#10+s);
end;

function TestLicence(const mVisual:boolean; var LogInfoStr: string): boolean;
var
  mDate : TDateTime;
  mCountDay : integer;
  mName: string;
begin
  mName := Format(' pro doplněk %s ', [cPackageName]);
  LogInfoStr := '';
  if CFxNxRuntime.NxCheckRequiredMinimumABRAVersion(13, 1, 9) then begin
    Result := CFxCustomLicence.IsValid(cLicGuid);
    mDate := CFxCustomLicence.GetDate(cLicGuid);
    if Result and (mDate = 0) then Exit; // neomezená licence
    //20 dnu před vypršením testovací budu upozorňovat
    if Result and ((mDate >= Date) and (mDate < (Date + 20))) then begin
      mCountDay := Round(mDate-Date);
      if mVisual then
        ShowMessage('Testovací licence'+mName+'vyprší: ' + DateToStr(mDate) + ', to je za ' + IntToStr(mCountDay) + ' dní.')
      else
        LogInfoStr := 'Testovací licence'+mName+'vyprší: ' + DateToStr(mDate) + ', to je za ' + IntToStr(mCountDay) + ' dní.';
      Exit;
    end;
    //po vypršení testovací budu upozorňovat
    if (mDate < (Date + 1)) and (mDate > 0) then begin
      if mVisual then
        ShowMessage('Testovací licence'+mName+'vypršela: ' + DateToStr(mDate))
      else
        LogInfoStr := 'Testovací licence'+mName+'vypršela: ' + DateToStr(mDate);
      Result := false;
      Exit;
    end;
    if not Result then begin
      if mVisual then
        ShowMessage('Nebyl nalezen licenční klíč'+mName+'nebo je neplatný')
      else
        LogInfoStr := 'Nebyl nalezen licenční klíč'+mName+'nebo je neplatný';
      Exit;
    end;
  end else begin
    Result := true;
  end;
end;

begin
end.