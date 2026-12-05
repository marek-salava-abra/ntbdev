uses 'konstanty';

function Mch_CreateAlza_Product_Xml_Proces_Run(mObjectSpace: TNxCustomObjectSpace): TStringList;

  var
    mLog: TStringList;
    mData: TMemoryDataSet;
    mXmlData: TNxScriptingXMLWrapper;

  begin

    mLog:= TStringList.Create();

    // zjistuju seznam polozek, vcetne skladu a ceny
    mData:= Mch_CreateAlza_Product_Xml_Get_Data(mObjectSpace);
    mLog.Add('Bylo nalezeno ' + IntToStr(mData.RecordCount) + ' skladovych karet k exportu');

    // vytvarim xml soubor
    mXmlData:= Mch_CreateAlza_Product_Xml_Create_Xml_Wrapper(mObjectSpace, mData, mLog);

    // ukladam do souboru
    Mch_CreateAlza_Product_Xml_Save_Xml(mObjectSpace, mXmlData, CONST_EXPORT_PRODUCT_XML_NAME, mLog);

    Result:= mLog;

  end;

function Mch_CreateAlza_Product_Xml_Get_Data(mObjectSpace: TNxCustomObjectSpace): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin
    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT MAX(SC.Name) AS SC_NAME, ' +
                '       MAX(SC.ID) AS SC_ID, ' +
                '       MAX(SC.Code) AS SC_CODE, ' +
                '       MAX(SC.EAN) AS SC_EAN, ' +
                '       SUM(SSC.Quantity) AS SSC_QUANTITY, ' +
                '       MAX(SU.Code) AS SU_CODE, ' +
                '       MAX(SC.MainUnitCode) AS SC_MAINUNITCODE, ' +
                '       MAX(SU.Weight) AS SU_WEIGHT_CNT, ' +
                '       CASE(MAX(SU.WeightUnit)) ' +
                '         WHEN 0 THEN ''g'' ' +
                '         WHEN 1 THEN ''kg'' ' +
                '         WHEN 2 THEN ''t'' ' +
                '       END AS SU_WEIGHT_UNIT, ' +
                '       MAX(SU.Capacity) AS SU_CAPACITY_CNT, ' +
                '       CASE(MAX(SU.CapacityUnit)) ' +
                '         WHEN 0 THEN ''ml'' ' +
                '         WHEN 1 THEN ''cl'' ' +
                '         WHEN 2 THEN ''dl'' ' +
                '         WHEN 3 THEN ''l'' ' +
                '         WHEN 4 THEN ''hl'' ' +
                '         WHEN 5 THEN ''cm3'' ' +
                '         WHEN 6 THEN ''dm3'' ' +
                '         WHEN 7 THEN ''m3'' ' +
                '       END AS SU_CAPACITY_UNIT, ' +
                '       MAX(SU.Width) AS SU_SIZE_CNT_1, ' +
                '       MAX(SU.Height) AS SU_SIZE_CNT_2, ' +
                '       MAX(SU.Depth) AS SU_SIZE_CNT_3, ' +
                '       CASE(MAX(SU.SizeUnit)) ' +
                '         WHEN 0 THEN ''m'' ' +
                '         WHEN 1 THEN ''dm'' ' +
                '         WHEN 2 THEN ''cm'' ' +
                '         WHEN 3 THEN ''mm'' ' +
                '       END AS SU_SIZE_UNIT, ' +
                '       MAX(VR.Tariff) AS VR_TARIFF, ' +
