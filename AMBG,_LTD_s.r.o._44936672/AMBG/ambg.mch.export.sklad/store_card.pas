uses 'konstanty', 'funkce';

function Mch_Export_Funkce_GetData_StoreCard(mObjectSpace: TNxCustomObjectSpace; var mLog: TStringList; mFileNameDate: String): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin

    mLog.Append('  proces ziskani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT SC.ID AS SC_ID, ' +
                '       SC.Code AS SC_CODE, ' +
                '       SC.Name AS SC_NAME, ' +
                '       SC.Specification AS SC_SPEC, ' +
                '       SC.Specification2 AS SC_SPEC2, ' +
                //'       IIF(SM_E.ID IS NOT NULL, SM_E.Text, IIF(SM_D.ID IS NOT NULL, SM_D.Text, IIF(SM_C.ID IS NOT NULL, SM_C.Text, IIF(SM_B.ID IS NOT NULL, SM_B.Text, IIF(SM_A.ID IS NOT NULL, SM_A.Text, ''''))))) AS SC_KAT_1, ' +
                //'       IIF(SM_E.ID IS NOT NULL, SM_D.Text, IIF(SM_D.ID IS NOT NULL, SM_C.Text, IIF(SM_C.ID IS NOT NULL, SM_B.Text, IIF(SM_B.ID IS NOT NULL, SM_A.Text, '''')))) AS SC_KAT_2, ' +
                //'       IIF(SM_E.ID IS NOT NULL, SM_C.Text, IIF(SM_D.ID IS NOT NULL, SM_B.Text, IIF(SM_C.ID IS NOT NULL, SM_A.Text, ''''))) AS SC_KAT_3, ' +
                //'       IIF(SM_E.ID IS NOT NULL, SM_B.Text, IIF(SM_D.ID IS NOT NULL, SM_A.Text, '''')) AS SC_KAT_4, ' +
                //'       IIF(SM_E.ID IS NOT NULL, SM_A.Text, '''') AS SC_KAT_5, ' +
                '       PRODUCER.ID AS PRODUCER_ID, ' +
                '       PRODUCER.Code AS PRODUCER_CODE, ' +
                '       PRODUCER.Name AS PRODUCER_NAME, ' +
                '       BRAND.ID AS BRAND_ID, ' +
                '       BRAND.Code AS BRAND_CODE, ' +
                '       BRAND.Name AS BRAND_NAME, ' +
                '       SCC.ID AS SCC_ID, ' +
                '       SCC.Code AS SCC_CODE, ' +
                '       SCC.Name AS SCC_NAME, ' +
                '       SC.Ean AS SC_EAN, ' +
                '       VR.Tariff AS VR_TARIFF, ' +
                //'       UD_A.StringFieldValue AS SC_VELIKOST_OCNICE, ' +
                //'       UD_B.StringFieldValue AS SC_MATERIAL_OCNICE, ' +
                //'       PRIJEMKY.SC_ID AS PRIJEMKY_SC_ID, ' +
                '       PRIJEMKY.MIN_DATE AS PRIJEMKY_MIN_DATE, ' +
                '       PRIJEMKY.MAX_DATE AS PRIJEMKY_MAX_DATE, ' +
                //'       SC.X_EstimatedPlmDate AS SC_ESTIMATED_PLM_DATE_1, ' +
                //'       SC.X_EstimatedPlmDate2 AS SC_ESTIMATED_PLM_DATE_2, ' +
                '       COALESCE(VALIDITY_PRICE.CZK, COALESCE(NO_VALIDITY_PRICE.CZK, 0)) AS PRICE_CZK, ' +
                '       COALESCE(VALIDITY_PRICE.EUR, COALESCE(NO_VALIDITY_PRICE.EUR, 0)) AS PRICE_EUR, ' +
                '       COALESCE(FV.MAX_DATE, 2) AS FV_MAX_DATE, ' +
                '       SC.X_Specification3 AS SC_SPEC3, ' +
                '       SC.X_Specification4 AS SC_SPEC4, ' +
                '       SC.X_Datum_prijeti_2 AS SC_DO_KUFRU, ' +
                '       ( ' +
                '          SELECT TOP 1 SP2.Amount ' +
                '          FROM StorePrices SP ' +
                '          LEFT JOIN StorePrices2 SP2 ON (SP.ID = SP2.Parent_ID) ' +
                '          LEFT JOIN PriceListValidities PLV ON (SP.PriceListValidity_ID = PLV.ID) ' +
                '          WHERE (SP.StoreCard_ID = SC.ID) ' +
                '                AND ' +
                '                (SP2.Price_ID = ' + QuotedStr('1900000101') + ') ' +
                '                AND ' +
                '                (SP2.QUnit = SC.MainUnitCode) ' +
                '          ORDER BY PLV.ValidFromDate$Date DESC ' +
                '       ) AS CENA_14, ' +
                '       ( ' +
                '          SELECT TOP 1 SP2.Amount ' +
                '          FROM StorePrices SP ' +
                '          LEFT JOIN StorePrices2 SP2 ON (SP.ID = SP2.Parent_ID) ' +
                '          LEFT JOIN PriceListValidities PLV ON (SP.PriceListValidity_ID = PLV.ID) ' +
                '          WHERE (SP.StoreCard_ID = SC.ID) ' +
                '                AND ' +
                '                (SP2.Price_ID = ' + QuotedStr('1A10000101') + ') ' +
                '                AND ' +
                '                (SP2.QUnit = SC.MainUnitCode) ' +
                '          ORDER BY PLV.ValidFromDate$Date DESC ' +
                '       ) AS CENA_16 ' +
                'FROM StoreCards SC ' +

                //'LEFT JOIN StoreMenu AS SM_A ON (SC.StoreMenuItem_ID = SM_A.ID) ' +
                //'LEFT JOIN StoreMenu AS SM_B ON (SM_A.Parent_ID = SM_B.ID) ' +
                //'LEFT JOIN StoreMenu AS SM_C ON (SM_B.Parent_ID = SM_C.ID) ' +
                //'LEFT JOIN StoreMenu AS SM_D ON (SM_C.Parent_ID = SM_D.ID) ' +
                //'LEFT JOIN StoreMenu AS SM_E ON (SM_D.Parent_ID = SM_E.ID) ' +
                'LEFT JOIN Firms AS PRODUCER ON (SC.Producer_ID = PRODUCER.ID) ' +
                'LEFT JOIN DefRollData AS BRAND ON (BRAND.CLSID = ' + QuotedStr(COSNT_CLSID_BRAND) + ') AND (BRAND.ID = SC.X_NOVA_POLOZKA) ' +
                'LEFT JOIN StoreCardCategories SCC ON (SC.StoreCardCategory_ID = SCC.ID) ' +
                // Původní vazba na všechny české sazby DPH.
                //'LEFT JOIN StoreCardVatRates SCVR ON (SC.ID = SCVR.Parent_ID) AND (SCVR.Country_ID = ''00000CZ000'') ' +
                //'LEFT JOIN VatRates VR ON (SCVR.VatRate_ID = VR.ID) ' +

                // Vybereme nejnovější českou sazbu platnou ke dni exportu.
                'LEFT JOIN VatRates VR ON VR.ID = ( ' +
                '    SELECT TOP 1 SCVR.VatRate_ID ' +
                '    FROM StoreCardVatRates SCVR ' +
                '    WHERE SCVR.Parent_ID = SC.ID ' +
                '      AND SCVR.Country_ID = ''00000CZ000'' ' +
                '      AND SCVR.EffectiveFrom$DATE <= ' + IntToStr(Trunc(Date)) + ' ' +
                '    ORDER BY SCVR.EffectiveFrom$DATE DESC, SCVR.ID DESC ' +
                ') ' +

                'LEFT JOIN ' +
                '( ' +
                '    SELECT SP.StoreCard_Id AS SC_ID, ' +
                '           SP2_CZK.AMOUNT AS CZK, ' +
                '           SP2_EUR.AMOUNT AS EUR ' +
                '    FROM StorePrices SP ' +
                '    LEFT JOIN StorePrices2 AS SP2_CZK ON (SP.ID = SP2_CZK.Parent_ID) AND (SP2_CZK.Price_ID = ' + QuotedStr(CONST_PRICE_CZK_ID) + ') ' +
                '    LEFT JOIN StorePrices2 AS SP2_EUR ON (SP.ID = SP2_EUR.Parent_ID) AND (SP2_EUR.Price_ID = ' + QuotedStr(CONST_PRICE_EUR_ID) + ') ' +
                '    WHERE (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') AND (SP.PriceListValidity_ID IS NULL) ' +
                ') AS NO_VALIDITY_PRICE ON SC.ID = NO_VALIDITY_PRICE.SC_ID ' +

                'LEFT JOIN ' +
                '( ' +
                '  SELECT VALIDITY_DATE.SC_ID, ' +
                '         SP2_CZK.AMOUNT AS CZK, ' +
                '         SP2_EUR.AMOUNT AS EUR ' +
                '  FROM ' +
                '  ( ' +
                '    SELECT SP.StoreCard_ID AS SC_ID, MAX(PLV.ValidFromDate$Date) AS VALID_DATE ' +
                '    FROM StorePrices SP ' +
                '    LEFT JOIN PriceListValidities PLV ON (SP.PriceListValidity_ID = PLV.ID) ' +
                '    WHERE (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') AND (SP.PriceListValidity_ID IS NOT NULL) ' +
                '    GROUP BY SP.StoreCard_ID ' +
                '  ) AS VALIDITY_DATE ' +
                '  LEFT JOIN StoreCards VD_SC ON (VALIDITY_DATE.SC_ID = VD_SC.ID) ' +
                '  LEFT JOIN PriceListValidities PLV ON (PLV.ValidFromDate$Date = VALIDITY_DATE.VALID_DATE) AND (PLV.Parent_ID = ' + QuotedStr('1000000101') + ') ' +
                '  LEFT JOIN StorePrices SP ON (VALIDITY_DATE.SC_ID = SP.StoreCard_ID) AND (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') AND (SP.PriceListValidity_ID = PLV.ID) ' +
                '  LEFT JOIN StorePrices2 AS SP2_CZK ON (SP.ID = SP2_CZK.Parent_ID) AND (SP2_CZK.Price_ID = ' + QuotedStr(CONST_PRICE_CZK_ID) + ') AND (VD_SC.MainUnitCode = SP2_CZK.QUnit) ' +
                '  LEFT JOIN StorePrices2 AS SP2_EUR ON (SP.ID = SP2_EUR.Parent_ID) AND (SP2_EUR.Price_ID = ' + QuotedStr(CONST_PRICE_EUR_ID) + ') AND (VD_SC.MainUnitCode = SP2_EUR.QUnit) ' +
                ') AS VALIDITY_PRICE ON SC.ID = VALIDITY_PRICE.SC_ID ' +

                'LEFT JOIN ( ' +
                '               SELECT SD2.StoreCard_ID AS SC_ID, MIN(SD.DocDate$DATE) AS MIN_DATE, MAX(SD.DocDate$DATE) AS MAX_DATE ' +
                '               FROM StoreDocuments SD ' +
                '               LEFT JOIN StoreDocuments2 SD2 ON (SD.ID = SD2.Parent_ID) ' +
                '               WHERE SD.DocumentType = 20 ' +
                '               GROUP BY SD2.StoreCard_ID ' +
                '          ) AS PRIJEMKY ON (SC.ID = PRIJEMKY.SC_ID) ' +

                'LEFT JOIN ( ' +
                '               SELECT II2.StoreCard_ID AS SC_ID, MAX(II.DocDate$DATE) AS MAX_DATE ' +
                '               FROM IssuedInvoices II ' +
                '               LEFT JOIN IssuedInvoices2 AS II2 ON (II.ID = II2.Parent_ID) ' +
                '               GROUP BY II2.StoreCard_ID ' +
                '          ) AS FV ON (SC.ID = FV.SC_ID) ' +

                //'LEFT JOIN UserData AS UD_A ON (UD_A.CLSID = ' + QuotedStr(CONST_OCNICE_VELIKOST_CLSID) + ') AND (UD_A.FieldCode = ' + QuotedStr(CONST_OCNICE_VELIKOST_FIELD) + ') AND (SC.ID = UD_A.ID) ' +
                //'LEFT JOIN UserData AS UD_B ON (UD_B.CLSID = ' + QuotedStr(CONST_OCNICE_MATERIAL_CLSID) + ') AND (UD_B.FieldCode = ' + QuotedStr(CONST_OCNICE_MATERIAL_FIELD) + ') AND (SC.ID = UD_B.ID) ' +
                '';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);

    mLog.Append('    bylo nalezeno celkem: ' + IntToStr(mSqlResult.RecordCount()) + ' zaznamu.');

    mLog.Append('    proces ziskani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    Result:= mSqlResult;
  end;

procedure Mch_Export_Funkce_SaveData_StoreCard(mData: TMemoryDataset; var mLog: TStringList; mFileNameDate: String);
  var
    mFirmName: String;
    mFileName: String;
    i:         Integer;
    mCsv:      TStringList;
    mRow:      String;
    mRO_ID:    String;
  begin

    mLog.Append('  proces ukladani dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFirmName:= Mch_Export_Funkce_GetFirmName();
    mLog.Append('    spolecnost:' + mFirmName);

    mFileName:= Mch_Export_Funkce_GetFileName('StoreCard', mFileNameDate);
    mLog.Append('    jmeno souboru:' + mFileName);

    mData.First();
    mCsv:= TStringList.Create();
    for i:= 0 to (mData.RecordCount() - 1) do
      begin
        mRow:= '';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(1)) + ';';
        mRow:= mRow + IntToStr(Mch_Export_Funkce_IsFirmNumber(2)) + ';';

        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_ID').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_CODE').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_NAME').AsString) + ';';
        //mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_KAT_1').AsString) + ';';
        //mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_KAT_2').AsString) + ';';
        //mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_KAT_3').AsString) + ';';
        //mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_KAT_4').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('PRODUCER_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('BRAND_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SCC_NAME').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_EAN').AsString) + ';';
        mRow:= mRow + URL_IMAGE + StringReplace(mData.FieldByName('SC_ID').AsString, '#', '%23', [rfReplaceAll]) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('VR_TARIFF').AsString) + '%' + ';';
        //mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_VELIKOST_OCNICE').AsString) + ';';
        //mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_MATERIAL_OCNICE').AsString) + ';';
        if(mData.FieldByName('PRIJEMKY_MIN_DATE').AsString <> '') then mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('PRIJEMKY_MIN_DATE').AsString)) + ';'       else mRow:= mRow + ';';
        if(mData.FieldByName('PRIJEMKY_MAX_DATE').AsString <> '') then mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('PRIJEMKY_MAX_DATE').AsString)) + ';'       else mRow:= mRow + ';';
        //if(mData.FieldByName('SC_ESTIMATED_PLM_DATE_1').AsString <> '') then mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('SC_ESTIMATED_PLM_DATE_1').AsString)) + ';' else mRow:= mRow + ';';
        //if(mData.FieldByName('SC_ESTIMATED_PLM_DATE_2').AsString <> '') then mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('SC_ESTIMATED_PLM_DATE_2').AsString)) + ';' else mRow:= mRow + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('PRICE_CZK').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('PRICE_EUR').AsString) + ';';
        mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('FV_MAX_DATE').AsString)) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_SPEC').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('SC_SPEC2').AsString) + ';';
        if(mData.FieldByName('SC_DO_KUFRU').AsString <> '') then mRow:= mRow + getFormatedDateTimeData('yyyy-mm-dd hh:nn:ss', StrToFloat(mData.FieldByName('SC_DO_KUFRU').AsString)) + ';' else mRow:= mRow + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('CENA_14').AsString) + ';';
        mRow:= mRow + Mch_Export_Funkce_StringPrepare(mData.FieldByName('CENA_16').AsString) + ';';
        mRow:= mRow + ';';
        mRow:= mRow + ';';

        mCsv.Add(mRow);

        mData.Next();
      end;

    mCsv.SaveToFile(CONST_EXPORT_DIR + mFileName, TEncoding.ANSI);
    mCsv.Free();

    mLog.Append('    proces ukladani dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');
  end;

