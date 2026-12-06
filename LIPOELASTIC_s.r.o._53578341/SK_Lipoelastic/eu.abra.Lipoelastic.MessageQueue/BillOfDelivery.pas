uses '.const';


procedure Load_ReceivedOrder_ImportSources(AReceiptCardBO: TNxCustomBusinessObject; AReceivedOrder_IDs, AReceivedOrderRow_IDs: TStringList);
var
  mReceiptCardRows: TNxCustomBusinessMonikerCollection;
  mReceiptCardRowBO: TNxCustomBusinessObject;
  mRelationRows, mTransportRow_IDs: TStringList;
  mIssuedOrder_ID, mIssuedOrderRow_ID: String;
  mReceivedOrder_ID, mReceivedOrderRow_ID: String;
  i, j: Integer;
begin
  AReceivedOrder_IDs.Clear;
  AReceivedOrderRow_IDs.Clear;

  mReceiptCardRows := AReceiptCardBO.GetLoadedCollectionMonikerForFieldCode(AReceiptCardBO.GetFieldCode('Rows'));

  mRelationRows := TStringList.Create;
  try
    for i := 0 to mReceiptCardRows.Count - 1 do
    begin
      mReceiptCardRowBO := mReceiptCardRows.BusinessObject[i];
      if not NxIsEmptyOID(mReceiptCardRowBO.GetFieldValueAsString('StoreCard_ID')) then
      begin
        mIssuedOrder_ID := mReceiptCardRowBO.GetFieldValueAsString('Provide_ID');
        if NxIsEmptyOID(mIssuedOrder_ID) then
          RaiseException('receipt_card.missing field=Rows.Provide_ID row_id=' + mReceiptCardRowBO.OID);

        mIssuedOrderRow_ID := mReceiptCardRowBO.GetFieldValueAsString('ProvideRow_ID');
        if NxIsEmptyOID(mIssuedOrderRow_ID) then
          RaiseException('receipt_card.missing field=Rows.ProvideRow_ID row_id=' + mReceiptCardRowBO.OID);

        mRelationRows.Clear;
        AReceiptCardBO.ObjectSpace.SQLSelect(
          'SELECT DISTINCT SourceHeader_ID ' +
          ' FROM ReceivedOrdersToIssuedOrders' +
          ' WHERE TargetHeader_ID = ' + QuotedStr(mIssuedOrder_ID), mRelationRows);

        if mRelationRows.Count = 0 then
          RaiseException('lookup.not_found table=ReceivedOrdersToIssuedOrders issued_order_id=' + mIssuedOrder_ID);
        if mRelationRows.Count > 1 then
          RaiseException('lookup.ambiguous table=ReceivedOrdersToIssuedOrders issued_order_id=' + mIssuedOrder_ID);

        mReceivedOrder_ID := mRelationRows.Strings[0];

        if NxIsEmptyOID(mReceivedOrder_ID) then
          RaiseException('lookup.invalid table=ReceivedOrdersToIssuedOrders issued_order_id=' + mIssuedOrder_ID);

        if AReceivedOrder_IDs.IndexOf(mReceivedOrder_ID) < 0 then
          AReceivedOrder_IDs.Add(mReceivedOrder_ID);

        mRelationRows.Clear;
        AReceiptCardBO.ObjectSpace.SQLSelect(
          'SELECT Source_ID ' +
          ' FROM ReceivedOrdersToIssuedOrders' +
          ' WHERE TargetHeader_ID = ' + QuotedStr(mIssuedOrder_ID) +
          ' AND Target_ID = ' + QuotedStr(mIssuedOrderRow_ID), mRelationRows);

        if mRelationRows.Count = 0 then
          RaiseException('lookup.not_found table=ReceivedOrdersToIssuedOrders issued_order_row_id=' + mIssuedOrderRow_ID);
        if mRelationRows.Count > 1 then
          RaiseException('lookup.ambiguous table=ReceivedOrdersToIssuedOrders issued_order_row_id=' + mIssuedOrderRow_ID);

        mReceivedOrderRow_ID := mRelationRows.Strings[0];
        if NxIsEmptyOID(mReceivedOrderRow_ID) then
          RaiseException('lookup.invalid table=ReceivedOrdersToIssuedOrders issued_order_row_id=' + mIssuedOrderRow_ID);

        if AReceivedOrderRow_IDs.IndexOf(mReceivedOrderRow_ID) >= 0 then
          RaiseException('lookup.duplicate table=ReceivedOrdersToIssuedOrders received_order_row_id=' + mReceivedOrderRow_ID);

        AReceivedOrderRow_IDs.AddObject(mReceivedOrderRow_ID, mReceiptCardRowBO);
      end;
    end;
  finally
    mRelationRows.Free;
  end;

  if AReceivedOrder_IDs.Count = 0 then
    RaiseException('receipt_card.no_importable_rows id=' + AReceiptCardBO.OID);
  if AReceivedOrderRow_IDs.Count = 0 then
    RaiseException('receipt_card.no_importable_row_relations id=' + AReceiptCardBO.OID);

  mTransportRow_IDs := TStringList.Create;
  try
    for i := 0 to AReceivedOrder_IDs.Count - 1 do begin
      mTransportRow_IDs.Clear;
      AReceiptCardBO.ObjectSpace.SQLSelect(
        'SELECT R.ID' +
        ' FROM ReceivedOrders2 R' +
        ' JOIN StoreCards SC ON SC.ID = R.StoreCard_ID' +
        ' WHERE R.Parent_ID = ' + QuotedStr(AReceivedOrder_IDs.Strings[i]) +
        ' AND SC.StoreCardCategory_ID = ' + QuotedStr(cMQ_IO_TransportStoreCardCategory_ID) +
        ' AND (R.Quantity - R.DeliveredQuantity) > 0' +
        ' ORDER BY R.PosIndex', mTransportRow_IDs);

      for j := 0 to mTransportRow_IDs.Count - 1 do begin
        mReceivedOrderRow_ID := mTransportRow_IDs.Strings[j];
        // Transport has no receipt row; Objects[] remains nil.
        if AReceivedOrderRow_IDs.IndexOf(mReceivedOrderRow_ID) < 0 then
          AReceivedOrderRow_IDs.Add(mReceivedOrderRow_ID);
      end;
    end;
  finally
    mTransportRow_IDs.Free;
  end;
