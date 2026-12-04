procedure UpdateSalesStatistics(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mContext: TNxContext;
  mResult: Integer;
begin
  Success := True;
  LogInfoStr := '';
  try
    mContext := NxCreateContext(OS);
    mResult := SaveSalesToStoreCards(mContext);
    LogInfoStr := Format('Zpracováno. Pole Prodaný počet za 90 dní (X_SalesStatistics) bylo aktualizováno u %d karet.', [mResult]);
  except
    Success := False;
    LogInfoStr := Format('Chyba: %s', [ExceptionMessage]);
  end;
end;

function SaveSalesToStoreCards(mContext: TNxContext): Integer;
var
  sql: String;
begin
  Result := 0;
  mContext.SQLExecute('UPDATE StoreCards SET X_SalesStatistics = 0');

  sql := 'UPDATE StoreCards SC ' +
         'SET SC.X_SalesStatistics = ( ' +
         '  SELECT SUM(SD2.Quantity) ' +
         '  FROM StoreDocuments2 SD2 ' +
         '  JOIN StoreDocuments SD ON SD.ID = SD2.Parent_ID ' +
         '  WHERE SD2.StoreCard_ID = SC.ID ' +
         '    AND SD.DocumentType = ''21'' ' + // Dodaci list
         '    AND SD.DocDate$Date > (current_date - cast(''30.12.1899'' as date)) - 90 ' +
         ') ' +
         'WHERE EXISTS ( ' + // Aktualizujeme jen ty karty, které mají v daném období nějaký pohyb
         '  SELECT 1 FROM StoreDocuments2 SD2 ' +
         '  JOIN StoreDocuments SD ON SD.ID = SD2.Parent_ID ' +
         '  WHERE SD2.StoreCard_ID = SC.ID ' +
         '    AND SD.DocumentType = ''21'' ' +
         '    AND SD.DocDate$Date > (current_date - cast(''30.12.1899'' as date)) - 90 ' +
         ')';

  Result := mContext.SQLExecute(sql);
end;
begin
end.