procedure Mch_Export_Funkce_ImplodeFiles_StoreCard(var mLog: TStringList; mFileNameDate: String);
  var
    mFileName_1: String;
    mFileName_2: String;
    mFileName_3: String;
    mFileName: String;
    mFileContent_1: TStringList;
    mFileContent_2: TStringList;
    mFileContent: TStringList;
    mHeader: String;
    i: Integer;
  begin

    mLog.Append('  proces slucovani  dat byl zahajen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

    mFileName_1:= CONST_EXPORT_DIR + 'export_file_StoreCard_' + mFileNameDate + '_part_001.csv';
    mFileName_2:= CONST_EXPORT_DIR + 'export_file_StoreCard_' + mFileNameDate + '_part_002.csv';
    mFileName_3:= CONST_EXPORT_DIR + 'morel_static_data\store\' + 'export_file_StoreCard_YYYY_MM_DD_part_001.csv';
    NxCopyFile(mFileName_3, mFileName_1);

    if((FileExists(mFileName_1) = True) and (FileExists(mFileName_2) = True)) then
      begin
        mLog.Append('    soubory 001,002 existuji, proces slucovani mozno provest');

        mFileContent_1:= TStringList.Create();
        mFileContent_1.LoadFromFile(mFileName_1);

        mFileContent_2:= TStringList.Create();
        mFileContent_2.LoadFromFile(mFileName_2);

        mHeader:= '';
        mHeader:= mHeader + 'MOREL Eyewear s.r.o.;';
        mHeader:= mHeader + 'AMBG LTD S.r.o.;';

        mHeader:= mHeader + 'ID;';
        mHeader:= mHeader + 'Kod výrobku;';
        mHeader:= mHeader + 'Název;';
        //mHeader:= mHeader + 'Kategorie1;';
        //mHeader:= mHeader + 'Kategorie2;';
        //mHeader:= mHeader + 'Kategorie3;';
        //mHeader:= mHeader + 'Kategorie4;';
        mHeader:= mHeader + 'Výrobce;';
        mHeader:= mHeader + 'Brand;';
        mHeader:= mHeader + 'Typ;';
        mHeader:= mHeader + 'EAN;';
        mHeader:= mHeader + 'URL foto/jednotlivé;';
        mHeader:= mHeader + 'DPH sazba;';
        //mHeader:= mHeader + 'Velikost očnice;';
        //mHeader:= mHeader + 'Materiál očnice;';
        mHeader:= mHeader + 'Datum prvního naskladnění - od počátku;';
        mHeader:= mHeader + 'Datum posledního naskladnění - od počátku;';
        //mHeader:= mHeader + 'Předpokládaný termín 1.výroby;';
        //mHeader:= mHeader + 'Předpokládaný termín 2.výroby;';
        mHeader:= mHeader + 'Cena CZK;';
        mHeader:= mHeader + 'Cena SK;';
        mHeader:= mHeader + 'Datum posledního prodeje;';
        mHeader:= mHeader + 'Specifikace;';
        mHeader:= mHeader + 'Specifikace 2;';
        mHeader:= mHeader + 'Do kufru;';
        mHeader:= mHeader + 'Rezerva 1;';
        mHeader:= mHeader + 'Rezerva 2;';
        mHeader:= mHeader + 'Rezerva 3;';
        mHeader:= mHeader + 'Rezerva 4;';
        mHeader:= mHeader + 'Rezerva 5';

        mFileContent:= TStringList.Create();
        mFileContent.Add(mHeader);

        for i:= 0 to (mFileContent_1.Count() - 1) do
          begin
            mFileContent.Add(mFileContent_1[i]);
          end;
        for i:= 0 to (mFileContent_2.Count() - 1) do
          begin
            mFileContent.Add(mFileContent_2[i]);
          end;

        mFileName:= CONST_FINAL_EXPORT_DIR + 'SkladoveKarty_export_file.csv';
        mFileContent.SaveToFile(mFileName, TEncoding.ANSI);
        mLog.Append('    byl vygenerovan soubor: ' + mFileName);

        mLog.Append('    mazu castecne soubory');
        DeleteFile(mFileName_1);
        DeleteFile(mFileName_2);

        mFileContent_1.Free();
        mFileContent_2.Free();
        mFileContent.Free();

      end
    else if (FileExists(mFileName_1) = False) then
      begin
        mLog.Append('    soubor 001 stale neni vytvoren, neni mozne soubory sloucit');
      end
    else if (FileExists(mFileName_2) = False) then
      begin
        mLog.Append('    soubor 002 stale neni vytvoren, neni mozne soubory sloucit');
      end;

    mLog.Append('    proces slucovani  dat byl ukoncen: ' + getFormatedDateTimeLog('yyyy-mm-dd hh:nn:ss') + ' ****');

  end;

begin
end.