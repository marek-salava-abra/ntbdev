
{POST_DecorTextilOrders}

const
  cDecorTextilDocQueue_ID = 'E110000101';
  cDecorTextilDefaultFirm_ID = 'T210000102';
  cDecorTextilStore_ID = '1000000101';
  cDecorTextilDivision_ID = '7200000101';
  cCzechCountry_ID = '00000CZ000';

function DecorTextilRequiredNumber(AJSON: TJSONSuperObject; APath: string): Extended;
var
  mValue: TJSONSuperObject;
begin
  mValue := AJSON.N[APath];
  if not Assigned(mValue) then
    RaiseException('Chybí číselná hodnota ' + APath);
  if (mValue.DataType = jtNull) or (mValue.DataType = -1) then
    RaiseException('Chybí číselná hodnota ' + APath);
  Result := AJSON.D[APath];
end;

procedure AddDecorTextilRow(AOS: TNxCustomObjectSpace; ARows: TNxCustomBusinessMonikerCollection;
  ACountry_ID, AStoreCard_ID, AText: string; ARowType: Integer; AQuantity, APrice, AVatRate: Extended);
var
  mRow: TNxCustomBusinessObject;
  mVatRate_ID: string;
begin
  mVatRate_ID := AOS.SQLSelectFirstAsString('select ID from VATRates where Hidden=''N'' and Country_ID=' +
    QuotedStr(ACountry_ID) + ' and Tariff=' + NxFloatToIBStr(Round(AVatRate * 10000) / 100), '');
  if NxIsEmptyOID(mVatRate_ID) then
    RaiseException('Pro řádek ' + AText + ' nebyla nalezena sazba DPH.');

  mRow := ARows.AddNewObject;
  mRow.Prefill;
  mRow.SetFieldValueAsInteger('RowType', ARowType);
  mRow.SetFieldValueAsString('Division_ID', cDecorTextilDivision_ID);
  if ARowType = 3 then begin
    mRow.SetFieldValueAsString('Store_ID', cDecorTextilStore_ID);
    mRow.SetFieldValueAsString('StoreCard_ID', AStoreCard_ID);
  end else
    mRow.SetFieldValueAsString('Text', LeftStr(AText, 160));
  if ACountry_ID <> cCzechCountry_ID then begin
    if ARowType = 3 then
      mRow.SetFieldValueAsInteger('OSSSupplyType', 2)
    else
      mRow.SetFieldValueAsInteger('OSSSupplyType', 1);
  end;
  mRow.SetFieldValueAsString('VATRate_ID', mVatRate_ID);
  if ARowType = 1 then
    mRow.SetFieldValueAsFloat('TotalPrice', APrice)
  else begin
    if ARowType = 2 then
      mRow.SetFieldValueAsString('QUnit', 'ks');
    mRow.SetFieldValueAsFloat('Quantity', AQuantity);
    mRow.SetFieldValueAsFloat('UnitPrice', APrice / AQuantity);
  end;
end;

procedure SetDecorTextilOrderResult(AOrder: TNxCustomBusinessObject; AResult: TJSONSuperObject; AStatus: string);
begin
  AResult.S['abra_id'] := AOrder.OID;
  AResult.S['external_number'] := AOrder.GetFieldValueAsString('ExternalNumber');
  AResult.S['display_name'] := AOrder.DisplayName;
  AResult.D['amount_with_vat'] := AOrder.GetFieldValueAsFloat('Amount');
  AResult.S['currency'] := AOrder.GetFieldValueAsString('Currency_ID.Code');
  AResult.S['status'] := AStatus;
end;

procedure ImportDecorTextilOrder(AOS: TNxCustomObjectSpace; AOrder, AResult: TJSONSuperObject);
var
  mOrder, mExternalID: TNxCustomBusinessObject;
  mRows: TNxCustomBusinessMonikerCollection;
  mItems, mDiscounts: TJSONSuperObjectArray;
  mItem, mDiscount: TJSONSuperObject;
  mOrderID, mOrderNumber, mExternalIDValue, mOrder_ID, mFirm_ID, mIdent, mCreated: string;
  mCountry_ID, mCurrency_ID, mPaymentCode, mDeliveryCode, mPayment_ID, mDelivery_ID: string;
  mItemType, mItemName, mEAN, mStoreCard_ID: string;
  mDiscountName: string;
  mDocDate: TDateTime;
  mQuantity, mPrice, mVatRate: Extended;
  i, mRowType: Integer;
