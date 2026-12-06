uses '.const', '.BillOfDelivery', '.API';

const
  cMQ_RC_DocumentType = '20';
  cMQ_RC_State_New = 0;
  cMQ_RC_State_Done = 1;
  cMQ_RC_State_Error = 2;
  cMQ_RC_State_Processing = 3;
  cMQ_RC_State_CallbackPending = 4;
  cMQ_RC_SourceInstanceKey = 'CZ';
  cMQ_RC_SourceObjectName = 'BillsOfDelivery';


procedure Set_ReceiptCard_MessageQueue_Result(AMessageQueueBO: TNxCustomBusinessObject; AState: Integer; AResultMessage: String);
begin
  AMessageQueueBO.SetFieldValueAsInteger('X_MQ_State', AState);
  AMessageQueueBO.SetFieldValueAsString('X_MQ_ResultMessage', AResultMessage);
  AMessageQueueBO.Save;
end;


function Is_ReceiptCard_Callback_Response_Successful(AResponseJSON: TJSONSuperObject): Boolean;
begin
  Result := False;
  if not Assigned(AResponseJSON) then
    Exit;

  Result :=
    (
      not NxIsEmptyOID(AResponseJSON.S['ID']) or
      not NxIsEmptyOID(AResponseJSON.S['id'])
    ) and
    (LowerCase(AResponseJSON.S['status']) <> 'error') and
    (LowerCase(AResponseJSON.S['error']) <> 'error');
end;


function Get_ReceiptCard_Callback_ErrorMessage(AResponseJSON: TJSONSuperObject): String;
var
  mHTTPStatus: String;
begin
  if not Assigned(AResponseJSON) then begin
    Result := 'API did not return a response.';
    Exit;
  end;

  mHTTPStatus := AResponseJSON.S['statusMessage'];
  Result := AResponseJSON.S['responseText'];
  if NxIsBlank(Result) then Result := AResponseJSON.S['except'];
  if NxIsBlank(Result) then Result := AResponseJSON.S['description'];
  if NxIsBlank(Result) then Result := AResponseJSON.S['message'];
  if NxIsBlank(Result) and (LowerCase(AResponseJSON.S['error']) <> 'error') then
    Result := AResponseJSON.S['error'];
  if NxIsBlank(Result) then Result := AResponseJSON.AsString;

  if not NxIsBlank(mHTTPStatus) then
    Result := 'HTTP ' + mHTTPStatus + ': ' + Result;
end;


procedure Update_Source_BillOfDelivery(AOS: TNxCustomObjectSpace;
  ASourceBillOfDelivery_ID, ATargetBillOfDelivery_ID: String);
var
  mSourceJSON, mUpdateJSON, mStateJSON, mResultJSON: TJSONSuperObject;
  mSource_ID, mExternalID, mPMState_ID: String;