end;


procedure Copy_ReceiptCard_Row_To_BillOfDelivery_Row(AReceiptCardRowBO: TNxCustomBusinessObject; ABillOfDeliveryRowBO: TNxCustomBusinessObject);
var
  mSourceBatches, mTargetBatches: TNxCustomBusinessMonikerCollection;
  mSourceBatchBO, mTargetBatchBO: TNxCustomBusinessObject;
  mStoreBatch_ID: String;
  i: Integer;
begin
  ABillOfDeliveryRowBO.SetFieldValueAsFloat('Quantity', AReceiptCardRowBO.GetFieldValueAsFloat('Quantity'));
  ABillOfDeliveryRowBO.SetFieldValueAsString('QUnit', AReceiptCardRowBO.GetFieldValueAsString('QUnit'));
  ABillOfDeliveryRowBO.SetFieldValueAsFloat('UnitRate', AReceiptCardRowBO.GetFieldValueAsFloat('UnitRate'));

  mSourceBatches := AReceiptCardRowBO.GetLoadedCollectionMonikerForFieldCode(AReceiptCardRowBO.GetFieldCode('DocRowBatches'));
  mTargetBatches := ABillOfDeliveryRowBO.GetCollectionMonikerForFieldCode(
    ABillOfDeliveryRowBO.GetFieldCode('DocRowBatches'));

  if mTargetBatches.Count > 0 then
    RaiseException('bill_of_delivery.batches_already_filled row_id=' + ABillOfDeliveryRowBO.OID);

  for i := 0 to mSourceBatches.Count - 1 do
  begin
    mSourceBatchBO := mSourceBatches.BusinessObject[i];
    mStoreBatch_ID := mSourceBatchBO.GetFieldValueAsString('StoreBatch_ID');
    if NxIsEmptyOID(mStoreBatch_ID) then
      RaiseException('receipt_card.batch_missing field=StoreBatch_ID row_id=' + AReceiptCardRowBO.OID);

    mTargetBatchBO := mTargetBatches.AddNewObject;
    mTargetBatchBO.Prefill;
    mTargetBatchBO.SetFieldValueAsBoolean('NewBatch', False);
    mTargetBatchBO.SetFieldValueAsString('StoreBatch_ID', mStoreBatch_ID);
    mTargetBatchBO.SetFieldValueAsFloat('UnitQuantity', mSourceBatchBO.GetFieldValueAsFloat('UnitQuantity'));
  end;