begin
  if AOrder.I['order_id'] <= 0 then
    RaiseException('Chybí platné order_id.');
  mOrderID := IntToStr(AOrder.I['order_id']);
  mOrderNumber := Trim(AOrder.S['order_number']);
  if (mOrderNumber = '') or (Length(mOrderNumber) > 60) then
    RaiseException('Order_number musí obsahovat 1 až 60 znaků.');
  mExternalIDValue := 'DecorTextil:' + mOrderID;
  mOrder_ID := AOS.SQLSelectFirstAsString('select Parent_ID from ReceivedOrderEIDS where ExternalID=' +
    QuotedStr(mExternalIDValue), '');
  if NxIsEmptyOID(mOrder_ID) then
    mOrder_ID := AOS.SQLSelectFirstAsString('select ID from ReceivedOrders where DocQueue_ID=' +
      QuotedStr(cDecorTextilDocQueue_ID) + ' and ExternalNumber=' + QuotedStr(mOrderNumber) +
      ' and X_order_id=' + QuotedStr(mOrderID), '');
  if not NxIsEmptyOID(mOrder_ID) then begin
    mOrder := AOS.CreateObject(Class_ReceivedOrder);
    try
      mOrder.Load(mOrder_ID, nil);
      SetDecorTextilOrderResult(mOrder, AResult, 'existing');
    finally
      mOrder.Free;
    end;
    Exit;
  end;

  if AOrder.N['items'].DataType <> jtArray then
    RaiseException('Chybí pole items.');
  mItems := AOrder.A['items'];
  if mItems.Length = 0 then
    RaiseException('Objednávka neobsahuje žádné položky.');
  mDiscounts := AOrder.A['discounts'];

  mCreated := AOrder.S['created_at'];
  mDocDate := EncodeDate(StrToInt(Copy(mCreated, 1, 4)), StrToInt(Copy(mCreated, 6, 2)),
    StrToInt(Copy(mCreated, 9, 2)));
  mCountry_ID := AOS.SQLSelectFirstAsString('select ID from Countries where Hidden=''N'' and Code=' +
    QuotedStr(AOrder.S['address.country']), '');
  mCurrency_ID := AOS.SQLSelectFirstAsString('select ID from Currencies where Hidden=''N'' and Code=' +
    QuotedStr(AOrder.S['currency.code']), '');
  if NxIsEmptyOID(mCountry_ID) or NxIsEmptyOID(mCurrency_ID) then
    RaiseException('Země dodání nebo měna objednávky nebyla nalezena v číselníku.');
  if mCountry_ID <> cCzechCountry_ID then
    if AOS.SQLSelectFirstAsString('select EUMember from Countries2 where Parent_ID=' + QuotedStr(mCountry_ID) +
      ' and DateOfChange$Date<=' + IntToStr(Trunc(mDocDate)) + ' order by DateOfChange$Date desc', '') <> 'A' then
      RaiseException('Pro zemi mimo EU není nastaven typ obchodu DecorTextil.');

  mPaymentCode := AOrder.S['payment.vario_name'];
  mDeliveryCode := AOrder.S['delivery.vario_name'];
  mPayment_ID := AOS.SQLSelectFirstAsString('select ID from PaymentTypes where Hidden=''N'' and Code=' +
    QuotedStr(mPaymentCode), '');
  mDelivery_ID := AOS.SQLSelectFirstAsString('select ID from TransportationTypes where Hidden=''N'' and Code=' +
    QuotedStr(mDeliveryCode), '');
  if NxIsEmptyOID(mPayment_ID) or NxIsEmptyOID(mDelivery_ID) then
    RaiseException('V číselníku chybí způsob úhrady (' + mPaymentCode + ') nebo dopravy (' + mDeliveryCode + ').');

  mFirm_ID := '';
  mIdent := Trim(AOrder.S['customer.ico']);
  if mIdent <> '' then
    mFirm_ID := AOS.SQLSelectFirstAsString('select ID from Firms where Hidden=''N'' and Firm_ID is null and OrgIdentNumber=' +
      QuotedStr(mIdent), '');
  mIdent := Trim(AOrder.S['customer.dic']);
  if NxIsEmptyOID(mFirm_ID) and (mIdent <> '') then
    mFirm_ID := AOS.SQLSelectFirstAsString('select ID from Firms where Hidden=''N'' and Firm_ID is null and VatIdentNumber=' +
      QuotedStr(mIdent), '');
  if NxIsEmptyOID(mFirm_ID) then
    mFirm_ID := cDecorTextilDefaultFirm_ID;

  mOrder := AOS.CreateObject(Class_ReceivedOrder);
  try
    mOrder.New;
    mOrder.Prefill;
    mOrder.SetFieldValueAsString('DocQueue_ID', cDecorTextilDocQueue_ID);
    mOrder.SetFieldValueAsString('Firm_ID', mFirm_ID);
    mOrder.SetFieldValueAsDateTime('DocDate$DATE', mDocDate);
    if mCountry_ID <> cCzechCountry_ID then
      mOrder.SetFieldValueAsInteger('TradeType', 7);
    mOrder.SetFieldValueAsString('Country_ID', mCountry_ID);
    mOrder.SetFieldValueAsString('VATCountry_ID', cCzechCountry_ID);
    mOrder.SetFieldValueAsString('Currency_ID', mCurrency_ID);
    mOrder.SetFieldValueAsBoolean('VATDocument', True);
    mOrder.SetFieldValueAsBoolean('PricesWithVAT', True);
    mOrder.SetFieldValueAsInteger('DealerDiscountKind', 0);
    mOrder.SetFieldValueAsInteger('QuantityDiscountKind', 0);
    mOrder.SetFieldValueAsBoolean('IsFinancialDiscount', False);
    mOrder.SetFieldValueAsBoolean('IsRowDiscount', False);
    mOrder.SetFieldValueAsFloat('DocumentDiscount', 0);
    mOrder.SetFieldValueAsBoolean('FrozenDiscounts', True);
    mOrder.SetFieldValueAsString('ExternalNumber', mOrderNumber);
    mOrder.SetFieldValueAsString('X_order_id', mOrderID);
    mOrder.SetFieldValueAsString('X_name', AOrder.S['customer.name']);
    mOrder.SetFieldValueAsString('X_PhoneNumber', AOrder.S['customer.phone']);
    mOrder.SetFieldValueAsString('X_email', AOrder.S['customer.email']);
    mOrder.SetFieldValueAsString('X_street', AOrder.S['address.street']);
    mOrder.SetFieldValueAsString('X_city', AOrder.S['address.city']);
    mOrder.SetFieldValueAsString('X_PostCode', AOrder.S['address.zip']);
    mOrder.SetFieldValueAsString('X_LP_DeliveryPointID', AOrder.S['pickup_point.code']);
    mOrder.SetFieldValueAsFloat('X_LP_Weight', 4.0);
    mOrder.SetFieldValueAsString('PaymentType_ID', mPayment_ID);
    mOrder.SetFieldValueAsString('TransportationType_ID', mDelivery_ID);

    mRows := mOrder.GetLoadedCollectionMonikerForFieldCode(mOrder.GetFieldCode('Rows'));
    for i := 0 to mItems.Length - 1 do begin
      mItem := mItems.O[i];
      mItemType := mItem.S['type'];
      mItemName := mItem.S['name'];
      mStoreCard_ID := '';
      mRowType := 2;
      if mItemType = 'product' then begin
        mEAN := Trim(mItem.S['abra_id']);
        if mEAN = '' then
          RaiseException('Zboží ' + mItemName + ' nemá EAN v abra_id.');
        mStoreCard_ID := AOS.SQLSelectFirstAsString('select ID from StoreCards where Hidden=''N'' and EAN=' +
          QuotedStr(mEAN), '');
        if NxIsEmptyOID(mStoreCard_ID) then
          RaiseException('Skladová karta s EAN ' + mEAN + ' nebyla nalezena.');
        mRowType := 3;
      end else if (mItemType <> 'addition') and (mItemType <> 'forfreeto') then
        RaiseException('Neznámý typ položky: ' + mItemType);
      mQuantity := DecorTextilRequiredNumber(mItem, 'quantity');
      if mQuantity <= 0 then
        RaiseException('Položka ' + mItemName + ' nemá kladné množství.');
      // Exportovaná cena je částka za řádek po slevě, stejně jako ve vstupu Vena.
      mPrice := DecorTextilRequiredNumber(mItem, 'price_with_vat');
      mVatRate := DecorTextilRequiredNumber(mItem, 'vat_rate');
      AddDecorTextilRow(AOS, mRows, mCountry_ID, mStoreCard_ID, mItemName, mRowType, mQuantity, mPrice, mVatRate);
    end;

    for i := 0 to mDiscounts.Length - 1 do begin
      mDiscount := mDiscounts.O[i];
      mDiscountName := mDiscount.S['name'];
      mQuantity := DecorTextilRequiredNumber(mDiscount, 'quantity');
      if mQuantity <= 0 then
        RaiseException('Sleva ' + mDiscountName + ' nemá kladné množství.');
      mPrice := DecorTextilRequiredNumber(mDiscount, 'price_with_vat');
      mVatRate := DecorTextilRequiredNumber(mDiscount, 'vat_rate');
      AddDecorTextilRow(AOS, mRows, mCountry_ID, '', mDiscountName, 2, mQuantity, mPrice, mVatRate);
    end;

    mPrice := DecorTextilRequiredNumber(AOrder, 'delivery.price_incl_payment_with_vat');
    if mPrice <> 0 then begin
      mVatRate := DecorTextilRequiredNumber(AOrder, 'delivery.vat_rate');
      AddDecorTextilRow(AOS, mRows, mCountry_ID, '', mDeliveryCode + ' / ' + mPaymentCode, 1, 1, mPrice, mVatRate);
    end;

    mExternalID := mOrder.GetLoadedCollectionMonikerForFieldCode(mOrder.GetFieldCode('ExternalIDs')).AddNewObject;
    mExternalID.Prefill;
    mExternalID.SetFieldValueAsString('ExternalID', mExternalIDValue);
    mOrder.Save;
    SetDecorTextilOrderResult(mOrder, AResult, 'created');
  finally
    mOrder.Free;
  end;