//                '       MAX(COALESCE(VALIDITY_PRICE.CZK, COALESCE(NO_VALIDITY_PRICE.CZK, 0))) AS PR_CZK ' +
                '       MAX(SC.X_AlzaPriceWithVat / (1.0 + (0.01 * VR.Tariff))) AS PR_CZK ' +
                'FROM StoreCards AS SC ' +
                'LEFT JOIN StoreSubCards AS SSC ON (SC.ID = SSC.StoreCard_ID) ' +
                'LEFT JOIN StoreUnits AS SU ON (SC.ID = SU.Parent_ID) AND (SC.MainUnitCode = SU.Code) ' +
                'LEFT JOIN StoreCardVatRates AS SCVR ON (SC.ID = SCVR.Parent_ID) AND (SCVR.Country_ID = ''00000CZ000'') ' +
                'LEFT JOIN VatRates AS VR ON (SCVR.VatRate_ID = VR.ID) ' +
//                'LEFT JOIN ' +
//                '( ' +
//                '    SELECT SP.StoreCard_Id AS SC_ID, ' +
//                '           SP2_CZK.AMOUNT AS CZK ' +
//                '    FROM StorePrices SP ' +
//                '    LEFT JOIN StorePrices2 AS SP2_CZK ON (SP.ID = SP2_CZK.Parent_ID) AND (SP2_CZK.Price_ID = ''1000000101'') ' +
//                '    WHERE (SP.PriceList_ID = ''1000000101'') AND (SP.PriceListValidity_ID IS NULL) ' +
//                ') AS NO_VALIDITY_PRICE ON SC.ID = NO_VALIDITY_PRICE.SC_ID ' +
//                'LEFT JOIN ' +
//                '( ' +
//                '  SELECT VALIDITY_DATE.SC_ID, ' +
//                '         SP2_CZK.AMOUNT AS CZK ' +
//                '  FROM ' +
//                '  ( ' +
//                '    SELECT SP.StoreCard_ID AS SC_ID, MAX(PLV.ValidFromDate$Date) AS VALID_DATE ' +
//                '    FROM StorePrices SP ' +
//                '    LEFT JOIN PriceListValidities PLV ON (SP.PriceListValidity_ID = PLV.ID) ' +
//                '    WHERE (SP.PriceList_ID = ''1000000101'') AND (SP.PriceListValidity_ID IS NOT NULL) ' +
//                '    GROUP BY SP.StoreCard_ID ' +
//                '  ) AS VALIDITY_DATE ' +
//                '  LEFT JOIN PriceListValidities PLV ON (PLV.ValidFromDate$Date = VALIDITY_DATE.VALID_DATE) AND (PLV.Parent_ID = ''1000000101'') ' +
//                '  LEFT JOIN StorePrices SP ON (VALIDITY_DATE.SC_ID = SP.StoreCard_ID) AND (SP.PriceList_ID = ''1000000101'') AND (SP.PriceListValidity_ID = PLV.ID) ' +
//                '  LEFT JOIN StorePrices2 AS SP2_CZK ON (SP.ID = SP2_CZK.Parent_ID) AND (SP2_CZK.Price_ID = ''1000000101'') ' +
//                ') AS VALIDITY_PRICE ON SC.ID = VALIDITY_PRICE.SC_ID ' +
                'WHERE SC.X_AlzaPublish = ''A'' ' +
                'GROUP BY SC.ID ';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);
    Result:= mSqlResult;
  end;


