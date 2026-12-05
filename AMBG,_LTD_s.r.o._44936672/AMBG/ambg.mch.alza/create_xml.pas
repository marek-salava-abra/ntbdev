uses 'konstanty';

function Mch_CreateAlza_Xml_Proces_Run(mObjectSpace: TNxCustomObjectSpace): TStringList;

  var
    mLog: TStringList;
    mData: TMemoryDataSet;
    mXmlData: TNxScriptingXMLWrapper;

  begin

    mLog:= TStringList.Create();

    // zjistuju seznam polozek, vcetne skladu a ceny
    mData:= Mch_CreateAlza_Xml_Get_Data(mObjectSpace);
    mLog.Add('Bylo nalezeno ' + IntToStr(mData.RecordCount) + ' skladovych karet k exportu');

    // vytvarim xml soubor
    mXmlData:= Mch_CreateAlza_Xml_Create_Xml_Wrapper(mObjectSpace, mData, mLog);

    // ukladam do souboru
    Mch_CreateAlza_Xml_Save_Xml(mObjectSpace, mXmlData, CONST_EXPORT_XML_NAME, mLog);

    Result:= mLog;

  end;

function Mch_CreateAlza_Xml_Get_Data(mObjectSpace: TNxCustomObjectSpace): TMemoryDataset;
  var
    mSqlQuery: String;
    mSqlResult: TMemoryDataSet;
  begin
    mSqlResult:= TMemoryDataSet.Create(nil);
    mSqlQuery:= 'SELECT MAX(SC.Name) AS SC_NAME, ' +
                '       MAX(SC.ID) AS SC_ID, ' +
                '       MAX(SC.EAN) AS SC_EAN, ' +
                '       SUM(SSC.Quantity) AS SSC_QUANTITY, ' +
                '       MAX(SC.X_AlzaPriceWithVat / (1.0 + (0.01 * VR.Tariff))) AS PR_CZK, ' +
                '       SUM(CASE WHEN S.X_AlzaDostupnost = 0 THEN SSC.Quantity ELSE 0 END) AS SSC_QUANTITY_0, ' +
                '       SUM(CASE WHEN S.X_AlzaDostupnost = 1 THEN SSC.Quantity ELSE 0 END) AS SSC_QUANTITY_1, ' +
                '       SUM(CASE WHEN S.X_AlzaDostupnost = 2 THEN SSC.Quantity ELSE 0 END) AS SSC_QUANTITY_2 ' +
                'FROM StoreCards AS SC ' +
                'LEFT JOIN StoreSubCards AS SSC ON (SC.ID = SSC.StoreCard_ID) ' +
                'LEFT JOIN Stores AS S ON (S.ID = SSC.Store_ID) ' +
                'LEFT JOIN StoreCardVatRates SCVR ON (SCVR.Parent_ID = SC.ID) AND (SCVR.Country_ID = ' + QuotedStr('00000CZ000') + ') ' +
                'LEFT JOIN VatRates AS VR ON (SCVR.VatRate_ID = VR.ID) ' +
                'WHERE (SC.X_AlzaPublish = ''A'') ' +
                '      AND ' +
                '      (S.X_AlzaPublish = ''A'') ' +
                'GROUP BY SC.ID ';

    mObjectSpace.SQLSelect2(mSqlQuery, mSqlResult);
    Result:= mSqlResult;
  end;


function Mch_CreateAlza_Xml_Create_Xml_Wrapper(mObjectSpace: TNxCustomObjectSpace; mData: TMemoryDataset; var mLog: TStringList): TNxScriptingXMLWrapper;
  var
    i: Integer;
    mResult: TNxScriptingXMLWrapper;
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
                 'EAN:' + mData.FieldByName('SC_EAN').AsString + ',  ' +
                 'QUANTITY:' + mData.FieldByName('SSC_QUANTITY').AsString + ', ' +
                 'QUANTITY_IHNED:' + mData.FieldByName('SSC_QUANTITY_0').AsString + ', ' +
                 'QUANTITY_2DNY:' + mData.FieldByName('SSC_QUANTITY_1').AsString + ', ' +
                 'QUANTITY_DOTAZ:' + mData.FieldByName('SSC_QUANTITY_2').AsString + ', ' +
                 'PRICE_CZK:' + mData.FieldByName('PR_CZK').AsString);
        mResult.addElement('productList.product');
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].name', mData.FieldByName('SC_NAME').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].id', mData.FieldByName('SC_ID').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].ean', mData.FieldByName('SC_EAN').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].quantity', mData.FieldByName('SSC_QUANTITY').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].dostupnost_ihned', mData.FieldByName('SSC_QUANTITY_0').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].dostupnost_2_dny', mData.FieldByName('SSC_QUANTITY_1').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].dostupnost_na_dotaz', mData.FieldByName('SSC_QUANTITY_2').AsString);
        mResult.setElementAsString('productList.product[' + IntToStr(i) + '].price', mData.FieldByName('PR_CZK').AsString);
        mData.Next;
      end;

    Result:= mResult;

  end;

procedure Mch_CreateAlza_Xml_Save_Xml(mObjectSpace: TNxCustomObjectSpace; mXmlData: TNxScriptingXMLWrapper; mFileName: String; var mLog: TStringList);
  begin
    mXmlData.SaveToFile(mFileName);
    mLog.Add('Byl vygenerovan soubor s nazvem: ' + mFileName);
  end;

begin
end.