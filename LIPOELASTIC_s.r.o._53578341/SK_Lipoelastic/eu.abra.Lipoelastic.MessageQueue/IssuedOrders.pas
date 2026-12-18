uses '.const', '.IssuedOrder_JSON', '.API', '.MQLog', 'FoxEntry';



function Get_Firm_ID_ByOrgIdentNumber(AOS: TNxCustomObjectSpace; AOrgIdentNumber: String): String;
begin
  if NxIsBlank(AOrgIdentNumber) then begin
    RaiseException('Pro dohledání firmy není zadané IČO.');
  end;

  Result := AOS.SQLSelectFirstAsString('SELECT ID FROM Firms WHERE Firm_ID IS NULL AND Hidden = ' + QuotedStr('N') + ' AND OrgIdentNumber = ' + QuotedStr(AOrgIdentNumber), '');
  if NxIsEmptyOID(Result) then begin
    RaiseException('Nepodařilo se dohledat firmu s IČO ' + AOrgIdentNumber + '.');
  end;
end;


procedure Change_ReceivedOrder_PMState(AReceivedOrder: TNxCustomBusinessObject; APMState_ID: String);
begin
  if AReceivedOrder.GetFieldValueAsString('PMState_ID') <> APMState_ID then begin
    AReceivedOrder.SetFieldValueAsString('PMState_ID', APMState_ID);
    AReceivedOrder.Save;
  end;
end;


function Is_API_Response_Successful(AResponseJSON: TJSONSuperObject): Boolean;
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


function Get_API_Response_ErrorMessage(AResponseJSON: TJSONSuperObject): String;
var
  mHTTPStatus: String;
begin
  if not Assigned(AResponseJSON) then begin
    Result := 'API nevrátilo žádnou odpověď.';
    Exit;
  end;

  mHTTPStatus := AResponseJSON.S['statusMessage'];
  Result := AResponseJSON.S['responseText'];
  if NxIsBlank(Result) then Result := AResponseJSON.S['except'];
  if NxIsBlank(Result) then Result := AResponseJSON.S['description'];
  if NxIsBlank(Result) then Result := AResponseJSON.S['message'];
  if NxIsBlank(Result) and (LowerCase(AResponseJSON.S['error']) <> 'error') then Result := AResponseJSON.S['error'];
  if NxIsBlank(Result) then Result := AResponseJSON.AsString;

  if not NxIsBlank(mHTTPStatus) then
    Result := 'HTTP ' + mHTTPStatus + ': ' + Result;
end;


function Get_DeliveryAddressField(ADeliveryType: integer): String;
begin
  case ADeliveryType of
    0: Result := 'FirmOffice_ID.Address_ID';
    1: Result := 'FirmOffice_ID.Address_ID';
    2: Result := 'DeliveryFirmOffice_ID.Address_ID';
    3: Result := 'DeliveryAddress_ID';
  end;
end;