begin
  if NxIsEmptyOID(ASourceBillOfDelivery_ID) then
    RaiseException('input.missing field=BillOfDelivery_ID');
  if NxIsEmptyOID(ATargetBillOfDelivery_ID) then
    RaiseException('callback.missing target_bill_of_delivery_id');

  mSourceJSON := nil;
  mUpdateJSON := TJSONSuperObject.Create;
  mStateJSON := TJSONSuperObject.Create;
  mResultJSON := nil;
  try
    mSourceJSON := API_GET(AOS, cMQ_RC_SourceObjectName + '/' +
      ASourceBillOfDelivery_ID + '?select=ID,X_ExternalID,PMState_ID');
    if not Is_ReceiptCard_Callback_Response_Successful(mSourceJSON) then
      RaiseException('callback.source_read_failed error=' +
        Get_ReceiptCard_Callback_ErrorMessage(mSourceJSON));
    mSource_ID := mSourceJSON.S['id'];
    if NxIsEmptyOID(mSource_ID) then mSource_ID := mSourceJSON.S['ID'];
    if mSource_ID <> ASourceBillOfDelivery_ID then
      RaiseException('callback.source_id_mismatch id=' + mSource_ID);
    mExternalID := mSourceJSON.S['x_externalid'];
    if NxIsEmptyOID(mExternalID) then mExternalID := mSourceJSON.S['X_ExternalID'];
    mPMState_ID := mSourceJSON.S['pmstate_id'];
    if NxIsEmptyOID(mPMState_ID) then mPMState_ID := mSourceJSON.S['PMState_ID'];

    if not NxIsEmptyOID(mExternalID) and (mExternalID <> ATargetBillOfDelivery_ID) then
      RaiseException('callback.external_id_conflict source_bill_of_delivery_id=' +
        ASourceBillOfDelivery_ID + ' external_id=' + mExternalID);
    if mPMState_ID = cMQ_CZ_BOD_PMState_ID_SYNC_OK then begin
      if mExternalID <> ATargetBillOfDelivery_ID then
        RaiseException('callback.synchronized_without_matching_external_id');
      Exit;
    end;
    if mPMState_ID <> cMQ_CZ_BOD_PMState_ID_SYNC_PROCESSING then
      RaiseException('callback.unexpected_state source_bill_of_delivery_id=' +
        ASourceBillOfDelivery_ID + ' state=' + mPMState_ID);

    // Avoid repeating the CZ AfterSave PDF/printing hook on a retry.
    if NxIsEmptyOID(mExternalID) then begin
      mUpdateJSON.S['X_ExternalID'] := ATargetBillOfDelivery_ID;
      mResultJSON := API_PUT(AOS, mUpdateJSON, cMQ_RC_SourceObjectName,
        ASourceBillOfDelivery_ID);
      if not Is_ReceiptCard_Callback_Response_Successful(mResultJSON) then
        RaiseException('callback.external_id_failed source_bill_of_delivery_id=' +
          ASourceBillOfDelivery_ID + ' error=' +
          Get_ReceiptCard_Callback_ErrorMessage(mResultJSON));
      mResultJSON.Free;
      mResultJSON := nil;
    end;

    mStateJSON.S['pmstate_id'] := cMQ_CZ_BOD_PMState_ID_SYNC_OK;
    mResultJSON := API_PUT(AOS, mStateJSON, cMQ_RC_SourceObjectName,
      ASourceBillOfDelivery_ID, 'pmchangestate');
    if not Is_ReceiptCard_Callback_Response_Successful(mResultJSON) then
      RaiseException(
        'callback.state_failed source_bill_of_delivery_id=' + ASourceBillOfDelivery_ID +
        ' target_bill_of_delivery_id=' + ATargetBillOfDelivery_ID +
        ' error=' + Get_ReceiptCard_Callback_ErrorMessage(mResultJSON));
  finally
    mResultJSON.Free;
    mStateJSON.Free;
    mUpdateJSON.Free;
    mSourceJSON.Free;
  end;
end;


procedure Load_ReceiptCard_ImportSources(AOS: TNxCustomObjectSpace; ARowsJSON: TJSONSuperObjectArray; AIssuedOrder_IDs: TStringList; AIssuedOrderRow_IDs: TStringList);
var
  i: Integer;
  mIssuedOrder_ID, mIssuedOrderRow_ID: String;
begin
  AIssuedOrder_IDs.Clear;
  AIssuedOrderRow_IDs.Clear;

  if not Assigned(ARowsJSON) then
    RaiseException('input.missing field=Rows');
  if ARowsJSON.Length = 0 then
    RaiseException('input.empty field=Rows');

  for i := 0 to ARowsJSON.Length - 1 do begin
    mIssuedOrderRow_ID := ARowsJSON.O[i].S['XProvideRowID'];
    if NxIsEmptyOID(mIssuedOrderRow_ID) then
      RaiseException('input.missing field=Rows.XProvideRowID row=' + IntToStr(i));

    mIssuedOrder_ID := AOS.SQLSelectFirstAsString(
      'SELECT Parent_ID FROM IssuedOrders2 WHERE ID = ' + QuotedStr(mIssuedOrderRow_ID), '');
    if NxIsEmptyOID(mIssuedOrder_ID) then
      RaiseException('lookup.not_found table=IssuedOrders2 id=' + mIssuedOrderRow_ID);

    if AIssuedOrder_IDs.IndexOf(mIssuedOrder_ID) < 0 then
      AIssuedOrder_IDs.Add(mIssuedOrder_ID);
    if AIssuedOrderRow_IDs.IndexOf(mIssuedOrderRow_ID) >= 0 then
      RaiseException('input.duplicate field=Rows.XProvideRowID id=' + mIssuedOrderRow_ID);
    AIssuedOrderRow_IDs.Add(mIssuedOrderRow_ID);
  end;