end;


procedure Fill_BillOfDelivery_From_ReceiptCard(ABillOfDeliveryBO: TNxCustomBusinessObject;
  AReceiptRowsByReceivedOrderRow_ID: TStringList);
var
  mBillOfDeliveryRows: TNxCustomBusinessMonikerCollection;
  mReceiptCardRowBO, mBillOfDeliveryRowBO: TNxCustomBusinessObject;
  mProcessedRow_IDs: TStringList;
  mReceivedOrderRow_ID: String;
  i, mRowIndex: Integer;
begin
  mProcessedRow_IDs := TStringList.Create;
  try
    mBillOfDeliveryRows := ABillOfDeliveryBO.GetLoadedCollectionMonikerForFieldCode(
      ABillOfDeliveryBO.GetFieldCode('Rows'));
    for i := 0 to mBillOfDeliveryRows.Count - 1 do
    begin
      mBillOfDeliveryRowBO := mBillOfDeliveryRows.BusinessObject[i];
      if NxIsEmptyOID(mBillOfDeliveryRowBO.GetFieldValueAsString('StoreCard_ID')) then
        Continue;

      mReceivedOrderRow_ID := mBillOfDeliveryRowBO.GetFieldValueAsString('ProvideRow_ID');
      if NxIsEmptyOID(mReceivedOrderRow_ID) then
        RaiseException('bill_of_delivery.missing field=Rows.ProvideRow_ID row_id=' + mBillOfDeliveryRowBO.OID);

      mRowIndex := AReceiptRowsByReceivedOrderRow_ID.IndexOf(mReceivedOrderRow_ID);
      if mRowIndex < 0 then
        RaiseException('bill_of_delivery.row_mapping_not_found received_order_row_id=' + mReceivedOrderRow_ID);
      if mProcessedRow_IDs.IndexOf(mReceivedOrderRow_ID) >= 0 then
        RaiseException('bill_of_delivery.row_mapping_duplicate received_order_row_id=' + mReceivedOrderRow_ID);

      mReceiptCardRowBO := TNxCustomBusinessObject(
        AReceiptRowsByReceivedOrderRow_ID.Objects[mRowIndex]);
      if not Assigned(mReceiptCardRowBO) then begin
        if mBillOfDeliveryRowBO.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID') <>
          cMQ_IO_TransportStoreCardCategory_ID then
          RaiseException('bill_of_delivery.receipt_row_missing received_order_row_id=' + mReceivedOrderRow_ID);

        // Keep transport quantities and units supplied by the order import.
        mProcessedRow_IDs.Add(mReceivedOrderRow_ID);
        Continue;
      end;
      if mReceiptCardRowBO.GetFieldValueAsString('StoreCard_ID') <>
        mBillOfDeliveryRowBO.GetFieldValueAsString('StoreCard_ID') then
        RaiseException('bill_of_delivery.store_card_mismatch received_order_row_id=' + mReceivedOrderRow_ID);

      Copy_ReceiptCard_Row_To_BillOfDelivery_Row(mReceiptCardRowBO, mBillOfDeliveryRowBO);
      mProcessedRow_IDs.Add(mReceivedOrderRow_ID);
    end;

    for i := 0 to AReceiptRowsByReceivedOrderRow_ID.Count - 1 do begin
      // Transport need not produce a delivery row.
      if not Assigned(AReceiptRowsByReceivedOrderRow_ID.Objects[i]) then
        Continue;
      if mProcessedRow_IDs.IndexOf(AReceiptRowsByReceivedOrderRow_ID.Strings[i]) < 0 then
        RaiseException('bill_of_delivery.unused_receipt_row received_order_row_id=' + AReceiptRowsByReceivedOrderRow_ID.Strings[i]);
    end;
  finally
    mProcessedRow_IDs.Free;
  end;
end;