procedure Copy_Address(AFromDocument: TNxCustomBusinessObject; AToDocument: TNxCustomBusinessObject; AFromAddressField: String; AToAddressField: String);
begin
  AToDocument.SetFieldValueAsString(AToAddressField + '.Location', AFromDocument.GetFieldValueAsString(AFromAddressField + '.Location'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.Recipient', AFromDocument.GetFieldValueAsString(AFromAddressField + '.Recipient'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.Street', AFromDocument.GetFieldValueAsString(AFromAddressField + '.Street'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.City', AFromDocument.GetFieldValueAsString(AFromAddressField + '.City'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.PostCode', AFromDocument.GetFieldValueAsString(AFromAddressField + '.PostCode'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.Country', AFromDocument.GetFieldValueAsString(AFromAddressField + '.Country'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.CountryCode', AFromDocument.GetFieldValueAsString(AFromAddressField + '.CountryCode'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.PhoneNumber1', AFromDocument.GetFieldValueAsString(AFromAddressField + '.PhoneNumber1'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.PhoneNumber2', AFromDocument.GetFieldValueAsString(AFromAddressField + '.PhoneNumber2'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.FaxNumber', AFromDocument.GetFieldValueAsString(AFromAddressField + '.FaxNumber'));
  AToDocument.SetFieldValueAsString(AToAddressField + '.EMail', AFromDocument.GetFieldValueAsString(AFromAddressField + '.EMail'));
end;


procedure Copy_DeliveryAddress_DropShipping(AReceivedOrder: TNxCustomBusinessObject; AIssuedOrder: TNxCustomBusinessObject);
begin
  Copy_Address(AReceivedOrder, AIssuedOrder, Get_DeliveryAddressField(AReceivedOrder.GetFieldValueAsInteger('DeliveryType')), 'DeliveryAddress_ID');
  if NxIsBlank(AIssuedOrder.GetFieldValueAsString('DeliveryAddress_ID.Recipient')) then AIssuedOrder.SetFieldValueAsString('DeliveryAddress_ID.Recipient', AReceivedOrder.GetFieldValueAsString('Firm_ID.Name'));
end;


function Create_IssuedOrder_DropShipping_ForFirm(AOS: TNxCustomObjectSpace; AReceivedOrder_ID: String; AIssuedOrderFirm_ID: String;
  var AAPIError, AIssuedOrderNumber: String): String;
var
  mReceivedOrder: TNxCustomBusinessObject;
  mIssuedOrder: TNxCustomBusinessObject;
  mImportManager: TNxDocumentImportManager;
  mImportParams: TNxParameters;
  mReceivedOrderRows: TNxCustomBusinessMonikerCollection;
  mSelectedRows: TStringList;
  mIssuedOrderJSON: TJSONSuperObject;
  mMessageQueueJSON: TJSONSuperObject;
  mAPIResultJSON, mFOXENTRY_ResultJSON: TJSONSuperObject;
  mDeliveryAddressField: String;
  mLogMessage: String;
  mErrorMessage: String;
  mAPIRequest: String;
  mAPIResult: String;
  mAPICallDateTime: TDateTime;
  mAPISuccessful: Boolean;
  i: Integer;
begin
  Result := '';
  AAPIError := '';
  AIssuedOrderNumber := '';
  mFOXENTRY_ResultJSON := nil;
  mReceivedOrder := AOS.CreateObject(Class_ReceivedOrder);
  try
    mReceivedOrder.Load(AReceivedOrder_ID, nil);
    try
      mDeliveryAddressField := Get_DeliveryAddressField(mReceivedOrder.GetFieldValueAsInteger('DeliveryType'));
      if NxIsBlank(mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.X_PickupPoint')) then
      begin

        if NxIsEmptyOID(mReceivedOrder.GetFieldValueAsString('TransportationType_ID.X_MQ_External_ID')) or 
          (mReceivedOrder.GetFieldValueAsString('TransportationType_ID.X_MQ_External_ID')= '0000000000') then 
        begin
          mLogMessage := 'Typ dopravy "' + mReceivedOrder.GetFieldValueAsString('TransportationType_ID.Code') +'" nemá vyplněné X_MQ_External_ID.';
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'TRANSPORTATION_TYPE_VALIDATION', mLogMessage, '');
          AAPIError := AAPIError + NxCrLf + 'Objednávka přijatá ' + mReceivedOrder.DisplayName + ': ' + mLogMessage;
        end;

        if NxIsEmptyOID(mReceivedOrder.GetFieldValueAsString('PaymentType_ID.X_MQ_External_ID')) or 
          (mReceivedOrder.GetFieldValueAsString('PaymentType_ID.X_MQ_External_ID')= '0000000000') then 
        begin
          mLogMessage := 'Typ platby "' +mReceivedOrder.GetFieldValueAsString('PaymentType_ID.Code') +'" nemá vyplněné X_MQ_External_ID.';
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'PAYMENT_TYPE_VALIDATION', mLogMessage, '');
          AAPIError := AAPIError + NxCrLf + 'Objednávka přijatá ' + mReceivedOrder.DisplayName + ': ' + mLogMessage;
        end;
      end;

      // Stejné příznaky jako v BeforeSave_Hook OP: True vynechá danou kontrolu.
      if not mReceivedOrder.GetFieldValueAsBoolean('U_Foxentry_Email_Valid') then begin
        if FOXENTRY_ValidateEmail(AOS, mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.Email'), mFOXENTRY_ResultJSON) then begin
          mReceivedOrder.SetFieldValueAsBoolean('U_Foxentry_Email_Valid', True);
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_INFO, 'DROPSHIPPING', 'FOXENTRY_EMAIL_VALIDATION',
            'E-mailová adresa byla ověřena.', '', FOXENTRY_HTTPStatusDetail(mFOXENTRY_ResultJSON));
        end else begin
          mLogMessage := 'Emailová adresa "' + mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.Email') + '" není validní.';
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'FOXENTRY_EMAIL_VALIDATION', mLogMessage, '', FOXENTRY_HTTPStatusDetail(mFOXENTRY_ResultJSON));
          AAPIError := AAPIError + NxCrLF + 'Objednávka přijatá ' + mReceivedOrder.DisplayName + ': ' + mLogMessage;
        end;
        mFOXENTRY_ResultJSON.Free;
        mFOXENTRY_ResultJSON := nil;
      end;

      if not mReceivedOrder.GetFieldValueAsBoolean('U_FoxEntry_Phone_Valid') then begin
        if FOXENTRY_ValidatePhone(AOS, mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.PhoneNumber1'), mFOXENTRY_ResultJSON) then begin
          mReceivedOrder.SetFieldValueAsBoolean('U_FoxEntry_Phone_Valid', True);
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_INFO, 'DROPSHIPPING', 'FOXENTRY_PHONE_VALIDATION',
            'Telefonní číslo bylo ověřeno.', '', FOXENTRY_HTTPStatusDetail(mFOXENTRY_ResultJSON));
        end else begin
          mLogMessage := 'Telefonní číslo "' + mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.PhoneNumber1') + '" není validní.';
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'FOXENTRY_PHONE_VALIDATION', mLogMessage, '', FOXENTRY_HTTPStatusDetail(mFOXENTRY_ResultJSON));
          AAPIError := AAPIError + NxCrLF +'Objednávka přijatá ' + mReceivedOrder.DisplayName + ': ' + mLogMessage + nxCrLf + mFOXENTRY_ResultJSON.AsString;
        end;
        mFOXENTRY_ResultJSON.Free;
        mFOXENTRY_ResultJSON := nil;
      end;

      if NxIsBlank(mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.X_PickupPoint')) and
         not mReceivedOrder.GetFieldValueAsBoolean('U_FoxEntry_Address_Valid') then
      begin
        if FOXENTRY_ValidateAddress(AOS,
          mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.Street'),
          mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.City'),
          mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.PostCode'),
          mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.CountryCode'),
          mFOXENTRY_ResultJSON) then begin
          mReceivedOrder.SetFieldValueAsBoolean('U_FoxEntry_Address_Valid', True);
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_INFO, 'DROPSHIPPING', 'FOXENTRY_ADDRESS_VALIDATION',
            'Dodací adresa byla ověřena.', '', FOXENTRY_HTTPStatusDetail(mFOXENTRY_ResultJSON));
        end else begin
          mLogMessage := 'Dodací adresa není validní.';
          MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'FOXENTRY_ADDRESS_VALIDATION', mLogMessage, '', FOXENTRY_HTTPStatusDetail(mFOXENTRY_ResultJSON));
          AAPIError := AAPIError + NxCrLF +'Objednávka přijatá ' + mReceivedOrder.DisplayName + ': adresa "' + 
            mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.Street') +
            mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.City') + ', ' + 
            mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.PostCode') + ', ' + 
            mReceivedOrder.GetFieldValueAsString(mDeliveryAddressField + '.CountryCode') + '" není validní.'+ nxCrLf + 
            mFOXENTRY_ResultJSON.AsString;
        end;
        mFOXENTRY_ResultJSON.Free;
        mFOXENTRY_ResultJSON := nil;
      end;
    except
      mErrorMessage := ExceptionMessage;
      MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'PRE_VALIDATION', 'Validace před vytvořením OV selhala.', mErrorMessage);
      AAPIError := AAPIError + NxCrLF + mErrorMessage;
    end;

    if not NxIsBlank(AAPIError) then begin
      mReceivedOrder.SetFieldValueAsString('PMState_ID', cMQ_RO_PMState_ID_SYNC_ERROR);
      mReceivedOrder.Save;
      Exit;
    end;

    try
      Change_ReceivedOrder_PMState(mReceivedOrder, cMQ_RO_PMState_ID_SYNC_PROCESSING);

      mImportManager := NxCreateDocumentImportManager(AOS, Class_ReceivedOrder, Class_IssuedOrder);
      try
        mImportParams := TNxParameters.Create;
        try
          mImportParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := cMQ_IO_DocQueue_ID_OVDS;

          mSelectedRows := TStringList.Create;
          try
            mReceivedOrderRows := mReceivedOrder.GetLoadedCollectionMonikerForFieldCode(
              mReceivedOrder.GetFieldCode('Rows'));
            for i := 0 to mReceivedOrderRows.Count - 1 do begin
              if mReceivedOrderRows.BusinessObject[i].GetFieldValueAsString(
                   'StoreCard_ID.StoreCardCategory_ID') <> cMQ_IO_TransportStoreCardCategory_ID then
                mSelectedRows.Add(mReceivedOrderRows.BusinessObject[i].OID);
            end;

            // Never pass an empty selection: it could import the whole order.
            if mSelectedRows.Count = 0 then
              RaiseException('received_order.no_importable_rows id=' + AReceivedOrder_ID);

            mImportParams.GetOrCreateParam(dtString, 'SelectedRows').AsString := mSelectedRows.Text;
          finally
            mSelectedRows.Free;
          end;

          mImportManager.AddInputDocument(AReceivedOrder_ID);
          mImportManager.LoadParams(mImportParams);
          mImportManager.Execute;

          if not Assigned(mImportManager.OutputDocument) then begin
            RaiseException('Importní manager nevytvořil objednávku vydanou z objednávky přijaté ' +mReceivedOrder.DisplayName + '.'          );
          end;

          mIssuedOrder := mImportManager.OutputDocument;
          mIssuedOrder.SetFieldValueAsString('DocQueue_ID', cMQ_IO_DocQueue_ID_OVDS);
          mIssuedOrder.SetFieldValueAsString('Firm_ID', AIssuedOrderFirm_ID);
          mIssuedOrder.SetFieldValueAsInteger('TradeType', 2);
          mIssuedOrder.SetFieldValueAsString('Country_ID', cMQ_IO_Country_ID_CZ);
          mIssuedOrder.SetFieldValueAsString('IntrastatDeliveryTerm_ID', 'D000000000');
          mIssuedOrder.SetFieldValueAsString('IntrastatTransactionType_ID', '1000000000');
          mIssuedOrder.SetFieldValueAsString('IntrastatTransportationType_ID', '2000000000');
          mIssuedOrder.SetFieldValueAsString('ExternalNumber', mReceivedOrder.GetFieldValueAsString('ExternalNumber'));
          mIssuedOrder.SetFieldValueAsInteger('DeliveryType', mReceivedOrder.GetFieldValueAsInteger('DeliveryType'));
          Copy_DeliveryAddress_DropShipping(mReceivedOrder, mIssuedOrder);

          mImportManager.CheckOutputDocument;
          mIssuedOrder.Save;
          AIssuedOrderNumber := mIssuedOrder.DisplayName;
          if NxIsBlank(AIssuedOrderNumber) then
            AIssuedOrderNumber := mIssuedOrder.OID;

          mIssuedOrderJSON := nil;
          mMessageQueueJSON := nil;
          mAPIResultJSON := nil;
          try
            mIssuedOrderJSON := Create_IssuedOrder_JSON(mIssuedOrder, mReceivedOrder);

            mMessageQueueJSON := TJSONSuperObject.Create;
            mMessageQueueJSON.S['X_MQ_DocumentType'] := 'RO';
            mMessageQueueJSON.S['X_MQ_JSON'] := mIssuedOrderJSON.AsString;

            mAPICallDateTime := Now;
            mAPIRequest := mMessageQueueJSON.AsString;
            try
              mAPIResultJSON := API_POST(AOS, mMessageQueueJSON, cMQ_API_MessageQueue_Endpoint, False);
            except
              mErrorMessage := ExceptionMessage;
              MQ_SaveTechnicalLog(NxCreateContext(AOS), 'MESSAGE_QUEUE_POST', 'RO', mIssuedOrder.OID, cMQ_API_MessageQueue_Endpoint, mAPIRequest,
                '', mErrorMessage, mAPICallDateTime);
              RaiseException(mErrorMessage);
            end;

            mAPIResult := '';
            if Assigned(mAPIResultJSON) then
              mAPIResult := mAPIResultJSON.AsString;

            mAPISuccessful := Is_API_Response_Successful(mAPIResultJSON);
            mErrorMessage := '';
            if not mAPISuccessful then begin
              mErrorMessage := Get_API_Response_ErrorMessage(mAPIResultJSON);
              MQ_SaveTechnicalLog(NxCreateContext(AOS), 'MESSAGE_QUEUE_POST','RO', mIssuedOrder.OID, cMQ_API_MessageQueue_Endpoint,
                mAPIRequest, mAPIResult, mErrorMessage, mAPICallDateTime);
            end;

            if mAPISuccessful then
              Change_ReceivedOrder_PMState(mReceivedOrder, cMQ_RO_PMState_ID_SYNC_PROCESSING)
            else begin
              mLogMessage := 'Synchronizace přes API selhala.';
              MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'MESSAGE_QUEUE_POST', mLogMessage, mErrorMessage);
              AAPIError := 'Objednávka přijatá ' + mReceivedOrder.DisplayName +': ' + mLogMessage + ' ' + mErrorMessage;
              mReceivedOrder.SetFieldValueAsString('PMState_ID', cMQ_RO_PMState_ID_SYNC_ERROR);
              mReceivedOrder.Save;
            end;
          finally
            mAPIResultJSON.Free;
            mMessageQueueJSON.Free;
            mIssuedOrderJSON.Free;
          end;

          Result := mIssuedOrder.OID;
        finally
          mImportParams.Free;
        end;
      finally
        mImportManager.Free;
      end;
    except
      mErrorMessage := ExceptionMessage;
      MQ_AppendLog(mReceivedOrder, cMQ_LOG_LEVEL_ERROR, 'DROPSHIPPING', 'ISSUED_ORDER_PROCESSING', 'Zpracování objednávky selhalo.', mErrorMessage);
      mReceivedOrder.SetFieldValueAsString('PMState_ID', cMQ_RO_PMState_ID_SYNC_ERROR);
      mReceivedOrder.Save;
      RaiseException(mErrorMessage);
    end;
  finally
    mFOXENTRY_ResultJSON.Free;
    mReceivedOrder.Free;
  end;