function Mch_CreateAlza_Product_Xml_Create_Xml_Wrapper(mObjectSpace: TNxCustomObjectSpace; mData: TMemoryDataset; var mLog: TStringList): TNxScriptingXMLWrapper;
  var
    i: Integer;
    mResult: TNxScriptingXMLWrapper;
    mStoreCard_ID: String;
    mStoreCard_BO: TNxCustomBusinessObject;
    mImage_1: String;
    mImage_2: String;
    mImage_3: String;
    mImage_4: String;
    mImage_5: String;
  begin
    mResult:= TNxScriptingXMLWrapper.Create('root');

    mResult.setElementAsString('supplierId', CONST_EXPORT_XML_SUPPLIER_ID);
    mResult.setElementAsString('supplierBranchId', CONST_EXPORT_XML_SUPPLIER_BRANCH_ID);
    mResult.setElementAsString('timestamp', FormatDateTime('yyyy-mm-dd', Now()) + 'T' + FormatDateTime('hh:nn:ss.zzz', Now()));
    mResult.setElementAsString('importType', 'UPGRADE');
    mResult.setElementAsString('currency', 'CZK');
    mResult.addElement('productList');

    mData.First;

    for i:= 0 to mData.RecordCount - 1 do
      begin
        mLog.Add('  zpracovavam radek: ' + IntToStr(i + 1));
        mLog.Add('NAME:' + mData.FieldByName('SC_NAME').AsString + ', ' +
                 'ID:' + mData.FieldByName('SC_ID').AsString + ',  ' +
                 'CODE:' + mData.FieldByName('SC_CODE').AsString + ',  ' +
                 'EAN:' + mData.FieldByName('SC_EAN').AsString + ',  ' +
                 'QUANTITY:' + mData.FieldByName('SSC_QUANTITY').AsString + ', ' +
                 'SC_MAINUNITCODE:' + mData.FieldByName('SC_MAINUNITCODE').AsString + ', ' +
                 'MAIN_UNIT:' + mData.FieldByName('SU_CODE').AsString + ', ' +
                 'WEIGHT:' + mData.FieldByName('SU_WEIGHT_CNT').AsString + ' ' + mData.FieldByName('SU_WEIGHT_UNIT').AsString + ', ' +
                 'CAPACITY:' + mData.FieldByName('SU_CAPACITY_CNT').AsString + ' ' + mData.FieldByName('SU_CAPACITY_UNIT').AsString + ', ' +
                 'SIZE:' + mData.FieldByName('SU_SIZE_CNT_1').AsString + '/' + mData.FieldByName('SU_SIZE_CNT_2').AsString + '/' + mData.FieldByName('SU_SIZE_CNT_3').AsString + '/' + ' ' + mData.FieldByName('SU_SIZE_UNIT').AsString + ', ' +
                 'VAT:' + mData.FieldByName('VR_TARIFF').AsString + '%' + ', ' +
                 'PRICE_CZK:' + mData.FieldByName('PR_CZK').AsString);
        mResult.addElement('productList.product');
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].name', mData.FieldByName('SC_NAME').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].id', mData.FieldByName('SC_ID').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].code', mData.FieldByName('SC_CODE').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].ean', mData.FieldByName('SC_EAN').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].quantity', mData.FieldByName('SSC_QUANTITY').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].unit', mData.FieldByName('SC_MAINUNITCODE').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].price', mData.FieldByName('PR_CZK').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].vat', mData.FieldByName('VR_TARIFF').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].size_1', mData.FieldByName('SU_SIZE_CNT_1').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].size_2', mData.FieldByName('SU_SIZE_CNT_2').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].size_3', mData.FieldByName('SU_SIZE_CNT_3').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].size_unit', mData.FieldByName('SU_SIZE_UNIT').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].weight', mData.FieldByName('SU_WEIGHT_CNT').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].weight_unit', mData.FieldByName('SU_WEIGHT_UNIT').AsString);

        mStoreCard_ID:= mData.FieldByName('SC_ID').AsString;
        mStoreCard_BO:= mObjectSpace.CreateObject(Class_StoreCard);
        mStoreCard_BO.Load(mStoreCard_ID, nil);

        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].velikost_ocnice', mStoreCard_BO.GetFieldValueAsString('U_Velikost_Osnice'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].nosnik', mStoreCard_BO.GetFieldValueAsString('U_Nosnik'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].delka_stranice', mStoreCard_BO.GetFieldValueAsString('U_Delka_Stranice'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].brand_id', mStoreCard_BO.GetFieldValueAsString('X_Nova_Polozka'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].brand_code', mStoreCard_BO.GetFieldValueAsString('X_Nova_Polozka.Code'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].brand_name', mStoreCard_BO.GetFieldValueAsString('X_Nova_Polozka.Name'));

        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].kratky_popis', mStoreCard_BO.GetFieldValueAsString('U_KratkyPopis'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].dlouhy_popis', mStoreCard_BO.GetFieldValueAsString('U_DlouhyPopis'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].barva_obroucek', mStoreCard_BO.GetFieldValueAsString('U_BarvaObroucek'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].barva_skel', mStoreCard_BO.GetFieldValueAsString('U_BarvaSkel'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].uv_filtr', mStoreCard_BO.GetFieldValueAsString('U_UVFiltr'));
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].pouziti', mStoreCard_BO.GetFieldValueAsString('U_Pouziti'));

        mImage_1:= getImageContent(mObjectSpace, mStoreCard_ID, 1);
        mImage_2:= getImageContent(mObjectSpace, mStoreCard_ID, 2);
        mImage_3:= getImageContent(mObjectSpace, mStoreCard_ID, 3);
        mImage_4:= getImageContent(mObjectSpace, mStoreCard_ID, 4);
        mImage_5:= getImageContent(mObjectSpace, mStoreCard_ID, 5);

        if(mImage_1 <> '') then mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_1', 'https://www.ambg.eu/userdata/alza_images/' + mImage_1) else mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_1', '');
        if(mImage_2 <> '') then mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_2', 'https://www.ambg.eu/userdata/alza_images/' + mImage_2) else mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_2', '');
        if(mImage_3 <> '') then mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_3', 'https://www.ambg.eu/userdata/alza_images/' + mImage_3) else mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_3', '');
        if(mImage_4 <> '') then mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_4', 'https://www.ambg.eu/userdata/alza_images/' + mImage_4) else mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_4', '');
        if(mImage_5 <> '') then mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_5', 'https://www.ambg.eu/userdata/alza_images/' + mImage_5) else mResult.setElementAsString('productList.product[' + IntToStr(i) + '].image_5', '');

        mData.Next;
      end;

    Result:= mResult;

  end;