procedure Synchronize_IssuedInvoice_Row_Quantities(AIssuedInvoiceBO: TNxCustomBusinessObject; ABillOfDeliveryBO: TNxCustomBusinessObject);
var
  mIssuedInvoiceRows, mBillOfDeliveryRows: TNxCustomBusinessMonikerCollection;
  mIssuedInvoiceRowBO, mBillOfDeliveryRowBO: TNxCustomBusinessObject;
  i, j: Integer;
begin
  mIssuedInvoiceRows := AIssuedInvoiceBO.GetLoadedCollectionMonikerForFieldCode(AIssuedInvoiceBO.GetFieldCode('Rows'));
  mBillOfDeliveryRows := ABillOfDeliveryBO.GetLoadedCollectionMonikerForFieldCode(ABillOfDeliveryBO.GetFieldCode('Rows'));

  for i := 0 to mIssuedInvoiceRows.Count - 1 do
  begin
    mIssuedInvoiceRowBO := mIssuedInvoiceRows.BusinessObject[i];
    if not NxIsEmptyOID(mIssuedInvoiceRowBO.GetFieldValueAsString('ProvideRow_ID')) then
    begin
      for j := 0 to mBillOfDeliveryRows.Count - 1 do
      begin
        mBillOfDeliveryRowBO := mBillOfDeliveryRows.BusinessObject[j];
        if mIssuedInvoiceRowBO.GetFieldValueAsString('ProvideRow_ID') = mBillOfDeliveryRowBO.OID then
        begin
          mIssuedInvoiceRowBO.SetFieldValueAsFloat('Quantity', mBillOfDeliveryRowBO.GetFieldValueAsFloat('Quantity'));
          mIssuedInvoiceRowBO.SetFieldValueAsString('QUnit', mBillOfDeliveryRowBO.GetFieldValueAsString('QUnit'));
          mIssuedInvoiceRowBO.SetFieldValueAsFloat('UnitRate', mBillOfDeliveryRowBO.GetFieldValueAsFloat('UnitRate'));
          Break;
        end;
      end;
    end;
  end;
end;


procedure Load_Invoice_Order_Amounts(AInvoice, ADelivery: TNxCustomBusinessObject; AOrderIDs: TStringList; var AGross, ANet: TStringDynArray);
var
  mInvoiceRows, mDeliveryRows: TNxCustomBusinessMonikerCollection;
  mInvoiceRow, mDeliveryRow: TNxCustomBusinessObject;
  mDeliveryRowID: String;
  i, j, mOrderIndex: Integer;
begin
  SetLength(AGross, AOrderIDs.Count);
  SetLength(ANet, AOrderIDs.Count);
  for i := 0 to AOrderIDs.Count - 1 do begin
    AGross[i] := '0';
    ANet[i] := '0';
  end;
  mInvoiceRows := AInvoice.GetLoadedCollectionMonikerForFieldCode(AInvoice.GetFieldCode('Rows'));
  mDeliveryRows := ADelivery.GetLoadedCollectionMonikerForFieldCode(ADelivery.GetFieldCode('Rows'));
  for i := 0 to mInvoiceRows.Count - 1 do begin
    mInvoiceRow := mInvoiceRows.BusinessObject[i];
    mDeliveryRowID := mInvoiceRow.GetFieldValueAsString('ProvideRow_ID');
    if NxIsEmptyOID(mDeliveryRowID) then
      Continue;
    for j := 0 to mDeliveryRows.Count - 1 do begin
      mDeliveryRow := mDeliveryRows.BusinessObject[j];
      if mDeliveryRow.OID <> mDeliveryRowID then
        Continue;
      mOrderIndex := AOrderIDs.IndexOf(mDeliveryRow.GetFieldValueAsString('Provide_ID'));
      if mOrderIndex >= 0 then begin
        AGross[mOrderIndex] := NxFloatToIBStr(NxIBStrToFloat(AGross[mOrderIndex]) +
          mInvoiceRow.GetFieldValueAsFloat('TAmount'));
        ANet[mOrderIndex] := NxFloatToIBStr(NxIBStrToFloat(ANet[mOrderIndex]) +
          mInvoiceRow.GetFieldValueAsFloat('TAmountWithoutVAT'));
      end;
      Break;
    end;
  end;
end;


