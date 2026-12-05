procedure generate_export(mObjectSpace: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
  var
    mSqlQuery: String;
    mSqlResult: TStringList;
    mDataResult: TStringList;
    i: Integer;
    mRowData: String;
    mRowDataList: TStringList;
  begin
    try
      mSqlQuery:= 'SELECT CONCAT(DQ_II.Code, ''-'', II.OrdNumber, ''/'', P_II.Code) AS COLUMN_A, ' +
                  '       II.DocDate$Date AS COLUMN_B, ' +
                  '       SC.Code AS COLUMN_C, ' +
                  '       DRD_BRAND.Name AS COLUMN_D, ' +
                  '       CONCAT(DQ_RO.Code, ''-'', RO.OrdNumber, ''/'', P_RO.Code) AS COLUMN_E, ' +
                  '       RO.DocDate$Date AS COLUMN_F, ' +
                  '       II2.LocalTAmountWithoutVAT AS COLUMN_G, ' +
                  '       IIF((SC.X_NOVA_POLOZKA IN (''427F100101'',''527F100101'',''627F100101'',''727F100101'')) AND (RO.DocDate$Date < 44440), 10, ' +
                  '         IIF((SC.X_NOVA_POLOZKA IN (''427F100101'',''527F100101'',''627F100101'',''727F100101'')) AND (RO.DocDate$Date >= 44440), 10, ' +
                  '           IIF((SC.X_NOVA_POLOZKA IN (''22BO000101'',''32BO000101'')) AND (RO.DocDate$Date < 44440), 13, ' +
                  '             IIF((SC.X_NOVA_POLOZKA IN (''22BO000101'',''32BO000101'')) AND (RO.DocDate$Date >= 44440), 8, ' +
                  '               13)))) AS COLUMN_H, ' +
                  '       IIF((SC.X_NOVA_POLOZKA IN (''427F100101'',''527F100101'',''627F100101'',''727F100101'')) AND (RO.DocDate$Date < 44440), 10, ' +
                  '         IIF((SC.X_NOVA_POLOZKA IN (''427F100101'',''527F100101'',''627F100101'',''727F100101'')) AND (RO.DocDate$Date >= 44440), 10, ' +
                  '           IIF((SC.X_NOVA_POLOZKA IN (''22BO000101'',''32BO000101'')) AND (RO.DocDate$Date < 44440), 13, ' +
                  '             IIF((SC.X_NOVA_POLOZKA IN (''22BO000101'',''32BO000101'')) AND (RO.DocDate$Date >= 44440), 8, ' +
                  '               13)))) * 0.01 * II2.LocalTAmountWithoutVAT AS COLUMN_I ' +
                  'FROM IssuedInvoices II ' +
                  'LEFT JOIN IssuedInvoices2 II2 ON (II.ID = II2.Parent_ID) ' +
                  'LEFT JOIN Periods P_II ON (II.Period_ID = P_II.ID) ' +
                  'LEFT JOIN DocQueues DQ_II ON (II.DocQueue_ID = DQ_II.ID) ' +
                  'LEFT JOIN StoreCards SC ON (II2.StoreCard_Id = SC.ID) ' +
                  'LEFT JOIN DefRollData DRD_BRAND ON (DRD_BRAND.CLSID = ''XAK5JAKPBKYOLHHU1W4XEKNLJG'') AND (SC.X_NOVA_POLOZKA = DRD_BRAND.ID) ' +
                  'LEFT JOIN StoreDocuments2 SD2 ON (II2.ProvideRow_ID = SD2.ID) ' +
                  'LEFT JOIN ReceivedOrders2 RO2 ON (SD2.ProvideRow_ID = RO2.ID) ' +
                  'LEFT JOIN ReceivedOrders RO ON (RO2.Parent_ID = RO.ID) ' +
                  'LEFT JOIN Periods P_RO ON (RO.Period_ID = P_RO.ID) ' +
                  'LEFT JOIN DocQueues DQ_RO ON (RO.DocQueue_ID = DQ_RO.ID) ' +
                  'WHERE (II2.BusTransaction_ID = ''6100000101'') ' +
                  '      AND ' +
                  '      (II2.RowType = 3) ' +
                  '      AND ' +
                  '      (RO.ID IS NOT NULL)' +
                  '      AND ' +
                  '      (II.DocDate$Date >= 44440)';

      mSqlResult:= TStringList.Create();

      mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);

      mDataResult:= TStringList.Create();
      mDataResult.Add('Číslo faktury;Datum faktury;Kod výrobku;Brand;Číslo objednávky;Datum objednávky;Fakturovaná cena;Výše provize v %;Výše provize v Kč');
      for i:= 0 to mSqlResult.Count() - 1 do
        begin
          mRowData:= mSqlResult[i];
          mRowDataList:= TStringList.Create();
          Split(';', mRowData, mRowDataList);
          mDataResult.Add(TrimSlash(mRowDataList[0]) + ';' +
                          FormatDateTime('dd.mm.yyyy', StrToFloat(mRowDataList[1])) + ';' +
                          TrimSlash(mRowDataList[2]) + ';' +
                          TrimSlash(mRowDataList[3]) + ';' +
                          TrimSlash(mRowDataList[4]) + ';' +
                          FormatDateTime('dd.mm.yyyy', StrToFloat(mRowDataList[5])) + ';' +
                          TrimSlash(mRowDataList[6]) + ';' +
                          TrimSlash(mRowDataList[7]) + ';' +
                          TrimSlash(mRowDataList[8]));
        end;

      mDataResult.SaveToFile('\\SERVER\Server-DATA\AMBG, LTD s.r.o\PowerBI\Export_Provize_RadimVeselovsky.csv',TEncoding.ANSI);

      Success:= True;
      LogInfoStr:= '';
    except
      Success:= False;
      LogInfoStr:= ExceptionMessage;
    end;
  end;

function TrimSlash(Str: String): String;
  begin
    if(Str[1] = '"') then delete(Str, 1, 1);
    if(Str[Length(Str)] = '"') then delete(Str, Length(Str), 1);
    Result:= Str;
  end;

procedure Split(Delimiter: Char; Str: string; ListOfStrings: TStrings);
  begin
    ListOfStrings.Clear;
    ListOfStrings.Delimiter:= Delimiter;
    ListOfStrings.StrictDelimiter:= True;
    ListOfStrings.DelimitedText:= Str;
  end;

begin
end.