procedure Mch_CreateAlza_Product_Xml_Save_Xml(mObjectSpace: TNxCustomObjectSpace; mXmlData: TNxScriptingXMLWrapper; mFileName: String; var mLog: TStringList);
  begin
    mXmlData.SaveToFile(mFileName);
    mLog.Add('Byl vygenerovan soubor s nazvem: ' + mFileName);
  end;

function getImageContent(mObjectSpace: TNxCustomObjectSpace; mStoreCard_ID: String; mPhotoNumber: Integer): String;
  var
    mResult: String;
    mSqlQuery: String;
    mSqlResult: TStringList;
    mPicture_ID: String;
    mPictureBO: TNxCustomBusinessObject;
    mPicture: TPicture;
    mStream: TMemoryStream;
    mFileName: String;
  begin

    mResult:= '';

    mSqlQuery:= 'SELECT TOP 1 SCP.Picture_ID AS P_ID FROM StoreCardPictures SCP WHERE (SCP.Parent_ID = ' + QuotedStr(mStoreCard_ID) + ') AND (SCP.PosIndex = ' + IntToStr(mPhotoNumber) + ')';
    mSqlResult:= TStringList.Create();
    mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);

    if(mSqlResult.Count() = 1) then
      begin

        mPicture_ID:= mSqlResult[0];
        mPictureBO:= mObjectSpace.CreateObject(Class_Picture);
        mPictureBO.Load(mPicture_ID, nil);

        mStream:= TMemoryStream.Create();
        mStream.SetBytes(mPictureBO.GetFieldValueAsBytes('BlobData'));

        mPicture:= TPicture.Create();
        mPicture.LoadMultiFormatFromStream(mStream);

        mFileName:= 'D:\abra\web\userdata\alza_images\' + mStoreCard_ID + '_' + IntToStr(mPhotoNumber) + '.jpg';
        mPicture.SaveToFile(mFileName);

        mResult:= mStoreCard_ID + '_' + IntToStr(mPhotoNumber) + '.jpg';;

      end;

    Result:= mResult;
  end;

begin
end.