procedure Import_VAT_Deposit_Row(AInvoice: TNxCustomBusinessObject; ADepositID, ARowID: String; AAmount: Currency);
var
  mManager: TNxDocumentImportManager;
  mParams: TNxParameters;
begin
  mManager := NxCreateDocumentImportManager(AInvoice.ObjectSpace, Class_VATIssuedDepositInvoice, Class_IssuedInvoice);
  try
    mParams := TNxParameters.Create;
    try
      mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := AInvoice.GetFieldValueAsString('DocQueue_ID');
      mParams.GetOrCreateParam(dtString, 'SelectedRows').AsString := ARowID;
      mParams.GetOrCreateParam(dtString, 'DepositAmounts').AsString := FloatToStr(AAmount);
      mManager.AddInputDocument(ADepositID);
      mManager.OutputDocument := AInvoice;
      mManager.LoadParams(mParams);
      mManager.Execute;
    finally
      mParams.Free;
    end;
  finally
    mManager.Free;
  end;
end;


procedure Import_VAT_Deposits(AInvoice: TNxCustomBusinessObject; AOrderIDs: TStringList; var AGross, ANet: TStringDynArray);
var
  mRows: TMemoryDataset;
  mOS: TNxCustomObjectSpace;
  mDeposit: TNxCustomBusinessObject;
  mCurrencyID, mDepositID: String;
  mInvoiceDate: TDateTime;
  mNet, mGross, mLimit, mAmount, mGrossBefore, mNetBefore, mGrossUsed, mNetUsed: Currency;
  mDepositGross, mDepositNet: Currency;
  mOrderGross, mOrderNet: Currency;
  mPricesWithVAT, mDepositChecked: Boolean;
  i: Integer;
