uses '.const';

function Create_Address_JSON(ABusinessObject: TNxCustomBusinessObject; AAddressField: String): TJSONSuperObject;
var
  mJSON: TJSONSuperObject;
begin
  Result := nil;
  mJSON := TJSONSuperObject.Create;
  try
    mJSON.S['Location'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.Location');
    mJSON.S['Recipient'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.Recipient');
    mJSON.S['Street'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.Street');
    mJSON.S['City'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.City');
    mJSON.S['PostCode'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.PostCode');
    mJSON.S['Country'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.Country');
    mJSON.S['CountryCode'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.CountryCode');
    mJSON.S['PhoneNumber1'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.PhoneNumber1');
    mJSON.S['PhoneNumber2'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.PhoneNumber2');
    mJSON.S['FaxNumber'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.FaxNumber');
    mJSON.S['EMail'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.EMail');
    mJSON.S['X_PickupPoint'] := ABusinessObject.GetFieldValueAsString(AAddressField + '.X_PickupPoint');
    Result := mJSON;
    mJSON := nil;
  finally
    mJSON.Free;
  end;
end;


function Create_IssuedOrder_Row_JSON(AIssuedOrderRow: TNxCustomBusinessObject): TJSONSuperObject;
var
  mJSON: TJSONSuperObject;
begin
  Result := nil;
  mJSON := TJSONSuperObject.Create;
  try
    mJSON.S['ID'] := AIssuedOrderRow.OID;
    mJSON.I['PosIndex'] := AIssuedOrderRow.GetFieldValueAsInteger('PosIndex');
    mJSON.I['RowType'] := AIssuedOrderRow.GetFieldValueAsInteger('RowType');
    mJSON.S['Text'] := AIssuedOrderRow.GetFieldValueAsString('Text');
    //mJSON.S['Store_ID'] := AIssuedOrderRow.GetFieldValueAsString('Store_ID');
    mJSON.S['StoreCode'] := AIssuedOrderRow.GetFieldValueAsString('Store_ID.Code');
    //mJSON.S['StoreCard_ID'] := AIssuedOrderRow.GetFieldValueAsString('StoreCard_ID');
    mJSON.S['StoreCardCode'] := AIssuedOrderRow.GetFieldValueAsString('StoreCard_ID.Code');
    mJSON.S['StoreCardName'] := AIssuedOrderRow.GetFieldValueAsString('StoreCard_ID.Name');
    mJSON.S['StoreCardEAN'] := AIssuedOrderRow.GetFieldValueAsString('StoreCard_ID.EAN');
    mJSON.D['Quantity'] := AIssuedOrderRow.GetFieldValueAsFloat('Quantity');
    mJSON.S['QUnit'] := AIssuedOrderRow.GetFieldValueAsString('QUnit');
    mJSON.D['UnitRate'] := AIssuedOrderRow.GetFieldValueAsFloat('UnitRate');
    mJSON.D['UnitPrice'] := AIssuedOrderRow.GetFieldValueAsFloat('UnitPrice');
    mJSON.D['TotalPrice'] := AIssuedOrderRow.GetFieldValueAsFloat('TotalPrice');
    mJSON.D['VATRate'] := AIssuedOrderRow.GetFieldValueAsFloat('VATRate');
    mJSON.D['TAmountWithoutVAT'] := AIssuedOrderRow.GetFieldValueAsFloat('TAmountWithoutVAT');
    mJSON.D['TAmount'] := AIssuedOrderRow.GetFieldValueAsFloat('TAmount');
    mJSON.D['LocalTAmountWithoutVAT'] := AIssuedOrderRow.GetFieldValueAsFloat('LocalTAmountWithoutVAT');
    mJSON.D['LocalTAmount'] := AIssuedOrderRow.GetFieldValueAsFloat('LocalTAmount');
    mJSON.DT8601['DeliveryDate'] := AIssuedOrderRow.GetFieldValueAsDateTime('DeliveryDate$DATE');
    //mJSON.S['Division_ID'] := AIssuedOrderRow.GetFieldValueAsString('Division_ID');
    //mJSON.S['BusOrder_ID'] := AIssuedOrderRow.GetFieldValueAsString('BusOrder_ID');
    //mJSON.S['BusTransaction_ID'] := AIssuedOrderRow.GetFieldValueAsString('BusTransaction_ID');
    //mJSON.S['BusProject_ID'] := AIssuedOrderRow.GetFieldValueAsString('BusProject_ID');
    Result := mJSON;
    mJSON := nil;
  finally
    mJSON.Free;
  end;
end;


function Create_IssuedOrder_JSON(AIssuedOrder, AReceivedOrder: TNxCustomBusinessObject): TJSONSuperObject;
var
  mJSON: TJSONSuperObject;
  mRowJSON: TJSONSuperObject;
  mRows: TNxCustomBusinessMonikerCollection;
  mReceivedOrder_ID: string;
  mContext: TnxContext;
  i: Integer;
begin
  mContext := NxCreateContext_1(AIssuedOrder);

  Result := nil;

  mReceivedOrder_ID:= AIssuedOrder.ObjectSpace.SQLSelectFirstAsString(Format(
    ' SELECT SourceHeader_ID FROM ReceivedOrdersToIssuedOrders WHERE TargetHeader_ID = ''%s''', [AIssuedOrder.OID]));

  if AIssuedOrder.GetFieldValueAsString('TransportationType_ID.X_MQ_External_ID') = '' then 
    RaiseException(AIssuedOrder.GetFieldValueAsString('TransportationType_ID.Code') + ' - ' + 'nemá vyplněný externí ID typu dopravy.');
  
  if AIssuedOrder.GetFieldValueAsString('PaymentType_ID.X_MQ_External_ID') = '' then
    RaiseException(AIssuedOrder.GetFieldValueAsString('PaymentType_ID.Code') + ' - ' + 'nemá vyplněný externí ID typu platby.');

  mJSON := TJSONSuperObject.Create;
  try
    mJSON.S['ID'] := AIssuedOrder.OID;
    mJSON.S['DocType']:= 'RO';
    mJSON.S['IssuerOrgIdentNumber'] := mContext.GetCompanyCache.OrgIdentNumber;
    mJSON.S['ReceivedOrder_ID']:= mReceivedOrder_ID;
    mJSON.S['X_Delivery_Adress_ID'] := AReceivedOrder.GetFieldValueAsString('DeliveryAddress_ID');
    mJSON.S['DisplayName'] := AIssuedOrder.DisplayName;
    mJSON.DT8601['DocDate'] := AIssuedOrder.GetFieldValueAsDateTime('DocDate$DATE');
    mJSON.S['ExternalNumber'] := AIssuedOrder.GetFieldValueAsString('ExternalNumber');
    mJSON.S['Description'] := AIssuedOrder.GetFieldValueAsString('Description');
    mJSON.S['X_Poznam_exp'] := AIssuedOrder.GetFieldValueAsString('X_Poznam_exp');
    mJSON.S['CurrencyCode'] := AIssuedOrder.GetFieldValueAsString('Currency_ID.Code');
    mJSON.I['TradeType'] := AIssuedOrder.GetFieldValueAsInteger('TradeType');
    mJSON.S['CountryCode'] := AIssuedOrder.GetFieldValueAsString('Country_ID.Code');
    mJSON.S['VATCountryCode'] := AIssuedOrder.GetFieldValueAsString('VATCountry_ID.Code');
    mJSON.B['PricesWithVAT'] := AIssuedOrder.GetFieldValueAsBoolean('PricesWithVAT');
    mJSON.D['CurrRate'] := AIssuedOrder.GetFieldValueAsFloat('CurrRate');
    mJSON.D['AmountWithoutVAT'] := AIssuedOrder.GetFieldValueAsFloat('AmountWithoutVAT');
    mJSON.D['Amount'] := AIssuedOrder.GetFieldValueAsFloat('Amount');
    mJSON.D['ReceivedOrderAmount'] := AReceivedOrder.GetFieldValueAsFloat('Amount');
    mJSON.D['LocalAmountWithoutVAT'] := AIssuedOrder.GetFieldValueAsFloat('LocalAmountWithoutVAT');
    mJSON.D['LocalAmount'] := AIssuedOrder.GetFieldValueAsFloat('LocalAmount');
    mJSON.S['PaymentType_ID'] := AIssuedOrder.GetFieldValueAsString('PaymentType_ID.X_MQ_External_ID');
    mJSON.S['TransportationType_ID'] := AIssuedOrder.GetFieldValueAsString('TransportationType_ID.X_MQ_External_ID');
    mJSON.S['IntrastatDeliveryTermCode'] := AIssuedOrder.GetFieldValueAsString('IntrastatDeliveryTerm_ID.Code');
    mJSON.S['IntrastatTransactionTypeCode'] := AIssuedOrder.GetFieldValueAsString('IntrastatTransactionType_ID.Code');
    mJSON.S['IntrastatTransportationTypeCode'] := AIssuedOrder.GetFieldValueAsString('IntrastatTransportationType_ID.Code');
    mJSON.O['DeliveryAddress'] := Create_Address_JSON(AIssuedOrder, 'DeliveryAddress_ID');
    mJSON.O['Rows'] := mJSON.CreateJSONArray;

    mRows := AIssuedOrder.GetLoadedCollectionMonikerForFieldCode(AIssuedOrder.GetFieldCode('Rows'));
    for i := 0 to mRows.Count - 1 do begin
      // TODO: Enable transport filtering only after resolving SK receipt/delivery/invoice consumption.
      // if mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID') <>
      //    cMQ_IO_TransportStoreCardCategory_ID then begin
      mRowJSON := Create_IssuedOrder_Row_JSON(mRows.BusinessObject[i]);
      try
        mJSON.A['Rows'].Add(mRowJSON);
        mRowJSON := nil;
      finally
        mRowJSON.Free;
      end;
      // end;
    end;

    Result := mJSON;
    mJSON := nil;
  finally
    mJSON.Free;
  end;
end;


begin
end.