end;


function Find_ReceiptCard_Row_JSON(ARowsJSON: TJSONSuperObjectArray; AIssuedOrderRow_ID: String): TJSONSuperObject;
var
  i: Integer;
begin
  Result := nil;
  if not Assigned(ARowsJSON) then
    Exit;

  for i := 0 to ARowsJSON.Length - 1 do begin
    if ARowsJSON.O[i].S['XProvideRowID'] = AIssuedOrderRow_ID then begin
      Result := ARowsJSON.O[i];
      Exit;
    end;
  end;
end;


procedure Fill_ReceiptCard_Row_Batches(AOS: TNxCustomObjectSpace; AReceiptCardRow: TNxCustomBusinessObject;
  ARowJSON: TJSONSuperObject);
var
  mBatchesJSON: TJSONSuperObjectArray;
  mBatchRows: TNxCustomBusinessMonikerCollection;
  mBatchRow: TNxCustomBusinessObject;
  mStoreBatch_ID, mStoreBatchName: String;
  i: Integer;
begin
  mBatchesJSON := ARowJSON.A['DocRowBatches'];
  if not Assigned(mBatchesJSON) then
    Exit;
  if mBatchesJSON.Length = 0 then
    Exit;

  mBatchRows := AReceiptCardRow.GetCollectionMonikerForFieldCode(
    AReceiptCardRow.GetFieldCode('DocRowBatches'));
  for i := 0 to mBatchesJSON.Length - 1 do begin
    mStoreBatchName := mBatchesJSON.O[i].S['StoreBatchName'];
    if NxIsBlank(mStoreBatchName) then
      RaiseException('input.missing field=Rows.DocRowBatches.StoreBatchName row_id=' +
        ARowJSON.S['XProvideRowID']);

    mStoreBatch_ID := AOS.SQLSelectFirstAsString(
      'SELECT ID FROM StoreBatches' +
      ' WHERE StoreCard_ID = ' + QuotedStr(AReceiptCardRow.GetFieldValueAsString('StoreCard_ID')) +
      ' AND Name = ' + QuotedStr(mStoreBatchName), '');

    mBatchRow := mBatchRows.AddNewObject;
    mBatchRow.Prefill;
    if NxIsEmptyOID(mStoreBatch_ID) then begin
      mBatchRow.SetFieldValueAsBoolean('NewBatch', True);
      mBatchRow.SetFieldValueAsString('NewBatchName', mStoreBatchName);
      mBatchRow.SetFieldValueAsDateTime('NewBatchExpirationDate$Date', mBatchesJSON.O[i].DT8601['Expiry']);
      mBatchRow.SetFieldValueAsString('NewBatchSpecification', mBatchesJSON.O[i].S['StoreBatchSpecification']);
    end else begin
      mBatchRow.SetFieldValueAsBoolean('NewBatch', False);
      mBatchRow.SetFieldValueAsString('StoreBatch_ID', mStoreBatch_ID);
    end;
    mBatchRow.SetFieldValueAsFloat('UnitQuantity',
      mBatchesJSON.O[i].D['Quantity']);
  end;
end;


function Create_ReceiptCard_From_Message(AOS: TNxCustomObjectSpace; AMessageQueueBO: TNxCustomBusinessObject): String;
var
  mJSON, mRowJSON: TJSONSuperObject;
  mRowsJSON: TJSONSuperObjectArray;
  mIssuedOrder_IDs, mIssuedOrderRow_IDs, mProcessedRow_IDs: TStringList;
  mImportManager: TNxDocumentImportManager;
  mImportParams: TNxParameters;
  mReceiptCardBO, mReceiptCardRowBO: TNxCustomBusinessObject;
  mReceiptCardRows: TNxCustomBusinessMonikerCollection;
  mSourceDocument_ID, mSourceRow_ID, mSourceBODRow_ID: String;
  i: Integer;