begin
  if not AInvoice.GetFieldValueAsBoolean('VATDocument') then
    Exit;
  mOS := AInvoice.ObjectSpace;
  mPricesWithVAT := AInvoice.GetFieldValueAsBoolean('PricesWithVAT');
  mCurrencyID := AInvoice.GetFieldValueAsString('Currency_ID');
  mInvoiceDate := AInvoice.GetFieldValueAsDateTime('DocDate$DATE');
  for i := 0 to AOrderIDs.Count - 1 do begin
    mOrderGross := NxIBStrToFloat(AGross[i]);
    mOrderNet := NxIBStrToFloat(ANet[i]);
    if mOrderGross <= 0 then
      Continue;
    mRows := TMemoryDataset.Create(nil);
    mDeposit := nil;
    try
      mDeposit := mOS.CreateObject(Class_VATIssuedDepositInvoice);
      mDepositID := '';
      mDepositChecked := False;
      mOS.SQLSelect2(
        'SELECT D.ID AS DepositID, R.ID AS RowID,' +
        ' R.TAmount - R.UsedAmount - R.CreditAmount AS RemainingGross,' +
        ' R.TAmountWithoutVAT - R.UsedAmountWithoutVAT - R.CreditAmountWithoutVAT AS RemainingNet' +
        ' FROM VATIssuedDInvoices D JOIN VATIssuedDInvoices2 R ON R.Parent_ID = D.ID' +
        ' WHERE R.RowType = 4 AND D.DocDate$DATE < ' + IntToStr(Trunc(mInvoiceDate) + 1) +
        ' AND EXISTS (' +
        ' SELECT 1 FROM IssuedDepositUsages U JOIN IssuedDInvoices Z ON Z.ID = U.DepositDocument_ID' +
        ' WHERE U.PDocument_ID = D.ID AND Z.ReceivedOrder_ID = ' + QuotedStr(AOrderIDs[i]) + ')' +
        ' ORDER BY D.DocDate$DATE, D.ID, R.PosIndex, R.ID', mRows);
      if not mRows.Active then
        Continue;
      mRows.First;
      while not mRows.EOF do begin
        if mRows.FieldByName('DepositID').AsString <> mDepositID then begin
          mDepositID := mRows.FieldByName('DepositID').AsString;
          mDeposit.Load(mDepositID, nil);
          mDepositChecked := False;
          // CorrectionAmount fields are calculated by the BO.
          mDepositGross := mDeposit.GetFieldValueAsFloat('Amount') -
            mDeposit.GetFieldValueAsFloat('UsedAmount') - mDeposit.GetFieldValueAsFloat('CreditAmount') -
            mDeposit.GetFieldValueAsFloat('CorrectionAmount');
          mDepositNet := mDeposit.GetFieldValueAsFloat('AmountWithoutVAT') -
            mDeposit.GetFieldValueAsFloat('UsedAmountWithoutVAT') -
            mDeposit.GetFieldValueAsFloat('CreditAmountWithoutVAT') -
            mDeposit.GetFieldValueAsFloat('CorrectionAmountWithoutVAT');
        end;
        mGross := mRows.FieldByName('RemainingGross').AsFloat;
        mNet := mRows.FieldByName('RemainingNet').AsFloat;
        if mDepositGross < mGross then
          mGross := mDepositGross;
        if mDepositNet < mNet then
          mNet := mDepositNet;
        mLimit := mOrderGross;
        mAmount := mGross;
        if not mPricesWithVAT then begin
          mLimit := mOrderNet;
          mAmount := mNet;
        end;
        if (mGross > 0) and (mNet > 0) and (mLimit > 0) then begin
          mGrossBefore := AInvoice.GetFieldValueAsFloat('Amount');
          mNetBefore := AInvoice.GetFieldValueAsFloat('AmountWithoutVAT');
          if mPricesWithVAT then begin
            if mGrossBefore < mLimit then
              mLimit := mGrossBefore;
          end else if mNetBefore < mLimit then
            mLimit := mNetBefore;
          if mAmount > mLimit then
            mAmount := mLimit;
          if mAmount > 0 then begin
            if not mDepositChecked then begin
              if mDeposit.GetFieldValueAsString('Currency_ID') <> mCurrencyID then
                RaiseException('invoice.deposit.currency_mismatch vat_deposit_id=' + mDepositID);
              if mOS.SQLSelectFirstAsExtended(
                'SELECT COUNT(DISTINCT Z.ReceivedOrder_ID) FROM IssuedDepositUsages U' +
                ' JOIN IssuedDInvoices Z ON Z.ID = U.DepositDocument_ID' +
                ' WHERE U.PDocument_ID = ' + QuotedStr(mDepositID) +
                ' AND Z.ReceivedOrder_ID IS NOT NULL', 0) > 1 then
                RaiseException('invoice.deposit.ambiguous_order vat_deposit_id=' + mDepositID);
              mDepositChecked := True;
            end;
            Import_VAT_Deposit_Row(AInvoice, mDepositID, mRows.FieldByName('RowID').AsString, mAmount);
            mGrossUsed := mGrossBefore - AInvoice.GetFieldValueAsFloat('Amount');
            mNetUsed := mNetBefore - AInvoice.GetFieldValueAsFloat('AmountWithoutVAT');
            if (mGrossUsed <= 0) or (mNetUsed <= 0) or
               (mGrossUsed > mOrderGross) or (mNetUsed > mOrderNet) or
               (mGrossUsed > mGrossBefore) or (mNetUsed > mNetBefore) then
              RaiseException('invoice.deposit.invalid_vat_amount vat_deposit_row_id=' + mRows.FieldByName('RowID').AsString);
            mOrderGross := mOrderGross - mGrossUsed;
            mOrderNet := mOrderNet - mNetUsed;
            mDepositGross := mDepositGross - mGrossUsed;
            mDepositNet := mDepositNet - mNetUsed;
          end;
        end;
        mRows.Next;
      end;
      AGross[i] := NxFloatToIBStr(mOrderGross);
      ANet[i] := NxFloatToIBStr(mOrderNet);
    finally
      mDeposit.Free;
      mRows.Free;
    end;
  end;
end;


procedure Attach_Paid_Deposits(AInvoice: TNxCustomBusinessObject;
  AOrderIDs: TStringList; AGross: TStringDynArray);
var
  mOS: TNxCustomObjectSpace;
  mDeposit, mUsage: TNxCustomBusinessObject;
  mDepositIDs: TStringList;
  mPayments: TMemoryDataset;
  mCurrencyID: String;
  mPaymentDate: TDateTime;
  mAvailable, mLocalAvailable, mAmount, mInvoiceRemaining, mPaid: Currency;
  mOrderGross: Currency;
  i, j: Integer;
