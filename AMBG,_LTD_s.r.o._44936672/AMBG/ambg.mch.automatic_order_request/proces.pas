procedure run (mObjectSpace: TNxCustomObjectSpace; var mSuccess: Boolean; var mLogInfoStr: String);
  var mLog: TStringList;
      mSqlResult: TStringList;
      mSqlQuery: String;
      i: Integer;
      mStoreCard_ID: String;
      mStoreCard_BO: TNxCustomBusinessObject;
      mOrderRequest_BO: TNxCustomBusinessObject;
      mStore_ID: String;
      mQuantity: Integer;
      mQUnits: String;
      mFirm_ID: String;
      mErrors: TStringList;

  begin
    mLog:= TStringList.Create();
    try

      mLog.Add('Zahajeni procesu automaticvke tvorby Pozadavku na OV');

      mSqlResult:= TStringList.Create();
      mSqlQuery:= 'SELECT ACTIVE_SC.SC_ID AS SC_ID ' +
                  'FROM ' +

                  // tato cast resi to jake skladove karty jsou zaclenene do procesu (typ a znacka)

                  '  ( ' +
                  '    SELECT MAX(SC.ID) AS SC_ID, ' +
                  '           MAX(SC.X_LimitForAutoIssuedOrder) AS SC_LIMIT, ' +
                  '           SUM(SSC.Quantity) AS SC_QUNATITY ' +
                  '    FROM StoreCards SC ' +
                  '    LEFT JOIN DefRollData SC_BRAND ON (SC.X_NOVA_POLOZKA = SC_BRAND.ID) AND (SC_BRAND.CLSID = ''XAK5JAKPBKYOLHHU1W4XEKNLJG'') ' +
                  '    LEFT JOIN StoreSubCards SSC ON (SC.ID = SSC.StoreCard_ID) ' +
                  '    WHERE (SC.StoreCardCategory_ID = ''1001000000'') ' +
                  '          AND ' +
                  '          (SC_BRAND.X_AUTO_OV = ''A'') ' +
                  '          AND ' +
                  '          (SC.HIDDEN = ''N'') ' +
                  '          AND ' +
                  '          (SC.X_LimitForAutoIssuedOrder > 0) ' +
                  '    GROUP BY SC.ID ' +
                  '  ) AS ACTIVE_SC ' +

                  'LEFT JOIN ' +

                  // tato cast resi to jake skladove karty byly za posledni pulrok nakoupeny

                  '  ( ' +
                  '    SELECT DISTINCT SC.ID AS SC_ID ' +
                  '    FROM StoreDocuments2 SD2 ' +
                  '    LEFT JOIN StoreDocuments SD ON (SD.ID = SD2.Parent_ID) ' +
                  '    LEFT JOIN StoreCards SC ON (SC.ID = SD2.StoreCard_ID) ' +
                  '    LEFT JOIN DefRollData SC_BRAND ON (SC.X_NOVA_POLOZKA = SC_BRAND.ID) AND (SC_BRAND.CLSID = ''XAK5JAKPBKYOLHHU1W4XEKNLJG'') ' +
                  '    WHERE (SD.DocumentType = 20) ' +
                  '          AND ' +
                  '          (SD.DocDate$Date > CAST(DATEADD(M, -6, GetDate()) AS Float)) ' +
                  '          AND ' +
                  '          (SC.StoreCardCategory_ID = ''1001000000'') ' +
                  '          AND ' +
                  '          (SC_BRAND.X_AUTO_OV = ''A'') ' +
                  '          AND ' +
                  '          (SC.HIDDEN = ''N'') ' +
                  '          AND ' +
                  '          (SC.X_LimitForAutoIssuedOrder > 0) ' +
                  '  ) AS PRIJEMKA_PULROK ON (ACTIVE_SC.SC_ID = PRIJEMKA_PULROK.SC_ID) ' +

                  'LEFT JOIN ' +

                  // tato cast resi to jake skladove karty jsou dneska v pozadavcich, ty pak musim vyloucit

                  '  ( ' +
                  '    SELECT MAX(ORR.StoreCard_ID) AS SC_ID ' +
                  '    FROM OrdersRequests AS ORR ' +
                  '    LEFT JOIN StoreCards SC ON (SC.ID = ORR.StoreCard_ID) ' +
                  '    LEFT JOIN DefRollData SC_BRAND ON (SC.X_NOVA_POLOZKA = SC_BRAND.ID) AND (SC_BRAND.CLSID = ''XAK5JAKPBKYOLHHU1W4XEKNLJG'') ' +
                  '    WHERE (SC.StoreCardCategory_ID = ''1001000000'') ' +
                  '          AND ' +
                  '          (SC_BRAND.X_AUTO_OV = ''A'') ' +
                  '          AND ' +
                  '          (SC.HIDDEN = ''N'') ' +
                  '          AND ' +
                  '          (SC.X_LimitForAutoIssuedOrder > 0) ' +
                  '    GROUP BY ORR.StoreCard_ID ' +
                  '  ) AS AKTUALVE_V_POZADAVCICH ON (ACTIVE_SC.SC_ID = AKTUALVE_V_POZADAVCICH.SC_ID) ' +

                  'LEFT JOIN ' +

                  // tato cast resi to jake skladove karty jsou za poslednich mesicu v OV a jsou jeste nedodane, ty musim vyloucit

                  '  ( ' +
                  '    SELECT MAX(SC.ID) AS SC_ID ' +
                  '    FROM IssuedOrders2 IO2 ' +
                  '    LEFT JOIN IssuedOrders IO ON (IO.ID = IO2.Parent_ID) ' +
                  '    LEFT JOIN StoreCards SC ON (SC.ID = IO2.StoreCard_ID) ' +
                  '    LEFT JOIN DefRollData SC_BRAND ON (SC.X_NOVA_POLOZKA = SC_BRAND.ID) AND (SC_BRAND.CLSID = ''XAK5JAKPBKYOLHHU1W4XEKNLJG'') ' +
                  '    WHERE (IO.DocDate$Date > CAST(DATEADD(M, -6, GetDate()) AS Float)) ' +
                  '          AND ' +
                  '          (SC.StoreCardCategory_ID = ''1001000000'') ' +
                  '          AND ' +
                  '          (SC_BRAND.X_AUTO_OV = ''A'') ' +
                  '          AND ' +
                  '          (SC.HIDDEN = ''N'') ' +
                  '          AND ' +
                  '          (SC.X_LimitForAutoIssuedOrder > 0) ' +
                  '          AND ' +
                  '          (IO2.Quantity > IO2.DeliveredQuantity) ' +
                  '    GROUP BY SC.ID ' +
                  '  ) AS V_OBJEDNAVCE_NEDODANE ON (ACTIVE_SC.SC_ID = V_OBJEDNAVCE_NEDODANE.SC_ID) ' +

                  'WHERE (ACTIVE_SC.SC_LIMIT > ACTIVE_SC.SC_QUNATITY) ' +
                  '      AND ' +
                  '      (PRIJEMKA_PULROK.SC_ID IS NOT NULL) ' +
                  '      AND ' +
                  '      (V_OBJEDNAVCE_NEDODANE.SC_ID IS NULL) ' +
                  '      AND ' +
                  '      (AKTUALVE_V_POZADAVCICH.SC_ID IS NULL)';

      mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);

      mLog.Add('  bylo nalezeno ' + IntToStr(mSqlResult.Count()) + ' skladovych karet k navrhu na nakup');

      for i:= 0 to mSqlResult.Count() - 1 do
        begin
          mStoreCard_ID:= mSqlResult[i];
          mStoreCard_BO:= mObjectSpace.CreateObject(Class_StoreCard);
          mStoreCard_BO.Load(mStoreCard_ID, nil);
          mLog.Add('    zpracovavam skladovou kartu ID: ' + mStoreCard_ID + ', kod: ' + mStoreCard_BO.GetFieldValueAsString('Code') + ', nazev: ' + mStoreCard_BO.GetFieldValueAsString('Code'));

          mStore_ID:= '1000000101';
          mQuantity:= 100;
          mQUnits:= mStoreCard_BO.GetFieldValueAsString('MainUnitCode');
          mFirm_ID:= mStoreCard_BO.GetFieldValueAsString('Producer_ID');

          mOrderRequest_BO:= mObjectSpace.CreateObject(Class_OrdersGeneration);
          mOrderRequest_BO.New();
          mOrderRequest_BO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
          mOrderRequest_BO.SetFieldValueAsString('Store_ID', mStore_ID);
          mOrderRequest_BO.SetFieldValueAsInteger('Quantity', mQuantity);
          mOrderRequest_BO.SetFieldValueAsString('QUnit', mQUnits);
          mOrderRequest_BO.SetFieldValueAsString('Firm_ID', mFirm_ID);
          if(mOrderRequest_BO.Validate() = True) then
            begin
              mLog.Add('      byl vytvoren pozadavek na OV pod ID: ' + mOrderRequest_BO.OID);
              mOrderRequest_BO.Save();
            end
          else
            begin
              mErrors:= TStringList.Create();
              mOrderRequest_BO.GetValidateErrors(mErrors);
              mLog.Add('      nelze vytvori pozadavek na OV, duvod: ' + mErrors.Text());
            end;
        end;

      mSuccess:= True;
      mLogInfoStr:= mLog.Text();

    except
      mSuccess:= False;
      mLog.Add('Nastala chyba');
      mLog.Add(ExceptionMessage);
      mLogInfoStr:= mLog.Text();
    end;

  end;

begin
end.