begin
  Result := '';
  mJSON := nil;
  mIssuedOrder_IDs := TStringList.Create;
  mIssuedOrderRow_IDs := TStringList.Create;
  mProcessedRow_IDs := TStringList.Create;
  mImportManager := nil;
  mImportParams := nil;
  try
    if NxIsBlank(AMessageQueueBO.GetFieldValueAsString('X_MQ_JSON')) then
      RaiseException('input.missing field=X_MQ_JSON');

    mJSON := TJSONSuperObject.ParseString(AMessageQueueBO.GetFieldValueAsString('X_MQ_JSON'), True);
    if not Assigned(mJSON) then
      RaiseException('input.invalid field=X_MQ_JSON');

    mSourceDocument_ID := mJSON.S['BillOfDelivery_ID'];
    if NxIsEmptyOID(mSourceDocument_ID) then
      mSourceDocument_ID := mJSON.S['ID'];
    if NxIsEmptyOID(mSourceDocument_ID) then
      RaiseException('input.missing field=BillOfDelivery_ID');

    mRowsJSON := mJSON.A['Rows'];
    Load_ReceiptCard_ImportSources(AOS, mRowsJSON, mIssuedOrder_IDs, mIssuedOrderRow_IDs);

    mImportManager := NxCreateDocumentImportManager(AOS, Class_IssuedOrder, Class_ReceiptCard);
    for i := 0 to mIssuedOrder_IDs.Count - 1 do
      mImportManager.AddInputDocument(mIssuedOrder_IDs.Strings[i]);

    mImportParams := TNxParameters.Create;
    mImportParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := cMQ_RC_DocQueue_ID_SPDS;
    mImportParams.GetOrCreateParam(dtString, 'SelectedRows').AsString :=
      mIssuedOrderRow_IDs.Text;
    mImportManager.LoadParams(mImportParams);
    mImportManager.SelectedHeader := mImportManager.InputDocuments[0];
    mImportManager.Execute;

    mReceiptCardBO := mImportManager.OutputDocument;
    mReceiptCardBO.SetFieldValueAsString('DocQueue_ID', cMQ_RC_DocQueue_ID_SPDS);
    mReceiptCardBO.SetFieldValueAsString('U_CZBillOfDelivery_ID', mSourceDocument_ID);
    if not NxIsBlank(mJSON.S['DisplayName']) then
      mReceiptCardBO.SetFieldValueAsString('X_ExternalDocument', mJSON.S['DisplayName'])
    else
      mReceiptCardBO.SetFieldValueAsString('X_ExternalDocument', mJSON.S['ExternalNumber']);
    mReceiptCardBO.SetFieldValueAsDateTime('DocDate$DATE', mJSON.DT8601['DocDate']);

    mReceiptCardRows := mReceiptCardBO.GetLoadedCollectionMonikerForFieldCode(mReceiptCardBO.GetFieldCode('Rows'));
    for i := 0 to mReceiptCardRows.Count - 1 do begin
      mReceiptCardRowBO := mReceiptCardRows.BusinessObject[i];
      mSourceRow_ID := mReceiptCardRowBO.GetFieldValueAsString('ProvideRow_ID');
      mRowJSON := Find_ReceiptCard_Row_JSON(mRowsJSON, mSourceRow_ID);
      if not Assigned(mRowJSON) then
        RaiseException('import.unexpected_row issued_order_row_id=' + mSourceRow_ID);

      mReceiptCardRowBO.SetFieldValueAsString('X_StoreDocuments2_ID', mRowJSON.S['BODRowID']);
      mReceiptCardRowBO.SetFieldValueAsFloat('Quantity', mRowJSON.D['Quantity']);
      mReceiptCardRowBO.SetFieldValueAsString('QUnit', mRowJSON.S['QUnit']);
      mReceiptCardRowBO.SetFieldValueAsFloat('UnitRate', mRowJSON.D['UnitRate']);

      Fill_ReceiptCard_Row_Batches(AOS, mReceiptCardRowBO, mRowJSON);
      mProcessedRow_IDs.Add(mSourceRow_ID);
    end;

    for i := 0 to mIssuedOrderRow_IDs.Count - 1 do begin
      if mProcessedRow_IDs.IndexOf(mIssuedOrderRow_IDs.Strings[i]) < 0 then
        RaiseException('import.row_missing issued_order_row_id=' + mIssuedOrderRow_IDs.Strings[i]);
    end;

    mImportManager.CheckOutputDocument;
    mReceiptCardBO.Save;
    Result := mReceiptCardBO.OID;
  finally
    mImportParams.Free;
    mImportManager.Free;
    mProcessedRow_IDs.Free;
    mIssuedOrderRow_IDs.Free;
    mIssuedOrder_IDs.Free;
    mJSON.Free;
  end;