begin
  mInvoiceRemaining := AInvoice.GetFieldValueAsFloat('Amount') -
    AInvoice.GetFieldValueAsFloat('PaidAmount') - AInvoice.GetFieldValueAsFloat('CreditAmount');
  if mInvoiceRemaining <= 0 then
    Exit;
  mOS := AInvoice.ObjectSpace;
  mCurrencyID := AInvoice.GetFieldValueAsString('Currency_ID');
  mPaymentDate := AInvoice.GetFieldValueAsDateTime('VATDate$DATE');
  if (not AInvoice.GetFieldValueAsBoolean('VATDocument')) or (mPaymentDate <= 0) then
    mPaymentDate := AInvoice.GetFieldValueAsDateTime('DocDate$DATE');
  mDepositIDs := TStringList.Create;
  mDeposit := nil;
  mPayments := nil;
  try
    mDeposit := mOS.CreateObject(Class_IssuedDepositInvoice);
    mPayments := TMemoryDataset.Create(nil);
    for i := 0 to AOrderIDs.Count - 1 do begin
      mOrderGross := NxIBStrToFloat(AGross[i]);
      if mOrderGross <= 0 then
        Continue;
      mDepositIDs.Clear;
      mOS.SQLSelect('SELECT ID FROM IssuedDInvoices WHERE ReceivedOrder_ID = ' +
        QuotedStr(AOrderIDs[i]) + ' AND Amount > UsedAmount ORDER BY DocDate$DATE, ID', mDepositIDs);
      for j := 0 to mDepositIDs.Count - 1 do begin
        if (mInvoiceRemaining <= 0) or (mOrderGross <= 0) then
          Break;
        mDeposit.Load(mDepositIDs[j], nil);
        mPayments.Close;
        mOS.SQLSelect2(
          'SELECT COALESCE(SUM(PAmount), 0) AS Paid, COALESCE(SUM(LocalPAmount), 0) AS LocalPaid' +
          ' FROM PaymentsForDocument(''10'', ' + QuotedStr(mDeposit.OID) +
          ', ' + IntToStr(Trunc(mPaymentDate)) + ')', mPayments);
        if not mPayments.Active then
          RaiseException('invoice.deposit.payments_unavailable deposit_id=' + mDeposit.OID);
        mPayments.First;
        mPaid := mPayments.FieldByName('Paid').AsFloat;
        mAvailable := mDeposit.GetFieldValueAsFloat('Amount');
        if mPaid < mAvailable then
          mAvailable := mPaid;
        mAvailable := mAvailable - mDeposit.GetFieldValueAsFloat('UsedAmount');
        if mAvailable <= 0 then
          Continue;
        if mDeposit.GetFieldValueAsString('Currency_ID') <> mCurrencyID then
          RaiseException('invoice.deposit.currency_mismatch deposit_id=' + mDeposit.OID);

        mLocalAvailable := mPayments.FieldByName('LocalPaid').AsFloat;
        if mDeposit.GetFieldValueAsFloat('LocalAmount') < mLocalAvailable then
          mLocalAvailable := mDeposit.GetFieldValueAsFloat('LocalAmount');
        mLocalAvailable := mLocalAvailable - mDeposit.GetFieldValueAsFloat('LocalUsedAmount');
        if mLocalAvailable <= 0 then
          RaiseException('invoice.deposit.invalid_local_amount deposit_id=' + mDeposit.OID);
        mAmount := mAvailable;
        if mAmount > mOrderGross then
          mAmount := mOrderGross;
        if mAmount > mInvoiceRemaining then
          mAmount := mInvoiceRemaining;
        mUsage := NxCreateDepositUsage(mDeposit, AInvoice);
        try
          mUsage.SetFieldValueAsDateTime('PaymentDate$DATE', mPaymentDate);
          mUsage.SetFieldValueAsFloat('Amount', mAmount);
          mUsage.SetFieldValueAsFloat('LocalAmount', SimpleRoundTo(mLocalAvailable * mAmount / mAvailable, -2));
          mUsage.Save;
        finally
          mUsage.Free;
        end;
        mOrderGross := mOrderGross - mAmount;
        mInvoiceRemaining := mInvoiceRemaining - mAmount;
      end;
    end;
  finally
    mPayments.Free;
    mDeposit.Free;
    mDepositIDs.Free;
  end;
