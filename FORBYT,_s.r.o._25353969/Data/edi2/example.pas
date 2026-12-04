{
Priklad na pouziti externich funkci
Dohledava podle EANu v X polozce X_EAN na skadove karte
}

{
Funkce vraci jmeno fieldu po jehoz nastaveni se bude dohledavani volat.
Typicky bude obsahovat pouze Result := 'U_NEJAKA_POLOZKA';
Parametry:
ARow - BO radku objednavky
ALog - globani log importu OP - v nekterych pripadech muze byt nil (je dobre pouzit predpripravenou metod iLog)
}
function GetFieldName(AReportHelper:TNxQRScriptHelper; ARow: TNxCustomBusinessObject; ALog: TStringList): String;

  procedure iLog(AMessage: String);
  begin
    if Assigned(ALog) then
      ALog.Add(AMessage);
  end;

begin
  Result := 'U_EDI_EAN_ZBOZI';
end;

{
Funkce ma za ukol podle predanych parametru vratit ID skladove karty a mernou
jednotku oddelene strednikem
ve formatu [ID];[QUNIT]
napriklad '1000000101;ks'
Parametry:
ARow - BO radku objednavky
AValue - parametr obsahujici hodnotu prave meneneho pole (po vzoru hacku AfterSetFieldValue na BO)
ALog - globani log importu OP - v nekterych pripadech muze byt nil (je dobre pouzit predpripravenou metod iLog)
Result - vysledkem ma byt vyse zminena kombinace ID a kodu jednotky, v pripade ze neni vysledek,
je treba vratit prazdny string
}
function FindStoreCardAndUnit(AReportHelper:TNxQRScriptHelper; ARow: TNxCustomBusinessObject; AValue: TNxParameter; ALog: TStringList): String;
const
  cSQL = 'select ID,MainUnitCode from storecards where X_EAN=%s';
var
  mEAN, mSQL: String;
  mSQLResult: TStringList;

  procedure iLog(AMessage: String);
  begin
    if Assigned(ALog) then
      ALog.Add(AMessage);
  end;

begin
  mEAN := AValue.AsString;
  mSQL := Format(cSQL, [QuotedStr(mEAN)]);
  mSQLResult := TStringList.Create;
  try
    AReportHelper.ObjectSpace.SQLSelect(mSQL, mSQLResult);
    if mSQLResult.Count > 0 then
      Result := mSQLResult.Strings[0]
    else
      Result := '';
  finally
    mSQLResult.Free;
  end;
end;

begin
end.