end;


function Has_ReceiptCard_For_Source(AOS: TNxCustomObjectSpace; ASourceBillOfDelivery_ID: String): Boolean;
var
  mReceiptCardBO: TNxCustomBusinessObject;
begin
  // U_ fields are stored in UserData, not in a StoreDocuments column.
  mReceiptCardBO := AOS.CreateObject(Class_ReceiptCard);
  try
    Result := not NxIsEmptyOID(AOS.SQLSelectFirstAsString(
      'SELECT A.ID FROM StoreDocuments A WHERE A.DocumentType = ' + QuotedStr('20') +
      ' AND EXISTS (SELECT 1 FROM UserData U WHERE U.ID = A.ID' +
      ' AND U.CLSID = ' + QuotedStr(Class_ReceiptCard) +
      ' AND U.FieldCode = ' + IntToStr(mReceiptCardBO.GetFieldCode('U_CZBillOfDelivery_ID')) +
      ' AND U.StringFieldValue = ' + QuotedStr(ASourceBillOfDelivery_ID) + ')', ''));
  finally
    mReceiptCardBO.Free;
  end;
end;


procedure Process_ReceiptCard_Message(AOS: TNxCustomObjectSpace; AMessageQueueBO: TNxCustomBusinessObject);
var
  mJSON: TJSONSuperObject;
  mSourceBillOfDelivery_ID, mSourceABRA: String;
  mReceiptCard_ID, mIssuedInvoice_ID, mBillOfDelivery_ID: String;
  mState: Integer;
  mCallbackPending, mOwnInvoiceTransaction: Boolean;