end;


procedure Create_IssuedInvoice_From_ReceiptCard(AOS: TNxCustomObjectSpace; AReceiptCard_ID: String; var AIssuedInvoice_ID: String; var ABillOfDelivery_ID: String);
var
  mReceiptCardBO, mIssuedInvoiceBO: TNxCustomBusinessObject;
  mBillOfDeliveryBO: TNxCustomBusinessObject;
  mReceivedOrder_IDs, mReceivedOrderRow_IDs: TStringList;
  mImportManager: TNxDocumentImportManager;
  mImportParams: TNxParameters;
  mLinkedDocuments: TObjectList;
  mOrderGross, mOrderNet: TStringDynArray;
  i: Integer;
begin
  AIssuedInvoice_ID := '';
  ABillOfDelivery_ID := '';

  if NxIsEmptyOID(AReceiptCard_ID) then
    RaiseException('input.missing field=ReceiptCard_ID');

  mReceiptCardBO := AOS.CreateObject(Class_ReceiptCard);
  mReceivedOrder_IDs := TStringList.Create;
  mReceivedOrderRow_IDs := TStringList.Create;
  mImportManager := nil;
  mImportParams := nil;
  mLinkedDocuments := TObjectList.Create;
  mLinkedDocuments.OwnsObjects := False;
  try
    mReceiptCardBO.Load(AReceiptCard_ID, nil);
    Load_ReceivedOrder_ImportSources(mReceiptCardBO, mReceivedOrder_IDs, mReceivedOrderRow_IDs);

    mImportManager := NxCreateDocumentImportManager(AOS, Class_ReceivedOrder, Class_IssuedInvoice);
    for i := 0 to mReceivedOrder_IDs.Count - 1 do
      mImportManager.AddInputDocument(mReceivedOrder_IDs.Strings[i]);

    mImportParams := TNxParameters.Create;
    mImportParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := cMQ_II_DocQueue_ID_SFDS;
    mImportParams.GetOrCreateParam(dtString, 'StoreDocQueue_ID').AsString := cMQ_BOD_DocQueue_ID_SDDS;
    mImportParams.GetOrCreateParam(dtString, 'SelectedRows').AsString :=
      mReceivedOrderRow_IDs.Text;
    mImportManager.LoadParams(mImportParams);
    mImportManager.SelectedHeader := mImportManager.InputDocuments[0];
    mImportManager.Execute;

    mIssuedInvoiceBO := mImportManager.OutputDocument;
    mIssuedInvoiceBO.SetFieldValueAsString('DocQueue_ID', cMQ_II_DocQueue_ID_SFDS);
    mIssuedInvoiceBO.SetFieldValueAsString('StoreDocQueue_ID', cMQ_BOD_DocQueue_ID_SDDS);

    TNxIssuedInvoice(mIssuedInvoiceBO).GetLinkedDocuments(mLinkedDocuments);
    mBillOfDeliveryBO := TNxCustomBusinessObject(mLinkedDocuments.Items[0]);
    Fill_BillOfDelivery_From_ReceiptCard(mBillOfDeliveryBO, mReceivedOrderRow_IDs);
    Synchronize_IssuedInvoice_Row_Quantities(mIssuedInvoiceBO, mBillOfDeliveryBO);

    Load_Invoice_Order_Amounts(mIssuedInvoiceBO, mBillOfDeliveryBO, mReceivedOrder_IDs, mOrderGross, mOrderNet);
    Import_VAT_Deposits(mIssuedInvoiceBO, mReceivedOrder_IDs, mOrderGross, mOrderNet);

    mImportManager.CheckOutputDocument;
    mIssuedInvoiceBO.Save;
    Attach_Paid_Deposits(mIssuedInvoiceBO, mReceivedOrder_IDs, mOrderGross);
    AIssuedInvoice_ID := mIssuedInvoiceBO.OID;
    ABillOfDelivery_ID := mBillOfDeliveryBO.OID;
  finally
    mLinkedDocuments.Free;
    mImportParams.Free;
    mImportManager.Free;
    mReceivedOrderRow_IDs.Free;
    mReceivedOrder_IDs.Free;
    mReceiptCardBO.Free;
  end;
end;


begin
end.