end;


procedure Process_ReceivedOrdersToIssuedOrders_DropShipping(AOS: TNxCustomObjectSpace; AReceivedOrder_IDs: TStringList; var ASuccess: Boolean; var ALogInfoStr: String);
var
  i: Integer;
  mAPIError: String;
  mIssuedOrderFirm_ID: String;
  mIssuedOrder_ID: String;
  mReceivedOrderNumber: String;
  mIssuedOrderNumber: String;
  mReceivedOrder: TNxCustomBusinessObject;
begin
  if AReceivedOrder_IDs.Count > 0 then begin
    mIssuedOrderFirm_ID := Get_Firm_ID_ByOrgIdentNumber(AOS, cMQ_IO_Firm_OrgIdentNumber);
    for i := 0 to AReceivedOrder_IDs.Count - 1 do begin
      mReceivedOrder := nil;
      mAPIError := '';
      mIssuedOrder_ID := '';
      mReceivedOrderNumber := AReceivedOrder_IDs.Strings[i];
      mIssuedOrderNumber := '';
      try
        try
          mReceivedOrder := AOS.CreateObject(Class_ReceivedOrder);
          mReceivedOrder.Load(AReceivedOrder_IDs.Strings[i], nil);
          mReceivedOrderNumber := mReceivedOrder.DisplayName;
          if NxIsBlank(mReceivedOrderNumber) then
            mReceivedOrderNumber := mReceivedOrder.OID;

          mIssuedOrder_ID := Create_IssuedOrder_DropShipping_ForFirm(
            AOS, AReceivedOrder_IDs.Strings[i], mIssuedOrderFirm_ID, mAPIError, mIssuedOrderNumber);

          if NxIsBlank(mAPIError) and NxIsEmptyOID(mIssuedOrder_ID) then
            RaiseException('issued_order.not_created');

          if NxIsBlank(mAPIError) then begin
            ALogInfoStr := ALogInfoStr +
              'dropshipping_orders.processed received_order=' + MQ_LogValueToSingleLine(mReceivedOrderNumber) +
              ' issued_order=' + MQ_LogValueToSingleLine(mIssuedOrderNumber) + NxCrLf;
          end
          else begin
            ASuccess := False;
            ALogInfoStr := ALogInfoStr +
              'dropshipping_orders.error received_order=' + MQ_LogValueToSingleLine(mReceivedOrderNumber);
            if not NxIsBlank(mIssuedOrderNumber) then
              ALogInfoStr := ALogInfoStr + ' issued_order=' + MQ_LogValueToSingleLine(mIssuedOrderNumber);
            ALogInfoStr := ALogInfoStr + ' error=' + MQ_LogValueToSingleLine(mAPIError) + NxCrLf;
          end;
        except
          ASuccess := False;
          ALogInfoStr := ALogInfoStr +
            'dropshipping_orders.error received_order=' + MQ_LogValueToSingleLine(mReceivedOrderNumber);
          if not NxIsBlank(mIssuedOrderNumber) then
            ALogInfoStr := ALogInfoStr + ' issued_order=' + MQ_LogValueToSingleLine(mIssuedOrderNumber);
          ALogInfoStr := ALogInfoStr + ' error=' + MQ_LogValueToSingleLine(ExceptionMessage) + NxCrLf;
        end;
      finally
        mReceivedOrder.Free;
      end;
    end;
  end;
end;


begin
end.