begin
  // A manual repeat of a completed message must not create any documents.
  mState := AMessageQueueBO.GetFieldValueAsInteger('X_MQ_State');
  if mState = cMQ_RC_State_Done then
    Exit;
  mJSON := nil;
  mCallbackPending := False;
  mSourceBillOfDelivery_ID := '';
  mReceiptCard_ID := '';
  mIssuedInvoice_ID := '';
  mBillOfDelivery_ID := '';
  try
    try
      if NxIsBlank(AMessageQueueBO.GetFieldValueAsString('X_MQ_JSON')) then
        RaiseException('input.missing field=X_MQ_JSON');

      mJSON := TJSONSuperObject.ParseString(AMessageQueueBO.GetFieldValueAsString('X_MQ_JSON'), True);
      if not Assigned(mJSON) then
        RaiseException('input.invalid field=X_MQ_JSON');

      mSourceABRA := Trim(AMessageQueueBO.GetFieldValueAsString('X_MQ_SourceABRA'));
      if (mSourceABRA <> '') and
        (UpperCase(mSourceABRA) <> cMQ_RC_SourceInstanceKey) then
        RaiseException('callback.unsupported source_abra=' + mSourceABRA);

      mSourceBillOfDelivery_ID := mJSON.S['BillOfDelivery_ID'];
      if NxIsEmptyOID(mSourceBillOfDelivery_ID) then
        mSourceBillOfDelivery_ID := mJSON.S['ID'];
      if NxIsEmptyOID(mSourceBillOfDelivery_ID) then
        RaiseException('input.missing field=BillOfDelivery_ID');

      if mState = cMQ_RC_State_New then begin
        if Has_ReceiptCard_For_Source(AOS, mSourceBillOfDelivery_ID) then
          RaiseException('receipt_card.recovery_required reason=source_already_imported');
        if not NxIsEmptyOID(mJSON.S['_MQProcessing.ReceiptCard_ID']) or
           not NxIsEmptyOID(mJSON.S['_MQProcessing.IssuedInvoice_ID']) or
           not NxIsEmptyOID(mJSON.S['_MQProcessing.BillOfDelivery_ID']) then
          RaiseException('receipt_card.recovery_required reason=created_state_with_document_ids');
        Set_ReceiptCard_MessageQueue_Result(AMessageQueueBO, cMQ_RC_State_Processing,
          'receipt_card.processing source_bill_of_delivery_id=' + mSourceBillOfDelivery_ID);

        mReceiptCard_ID := Create_ReceiptCard_From_Message(AOS, AMessageQueueBO);
        mJSON.S['_MQProcessing.ReceiptCard_ID'] := mReceiptCard_ID;
        AMessageQueueBO.SetFieldValueAsString('X_MQ_JSON', mJSON.AsString);
        AMessageQueueBO.Save;
        mOwnInvoiceTransaction := not AOS.InTransaction;
        if mOwnInvoiceTransaction then
          AOS.StartTransaction(taReadCommited);
        try
          Create_IssuedInvoice_From_ReceiptCard(AOS, mReceiptCard_ID,
            mIssuedInvoice_ID, mBillOfDelivery_ID);
          mJSON.S['_MQProcessing.IssuedInvoice_ID'] := mIssuedInvoice_ID;
          mJSON.S['_MQProcessing.BillOfDelivery_ID'] := mBillOfDelivery_ID;
          AMessageQueueBO.SetFieldValueAsString('X_MQ_JSON', mJSON.AsString);
          Set_ReceiptCard_MessageQueue_Result(AMessageQueueBO, cMQ_RC_State_CallbackPending,
            'callback.pending source_bill_of_delivery_id=' + mSourceBillOfDelivery_ID +
            ' bill_of_delivery_id=' + mBillOfDelivery_ID);
          if mOwnInvoiceTransaction then
            AOS.Commit;
        except
          if not mOwnInvoiceTransaction then
            RaiseException(ExceptionMessage);
          AOS.RollBack;
          mJSON.S['_MQProcessing.IssuedInvoice_ID'] := '';
          mJSON.S['_MQProcessing.BillOfDelivery_ID'] := '';
          AMessageQueueBO.SetFieldValueAsString('X_MQ_JSON', mJSON.AsString);
          RaiseException(ExceptionMessage);
        end;
        // Do not call CZ while this invocation still owns the local writes.
        // The next queue run sends the callback using the saved document IDs.
        Exit;
      end;

      // Processing/Not Processed may have partially created documents.
      // Only Callback Pending is allowed to resume automatically.
      if mState <> cMQ_RC_State_CallbackPending then
        RaiseException('receipt_card.recovery_required state=' + IntToStr(mState));
      mReceiptCard_ID := mJSON.S['_MQProcessing.ReceiptCard_ID'];
      mIssuedInvoice_ID := mJSON.S['_MQProcessing.IssuedInvoice_ID'];
      mBillOfDelivery_ID := mJSON.S['_MQProcessing.BillOfDelivery_ID'];
      if NxIsEmptyOID(mReceiptCard_ID) or NxIsEmptyOID(mIssuedInvoice_ID) or
         NxIsEmptyOID(mBillOfDelivery_ID) then
        RaiseException('receipt_card.recovery_required reason=incomplete_callback_checkpoint');

      mCallbackPending := True;
      Update_Source_BillOfDelivery(AOS, mSourceBillOfDelivery_ID,
        mBillOfDelivery_ID);

      Set_ReceiptCard_MessageQueue_Result(AMessageQueueBO, cMQ_RC_State_Done,
        'receipt_card.processed id=' + mReceiptCard_ID +
        ' issued_invoice_id=' + mIssuedInvoice_ID +
        ' bill_of_delivery_id=' + mBillOfDelivery_ID +
        ' source_updated id=' + mSourceBillOfDelivery_ID);
    except
      if mCallbackPending then begin
        // Includes a lost response or a failed local save after successful CZ update.
        Set_ReceiptCard_MessageQueue_Result(AMessageQueueBO,
          cMQ_RC_State_CallbackPending, 'callback.pending error=' + ExceptionMessage);
      end else
        Set_ReceiptCard_MessageQueue_Result(AMessageQueueBO,
          cMQ_RC_State_Error, ExceptionMessage);
    end;
  finally
    mJSON.Free;
  end;
end;


begin
end.