end;

procedure WriteDecorTextilOrdersResponse(AResponse: TAPIResponse; AOutputJSON: TJSONSuperObject);
begin
  AOutputJSON.DT8601['response_generated_at'] := Now;
  AResponse.Body := AOutputJSON.AsString;
end;

procedure POST_DecorTextilOrders(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mInputJSON, mOutputJSON, mOrder, mResult: TJSONSuperObject;
  mOrders: TJSONSuperObjectArray;
  mOS: TNxCustomObjectSpace;
  i: Integer;
begin
  mInputJSON := nil;
  mOutputJSON := TJSONSuperObject.Create;
  try
    AResponse.SetHeader('Content-Type', 'application/json');
    AResponse.Status := 400;
    try
      mInputJSON := TJSONSuperObject.ParseString(ARequest.Body, True);
      if not Assigned(mInputJSON) then
        RaiseException('Tělo požadavku musí být objekt JSON.');
      if mInputJSON.DataType <> jtObject then
        RaiseException('Tělo požadavku musí být objekt JSON.');
      if mInputJSON.N['orders'].DataType <> jtArray then
        RaiseException('Tělo požadavku musí obsahovat pole orders.');
      mOrders := mInputJSON.A['orders'];
    except
      mOutputJSON.S['error'] := ExceptionMessage;
      WriteDecorTextilOrdersResponse(AResponse, mOutputJSON);
      Exit;
    end;

    mOS := AContext.GetObjectSpace;
    mOutputJSON.O['orders'] := mOutputJSON.CreateJSONArray;
    AResponse.Status := 200;
    for i := 0 to mOrders.Length - 1 do begin
      mResult := TJSONSuperObject.Create;
      mResult.I['index'] := i;
      try
        mOrder := mOrders.O[i];
        if not Assigned(mOrder) then
          RaiseException('Položka v poli orders musí být objekt JSON.');
        if mOrder.DataType <> jtObject then
          RaiseException('Položka v poli orders musí být objekt JSON.');
        mResult.I['order_id'] := mOrder.I['order_id'];
        mResult.S['order_number'] := mOrder.S['order_number'];
        ImportDecorTextilOrder(mOS, mOrder, mResult);
      except
        mResult.S['status'] := 'error';
        mResult.S['error'] := ExceptionMessage;
        AResponse.Status := 422;
      end;
      mOutputJSON.A['orders'].Add(mResult);
    end;
    WriteDecorTextilOrdersResponse(AResponse, mOutputJSON);
  finally
    if Assigned(mInputJSON) then
      mInputJSON.Free;
    mOutputJSON.Free;
  end;
end;

begin
end.
