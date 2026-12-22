uses '.receivedOrder', '.BillOfDelivery_JSON', '.API', '.const';

const
  cMQ_State_Done = 1;
  cMQ_State_Error = 2;

procedure ProcessMessageQueue(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mMQList, mLogs: TStringList;
  mMessageQueueBO: TNxCustomBusinessObject;
  i: Integer;
  mMQ_Code, mMQ_DocType: string;
begin
  Success := True;
  LogInfoStr := '';
  mLogs := TStringList.Create;
  mMQList := TStringList.Create;
  try
    OS.SQLSelect(
      'SELECT ID FROM DefRollData' +
      ' WHERE CLSID = ' + QuotedStr(Class_MessageQueue) +
      ' AND X_MQ_State = 0' +
      ' AND Hidden = ' + QuotedStr('N'),
      mMQList
    );

    mLogs.Add(DateTimeToStr(Now) + ' queue.started');
    mLogs.Add(DateTimeToStr(Now) + ' queue.loaded count=' + IntToStr(mMQList.Count));

    for i := 0 to mMQList.Count - 1 do begin
      mMessageQueueBO := OS.CreateObject(Class_MessageQueue);
      try
        mMessageQueueBO.Load(mMQList.Strings[i], nil);

        mMQ_Code:= mMessageQueueBO.GetFieldValueAsString('Code');
        mMQ_DocType:= mMessageQueueBO.GetFieldValueAsString('X_MQ_DocumentType');

        case mMQ_DocType of
          'RO': CreateOrder(OS, mMessageQueueBO);
        else
          Set_MessageQueue_Result(mMessageQueueBO, cMQ_State_Error, 'document.unsupported type=' + mMQ_DocType);
        end;

        if mMessageQueueBO.GetFieldValueAsInteger('X_MQ_State') = cMQ_State_Error then begin
          Success := False;
        end;
        mLogs.Add(
          DateTimeToStr(Now) +
          ' message.processed code=' + mMQ_Code +
          ' state=' + IntToStr(mMessageQueueBO.GetFieldValueAsInteger('X_MQ_State')) +
          ' result=' + mMessageQueueBO.GetFieldValueAsString('X_MQ_ResultMessage')
        );
      finally
        mMessageQueueBO.Free;
      end;
    end;

    mLogs.Add(DateTimeToStr(Now) + ' queue.finished');
    LogInfoStr := NxCrLf + mLogs.Text;
  finally
    mMQList.Free;
    mLogs.Free;
  end;
end;


procedure Set_MessageQueue_Result(AMQBO: TNxCustomBusinessObject; AState: Integer; AResult: String);
begin
  AMQBO.SetFieldValueAsInteger('X_MQ_State', AState);
  AMQBO.SetFieldValueAsString('X_MQ_ResultMessage', AResult);
  AMQBO.Save;
end;


procedure Get_BillOfDelivery_IDs_SyncReady(AOS: TNxCustomObjectSpace; AIDs: TStringList);
begin
  AIDs.Clear;
  // ABRA stores bills of delivery as type 21; the outgoing MQ message is type 20.
  AOS.SQLSelect(
    'SELECT ID FROM StoreDocuments WHERE DocumentType = ' + QuotedStr('21') +
    ' AND PMState_ID = ' + QuotedStr(cMQ_BOD_PMState_ID_SYNC_READY), AIDs);
end;


function Get_BillOfDelivery_Sources(ABillOfDelivery: TNxCustomBusinessObject; var ATargetInstanceKey: String): TJSONSuperObject;
var
  mOrderIDs: TStringList;
  mOrderBO: TNxCustomBusinessObject;
  mSources, mSourceJSON: TJSONSuperObject;
  mExternal_ID, mOrgIdentNumber, mInstanceKey: String;
  mOrderIndex: Integer;
begin
  Result := nil;
  ATargetInstanceKey := '';
  mOrderBO := nil;
  mSourceJSON := nil;
  mSources := TJSONSuperObject.Create;
  mOrderIDs := TStringList.Create;
  try
    ABillOfDelivery.ObjectSpace.SQLSelect(
      'SELECT DISTINCT RO.ID FROM StoreDocuments2 SD2' +
      ' JOIN ReceivedOrders2 RO2 ON RO2.ID = SD2.ProvideRow_ID' +
      ' JOIN ReceivedOrders RO ON RO.ID = RO2.Parent_ID' +
      ' WHERE SD2.Parent_ID = ' + QuotedStr(ABillOfDelivery.OID), mOrderIDs);
    if mOrderIDs.Count = 0 then
      RaiseException('source.not_found bill_of_delivery_id=' + ABillOfDelivery.OID);

    mOrderBO := ABillOfDelivery.ObjectSpace.CreateObject(Class_ReceivedOrder);
    for mOrderIndex := 0 to mOrderIDs.Count - 1 do begin
      mOrderBO.Load(mOrderIDs.Strings[mOrderIndex], nil);
      mExternal_ID := mOrderBO.GetFieldValueAsString('X_MQ_External_ID');
      if NxIsEmptyOID(mExternal_ID) then
        RaiseException('source.missing X_MQ_External_ID received_order_id=' + mOrderBO.OID);
        
      mOrgIdentNumber := Trim(mOrderBO.GetFieldValueAsString('Firm_ID.OrgIdentNumber'));
      mInstanceKey := API_GetInstanceKey_By_OrgIdentNumber(mOrgIdentNumber);
      if ATargetInstanceKey = '' then
        ATargetInstanceKey := mInstanceKey;
      if ATargetInstanceKey <> mInstanceKey then
        RaiseException('source.multiple_instances bill_of_delivery_id=' + ABillOfDelivery.OID);

      mSourceJSON := TJSONSuperObject.Create;
      mSourceJSON.S['X_MQ_External_ID'] := mExternal_ID;
      mSourceJSON.S['OrgIdentNumber'] := mOrgIdentNumber;
      mSources.O[mOrderBO.OID] := mSourceJSON;
      mSourceJSON := nil;
    end;
    Result := mSources;
    mSources := nil;
  finally
    mSourceJSON.Free;
    mSources.Free;
    mOrderBO.Free;
    mOrderIDs.Free;
  end;
end;


function Create_IssuedInvoice_SK_JSON(AInvoice: TNxCustomBusinessObject; ADocQueueCode: String): TJSONSuperObject;
var
  mContext: TNxContext;
  mJSON, mRowJSON, mBatchJSON: TJSONSuperObject;
  mRow, mDeliveryRow, mBatch: TNxCustomBusinessObject;
  mRows, mBatches: TNxCustomBusinessMonikerCollection;
  mStoreCode, mDivisionCode, mDeliveryRow_ID: String;
  i, j: Integer;
begin
  mContext := nil;
  mDeliveryRow := nil;
  mJSON := TJSONSuperObject.Create;
  try
    mContext := NxCreateContext_1(AInvoice);
    mJSON.S['DocumentName'] := AInvoice.DisplayName;
    mJSON.S['DocumentID'] := AInvoice.OID;
    mJSON.S['DocQueueCode'] := ADocQueueCode;
    mJSON.S['VarSymbol'] := AInvoice.GetFieldValueAsString('VarSymbol');
    mJSON.DT8601['DocDate$DATE'] := AInvoice.GetFieldValueAsDateTime('DocDate$DATE');
    mJSON.DT8601['DueDate$DATE'] := AInvoice.GetFieldValueAsDateTime('DueDate$DATE');
    mJSON.DT8601['VATDate$DATE'] := AInvoice.GetFieldValueAsDateTime('VATDate$DATE');
    mJSON.S['IssuerFirmName'] := mContext.GetCompanyCache.CompanyName;
    mJSON.S['IssuerOrgIdentNumber'] := mContext.GetCompanyCache.OrgIdentNumber;
    mJSON.S['IssuerVATIdentNumber'] := mContext.GetCompanyCache.VATIdentNumber;
    mJSON.S['Description'] := AInvoice.GetFieldValueAsString('Description');
    mJSON.S['BankAccount'] := AInvoice.GetFieldValueAsString('BankAccount_ID.BankAccount');
    mJSON.S['PaymentTypeCode'] := AInvoice.GetFieldValueAsString('PaymentType_ID.Code');
    mJSON.B['VATDocument'] := AInvoice.GetFieldValueAsBoolean('VATDocument');
    mJSON.B['PricesWithVAT'] := AInvoice.GetFieldValueAsBoolean('PricesWithVAT');
    mJSON.I['TradeType'] := AInvoice.GetFieldValueAsInteger('TradeType');
    mJSON.S['VATCountryCode'] := AInvoice.GetFieldValueAsString('VATCountry_ID.Code');
    mJSON.S['CountryCode'] := AInvoice.GetFieldValueAsString('Country_ID.Code');
    mJSON.S['CurrencyCode'] := AInvoice.GetFieldValueAsString('Currency_ID.Code');
    mJSON.D['CurrRate'] := AInvoice.GetFieldValueAsFloat('CurrRate');
    mJSON.D['RefCurrRate'] := AInvoice.GetFieldValueAsFloat('RefCurrRate');
    mJSON.D['Amount'] := AInvoice.GetFieldValueAsFloat('Amount');

    mStoreCode := AInvoice.GetFieldValueAsString('DocQueue_ID.U_SK_StoreCode');
    mDivisionCode := AInvoice.GetFieldValueAsString('DocQueue_ID.U_SK_DivisionCode');
    mRows := AInvoice.GetLoadedCollectionMonikerForFieldCode(AInvoice.GetFieldCode('Rows'));
    mJSON.O['Rows'] := mJSON.CreateJSONArray;
    for i := 0 to mRows.Count - 1 do begin
      mRow := mRows.BusinessObject[i];
      mRowJSON := TJSONSuperObject.Create;
      mJSON.A['Rows'].Add(mRowJSON);
      mRowJSON.I['RowType'] := mRow.GetFieldValueAsInteger('RowType');
      mRowJSON.S['StoreCode'] := mStoreCode;
      mRowJSON.S['StoreCardCode'] := '';
      if not NxIsEmptyOID(mRow.GetFieldValueAsString('StoreCard_ID')) then
        mRowJSON.S['StoreCardCode'] := mRow.GetFieldValueAsString('StoreCard_ID.Code');
      mRowJSON.D['Quantity'] := mRow.GetFieldValueAsFloat('Quantity');
      mRowJSON.S['DivisionCode'] := mDivisionCode;
      mRowJSON.S['Text'] := mRow.GetFieldValueAsString('Text');
      mRowJSON.S['QUnit'] := mRow.GetFieldValueAsString('QUnit');
      mRowJSON.S['Row_ID'] := mRow.OID;
      mRowJSON.D['UnitPrice'] := mRow.GetFieldValueAsFloat('UnitPrice');
      mRowJSON.D['TAmount'] := mRow.GetFieldValueAsFloat('TAmount');
      mRowJSON.D['TAmountWithoutVAT'] := mRow.GetFieldValueAsFloat('TAmountWithoutVAT');
      mRowJSON.D['VATRate'] := mRow.GetFieldValueAsFloat('VATRate_ID.Tariff');
      mDeliveryRow_ID := mRow.GetFieldValueAsString('ProvideRow_ID');
      mRowJSON.S['BODRowID'] := mDeliveryRow_ID;
      mRowJSON.S['IORowID'] := '';
      mRowJSON.O['StoreBatches'] := mRowJSON.CreateJSONArray;
      if not NxIsEmptyOID(mDeliveryRow_ID) then begin
        mRowJSON.S['IORowID'] := AInvoice.ObjectSpace.SQLSelectFirstAsString(
          'SELECT RO2.X_ProvideRow_ID FROM StoreDocuments2 SD2' +
          ' LEFT JOIN ReceivedOrders2 RO2 ON RO2.ID = SD2.ProvideRow_ID' +
          ' WHERE SD2.ID = ' + QuotedStr(mDeliveryRow_ID), '');
        if not Assigned(mDeliveryRow) then
          mDeliveryRow := AInvoice.ObjectSpace.CreateObject(Class_BillOfDeliveryRow);
        mDeliveryRow.Load(mDeliveryRow_ID, nil);
        mBatches := mDeliveryRow.GetLoadedCollectionMonikerForFieldCode(mDeliveryRow.GetFieldCode('DocRowBatches'));
        for j := 0 to mBatches.Count - 1 do begin
          mBatch := mBatches.BusinessObject[j];
          mBatchJSON := TJSONSuperObject.Create;
          mRowJSON.A['StoreBatches'].Add(mBatchJSON);
          mBatchJSON.S['Name'] := mBatch.GetFieldValueAsString('StoreBatch_ID.Name');
          mBatchJSON.S['Note'] := mBatch.GetFieldValueAsString('StoreBatch_ID.Note');
          mBatchJSON.S['Specification'] := mBatch.GetFieldValueAsString('StoreBatch_ID.Specification');
          mBatchJSON.DT8601['ExpirationDate$DATE'] := mBatch.GetFieldValueAsDateTime('StoreBatch_ID.ExpirationDate$DATE');
          mBatchJSON.D['Quantity'] := mBatch.GetFieldValueAsFloat('Quantity');
          mBatchJSON.S['QUnit'] := mBatch.GetFieldValueAsString('QUnit');
        end;
      end;
    end;
    Result := mJSON;
    mJSON := nil;
  finally
    mJSON.Free;
    mDeliveryRow.Free;
    mContext.Free;
  end;
end;


procedure Sync_IssuedInvoice_To_SK(AInvoice: TNxCustomBusinessObject; ALogs: TStringList);
const
  cTargetInstanceKey = 'SK';
  cInvoiceQueuePath = 'script/eu.abra.alec.Lipoelastic.SK_API/lib/InvoiceQueue';
var
  mJSON, mResponse: TJSONSuperObject;
  mDocQueueCode, mInvoice_ID, mURL, mAuthorization: String;
begin
  mDocQueueCode := AInvoice.GetFieldValueAsString('DocQueue_ID.U_SK_ReceivedInvoiceCode');
  if NxIsBlank(mDocQueueCode) then
    RaiseException('invoice_sync.missing_received_invoice_queue doc_queue=' +
      AInvoice.GetFieldValueAsString('DocQueue_ID.Code'));

  mInvoice_ID := AInvoice.OID;
  mResponse := nil;
  mJSON := Create_IssuedInvoice_SK_JSON(AInvoice, mDocQueueCode);
  try
    API_LoadConnection(AInvoice.ObjectSpace, cTargetInstanceKey, mURL, mAuthorization);
    mResponse := API_Request(AInvoice.ObjectSpace, 'POST', API_BuildURL(mURL, cInvoiceQueuePath), mAuthorization,
      mJSON.AsJson, 'InvoiceQueue', cTargetInstanceKey, True);
    if not Is_API_PUT_Response_Successful(mResponse) then
      RaiseException('invoice_sync.post_failed id=' + mInvoice_ID +
        ' error=' + Get_API_PUT_Response_ErrorMessage(mResponse));

    ALogs.Add('invoice_sync.queued id=' + mInvoice_ID + ' queue_id=' + mResponse.S['id']);
    AInvoice.Load(mInvoice_ID, nil);
    if NxIsBlank(AInvoice.GetFieldValueAsString('U_ReceivedInvoice_SK')) then begin
      AInvoice.SetFieldValueAsString('U_ReceivedInvoice_SK',
        mDocQueueCode + '-XXX/' + AInvoice.GetFieldValueAsString('Period_ID.Code'));
      AInvoice.Save;
    end;
  finally
    mResponse.Free;
    mJSON.Free;
  end;
end;


procedure AutoSync_CreateAndSyncInvoice_DS(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mList, mLogs: TStringList;
  mFirm_ID, mSQL, mOrder_ID: String;
  mImportMan: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mInvoice: TNxCustomBusinessObject;
  // mDnes: TDateTime;
  // mPatek, mPosledniDen: boolean;
begin
  Success := True;
  LogInfoStr := '';
  // mDnes := Date;
  // mPatek := DayOfWeek(mDnes) = 6;
  // mPosledniDen := DayOfTheMonth(mDnes) = DaysInMonth(mDnes);
  // if not (mPatek or mPosledniDen) then begin
  //   LogInfoStr := 'Fakturace přeskočena. Datum: ' + FormatDateTime('d.m.yyyy', mDnes) +
  //     ', den v týdnu: ' + FormatDateTime('dddd', mDnes) + '.';
  //   Exit;
  // end;

  mImportMan := nil;
  mInputParams := nil;
  mList := TStringList.Create;
  mLogs := TStringList.Create;
  try
    try
      mFirm_ID:=OS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_ID is null and OrgIdentNumber='+Quotedstr('53578341'),'');
      mSQL:=  'SELECT a.ID FROM StoreDocuments A JOIN Firms F ON F.ID=A.Firm_ID'#13#10 +
              'WHERE A.DocumentType=''21'''#13#10 +
              'AND ((((A.DOCQUEUE_ID IN ('+QuotedStr(cMQ_BOD_DocQueue_ID_DLDS)+')) )) AND (F.ID='+Quotedstr(mFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+Quotedstr(mFirm_ID)+'))) '#13#10 +
              'AND (((''A'' = ''A'') AND ((A.Finished = ''N'') AND (A.IsAvailableForDelivery = ''A''))) OR ((''A'' = ''N'') AND ((A.Finished ' +
              '= ''A'') OR (A.IsAvailAbleForDelivery = ''N''))))) order by a.docdate$date desc';
      OS.SQLSelect(mSQL, mList);
      if mList.Count > 0 then begin
        mOrder_ID := OS.SQLSelectFirstAsString(
          'Select distinct(provide_id) from storedocuments2 where parent_id=' + QuotedStr(mList.Strings[0]), '');
        mInputParams := TNxParameters.Create;
        mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
        mParam.AsString := cMQ_II_DocQueue_ID_FVE;
        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
        if NxIsEmptyOID(mOrder_ID) then
          mParam.AsString := mList.Strings[0]
        else
          mParam.AsString := mOrder_ID;

        mImportMan := NxCreateDocumentImportManager(OS, Class_BillOfDelivery, Class_IssuedInvoice);
        mImportMan.AddInputDocuments(mList);
        mImportMan.LoadParams(mInputParams);
        mImportMan.Execute;
        mInvoice := mImportMan.OutputDocument;
        mInvoice.SetFieldValueAsString('DocQueue_ID', cMQ_II_DocQueue_ID_FVE);
        mInvoice.SetFieldValueAsString('Firm_ID', mFirm_ID);
        mInvoice.SetFieldValueAsString('Description', '');
        mInvoice.Save;
        mLogs.Add('invoice.created id=' + mInvoice.OID + ' name=' + mInvoice.DisplayName);
        Sync_IssuedInvoice_To_SK(mInvoice, mLogs);
      end;
    except
      Success := False;
      mLogs.Add(ExceptionMessage);
    end;
    LogInfoStr := NxCrLf + mLogs.Text;
  finally
    mImportMan.Free;
    mInputParams.Free;
    mList.Free;
    mLogs.Free;
  end;
end;


procedure AutoSync_BillsOfDelivery_DS(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mIDs: TStringList;
  mBO: TNxCustomBusinessObject;
  mSources, mDocumentJSON, mMessageQueueJSON, mResponseJSON: TJSONSuperObject;
  mTargetInstanceKey: String;
  mIndex: Integer;
begin
  Success := True;
  LogInfoStr := '';
  mIDs := TStringList.Create;
  try
    Get_BillOfDelivery_IDs_SyncReady(OS, mIDs);
    LogInfoStr := 'delivery_sync.loaded count=' + IntToStr(mIDs.Count) + NxCrLf;
    for mIndex := 0 to mIDs.Count - 1 do begin
      mBO := nil;
      mSources := nil;
      mDocumentJSON := nil;
      mMessageQueueJSON := nil;
      mResponseJSON := nil;
      try
        try
          mBO := OS.CreateObject(Class_BillOfDelivery);
          mBO.Load(mIDs.Strings[mIndex], nil);
          if mBO.GetFieldValueAsString('PMState_ID') = cMQ_BOD_PMState_ID_SYNC_READY then begin
            mSources := Get_BillOfDelivery_Sources(mBO, mTargetInstanceKey);
            mDocumentJSON := Create_BillOfDelivery_JSON(mBO, mSources);
            mMessageQueueJSON := TJSONSuperObject.Create;
            mMessageQueueJSON.S['X_MQ_DocumentType'] := '20';
            mMessageQueueJSON.S['X_MQ_SourceABRA'] := cMQ_SourceInstanceKey;
            mMessageQueueJSON.S['X_MQ_JSON'] := mDocumentJSON.AsString;
            // Same as SK -> CZ: POST creates MessageQueue in the destination ABRA.
            // Code, timestamps and default queue state are filled by the target BO.
            mResponseJSON := API_POST(OS, mTargetInstanceKey, mMessageQueueJSON, cMQ_API_MessageQueue_Endpoint, False);
            if not Is_API_PUT_Response_Successful(mResponseJSON) then
              RaiseException('delivery_sync.post_failed target=' + mTargetInstanceKey +
                ' error=' + Get_API_PUT_Response_ErrorMessage(mResponseJSON));
            mBO.PMChangeState(cMQ_BOD_PMState_ID_ZPRACOVAVA_SE);
            LogInfoStr := LogInfoStr + 'delivery_sync.sent id=' + mBO.OID +
              ' target=' + mTargetInstanceKey + ' state=processing response=' + mResponseJSON.AsString + NxCrLf;
          end;
        except
          Success := False;
          LogInfoStr := LogInfoStr + 'delivery_sync.error id=' + mIDs.Strings[mIndex] +
            ' error=' + ExceptionMessage + NxCrLf;
        end;
      finally
        mResponseJSON.Free;
        mMessageQueueJSON.Free;
        mDocumentJSON.Free;
        mSources.Free;
        mBO.Free;
      end;
    end;
  finally
    mIDs.Free;
  end;
end;





begin
end.
