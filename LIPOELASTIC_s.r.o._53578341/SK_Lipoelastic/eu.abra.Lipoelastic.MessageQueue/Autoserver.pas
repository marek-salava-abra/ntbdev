uses '.const', '.IssuedOrders', '.ReceiptCard', '.MQLog';


procedure Get_ReceivedOrder_IDs_DropShipping(AOS: TNxCustomObjectSpace; AReceivedOrder_IDs: TStringList);
begin
  AReceivedOrder_IDs.Clear;
  if NxIsBlank(cMQ_RO_AutoSelectSQL) then begin
    RaiseException('Není nastaveno SQL pro výběr objednávek přijatých ke zpracování. Doplňte konstantu cMQ_RO_AutoSelectSQL.');
  end;
  AOS.SQLSelect(cMQ_RO_AutoSelectSQL, AReceivedOrder_IDs);
end;


procedure Auto_Process_ReceivedOrdersToIssuedOrders_DropShipping(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mReceivedOrder_IDs: TStringList;
begin
  Success := False;
  LogInfoStr := '';
  mReceivedOrder_IDs := TStringList.Create;
  try
    try
      Get_ReceivedOrder_IDs_DropShipping(OS, mReceivedOrder_IDs);
      LogInfoStr := 'dropshipping_orders.loaded count=' + IntToStr(mReceivedOrder_IDs.Count) + NxCrLf;
      Success := True;
      Process_ReceivedOrdersToIssuedOrders_DropShipping(OS, mReceivedOrder_IDs, Success, LogInfoStr);
    except
      Success := False;
      LogInfoStr := LogInfoStr + 'dropshipping_orders.error error=' +
        MQ_LogValueToSingleLine(ExceptionMessage) + NxCrLf;
    end;

    if Success then
      LogInfoStr := LogInfoStr + 'dropshipping_orders.finished'
    else
      LogInfoStr := LogInfoStr + 'dropshipping_orders.finished_with_errors';
  finally
    mReceivedOrder_IDs.Free;
  end;
end;


procedure Auto_Process_MessageQueue_ReceiptCards(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mMessageQueue_IDs: TStringList;
  mMessageQueueBO: TNxCustomBusinessObject;
  i: Integer;
begin
  Success := True;
  LogInfoStr := '';
  mMessageQueue_IDs := TStringList.Create;
  try
    OS.SQLSelect(
      'SELECT ID FROM DefRollData' +
      ' WHERE CLSID = ' + QuotedStr(Class_MessageQueue) +
      ' AND X_MQ_State IN (' + IntToStr(cMQ_RC_State_New) + ', ' +
      IntToStr(cMQ_RC_State_CallbackPending) + ')' +
      ' AND X_MQ_DocumentType = ' + QuotedStr(cMQ_RC_DocumentType) +
      ' AND Hidden = ' + QuotedStr('N') +
      ' ORDER BY X_MQ_CreatedAt', mMessageQueue_IDs);

    LogInfoStr := 'receipt_queue.loaded count=' + IntToStr(mMessageQueue_IDs.Count) + NxCrLf;
    for i := 0 to mMessageQueue_IDs.Count - 1 do begin
      mMessageQueueBO := OS.CreateObject(Class_MessageQueue);
      try
        mMessageQueueBO.Load(mMessageQueue_IDs.Strings[i], nil);
        Process_ReceiptCard_Message(OS, mMessageQueueBO);
        if (mMessageQueueBO.GetFieldValueAsInteger('X_MQ_State') = cMQ_RC_State_Error) or
           (Pos('callback.pending error=', mMessageQueueBO.GetFieldValueAsString('X_MQ_ResultMessage')) = 1) then
          Success := False;
        LogInfoStr := LogInfoStr +
          'receipt_queue.processed code=' + mMessageQueueBO.GetFieldValueAsString('Code') +
          ' state=' + IntToStr(mMessageQueueBO.GetFieldValueAsInteger('X_MQ_State')) +
          ' result=' + mMessageQueueBO.GetFieldValueAsString('X_MQ_ResultMessage') + NxCrLf;
      finally
        mMessageQueueBO.Free;
      end;
    end;
  finally
    mMessageQueue_IDs.Free;
  end;
end;

function MQ_GetPaymentTimeoutState(AOrder: TNxCustomBusinessObject; ACheckTime: TDateTime): String;
var
  mPaymentKind: Integer;
  mCreatedAt: TDateTime;
begin
  Result := '';
  if AOrder.GetFieldValueAsString('DocQueue_ID') <> cMQ_RO_DocQueue_ID_OPDS then
    Exit;
  if AOrder.GetFieldValueAsBoolean('Closed') then
    Exit;
  if AOrder.GetFieldValueAsString('PMState_ID') <> cMQ_RO_PMState_ID_CEKA_NA_PLATBU then
    Exit;
  if AOrder.GetFieldValueAsInteger('X_PaymentState') = cMQ_PaymentState_ZAPLACENO then
    Exit;

  mPaymentKind := AOrder.GetFieldValueAsInteger('PaymentType_ID.PaymentKind');
  if (mPaymentKind <> cMQ_PaymentKind_KARTA) and
     (mPaymentKind <> cMQ_PaymentKind_PREVOD) then
    Exit;

  mCreatedAt := AOrder.GetFieldValueAsDateTime('CreatedAt$DATE');
  if mCreatedAt <= 0 then
    RaiseException('Chybí čas vytvoření OP ' + AOrder.OID);

  // TDateTime is measured in days; deadlines start at OP creation.
  if (mPaymentKind = cMQ_PaymentKind_KARTA) and (ACheckTime >= mCreatedAt + 1) then
    Result := cMQ_RO_PMState_ID_POZASTAVENA
  else if (mPaymentKind = cMQ_PaymentKind_PREVOD) and (ACheckTime >= mCreatedAt + 14) then
    Result := cMQ_RO_PMState_ID_STORNOVANA;
end;


procedure Auto_CheckOrderPaymentDeadlines(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mIDs: TStringList;
  mOrder: TNxCustomBusinessObject;
  mOriginalState, mTargetState, mActualState: String;
  mCheckTime: TDateTime;
  mProcessed, mChanged, mErrors, i: Integer;
begin
  Success := False;
  LogInfoStr := '';
  mProcessed := 0;
  mChanged := 0;
  mErrors := 0;
  mCheckTime := Now;

  mIDs := TStringList.Create;
  try
    try
      OS.SQLSelect(
        'SELECT ID FROM ReceivedOrders' +
        ' WHERE DocQueue_ID = ' + QuotedStr(cMQ_RO_DocQueue_ID_OPDS) +
        ' AND PMState_ID = ' + QuotedStr(cMQ_RO_PMState_ID_CEKA_NA_PLATBU) +
        ' AND Closed = ' + QuotedStr('N') +
        ' ORDER BY ID', mIDs);

      LogInfoStr := 'payment_deadlines.loaded count=' + IntToStr(mIDs.Count) +
        ' check_time=' + FormatDateTime('yyyy-mm-dd hh:nn:ss', mCheckTime) + NxCrLf;

      for i := 0 to mIDs.Count - 1 do begin
        try
          mOrder := OS.CreateObject(Class_ReceivedOrder);
          try
            mOrder.Load(mIDs.Strings[i], nil);
            mOriginalState := mOrder.GetFieldValueAsString('PMState_ID');

            // Recheck after loading: selection is only a candidate list.
            if (mOrder.GetFieldValueAsString('DocQueue_ID') = cMQ_RO_DocQueue_ID_OPDS) and
               (mOriginalState = cMQ_RO_PMState_ID_CEKA_NA_PLATBU) and
               not mOrder.GetFieldValueAsBoolean('Closed') then begin
              mProcessed := mProcessed + 1;

              if (mOrder.GetFieldValueAsInteger('X_PaymentState') = cMQ_PaymentState_ZAPLACENO) or
                 (mOrder.GetFieldValueAsInteger('PaymentType_ID.PaymentKind') = cMQ_PaymentKind_DOBIRKA) then
                // Validate_Hook checks contacts before releasing the OP.
                mOrder.Save
              else begin
                mTargetState := MQ_GetPaymentTimeoutState(mOrder, mCheckTime);
                if not NxIsEmptyOID(mTargetState) then begin
                  mOrder.PMChangeState(mTargetState);
                  if mOrder.GetFieldValueAsString('PMState_ID') <> mTargetState then
                    RaiseException('Nepodařilo se nastavit požadovaný stav OP ' +
                      mOrder.OID + ', cílový stav=' + mTargetState);
                end;
              end;

              mActualState := mOrder.GetFieldValueAsString('PMState_ID');
              if mActualState <> mOriginalState then begin
                mChanged := mChanged + 1;
                LogInfoStr := LogInfoStr +
                  'payment_deadlines.changed received_order_id=' + mOrder.OID +
                  ' original_state=' + mOriginalState + ' new_state=' + mActualState + NxCrLf;
              end;
            end;
          finally
            mOrder.Free;
          end;
        except
          mErrors := mErrors + 1;
          LogInfoStr := LogInfoStr +
            'payment_deadlines.error received_order_id=' + mIDs.Strings[i] +
            ' error=' + MQ_LogValueToSingleLine(ExceptionMessage) + NxCrLf;
        end;
      end;

      Success := mErrors = 0;
      LogInfoStr := LogInfoStr + 'payment_deadlines.finished processed=' + IntToStr(mProcessed) +
        ' changed=' + IntToStr(mChanged) + ' errors=' + IntToStr(mErrors) + NxCrLf;
    except
      Success := False;
      LogInfoStr := LogInfoStr + 'payment_deadlines.failed error=' +
        MQ_LogValueToSingleLine(ExceptionMessage) + NxCrLf;
    end;
  finally
    mIDs.Free;
  end;
end;


function MQ_IsOrderPaid(OS: TNxCustomObjectSpace; AReceivedOrder_ID: String): Boolean;
var
  mID: String;
begin
  mID := OS.SQLSelectFirstAsString(
    'SELECT Z.ID FROM IssuedDInvoices Z' +
    ' WHERE Z.ReceivedOrder_ID = ' + QuotedStr(AReceivedOrder_ID) +
    ' AND Z.PaidAmount >= Z.Amount' +
    ' AND EXISTS (' +
      'SELECT 1 FROM PaymentsForDocument_VIEW PFD' +
      ' WHERE PFD.PDocumentType = ' + QuotedStr('10') +
      ' AND PFD.PDocument_ID = Z.ID' +
      ' AND PFD.DocDate$DATE >= ' + IntToStr(Trunc(Date - 15)) +
      ' AND PFD.DocDate$DATE < ' + IntToStr(Trunc(Date + 1)) +
    ')');

  Result := not NxIsEmptyOID(mID);
end;


procedure SetOPDSPaid(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mIDs: TStringList;
  mOrder: TNxCustomBusinessObject;
  mUpdated, mErrors, i: Integer;
begin
  Success := False;
  LogInfoStr := '';
  mUpdated := 0;
  mErrors := 0;

  mIDs := TStringList.Create;
  try
    try
      OS.SQLSelect(
        'SELECT ID FROM ReceivedOrders' +
        ' WHERE DocQueue_ID = ' + QuotedStr(cMQ_RO_DocQueue_ID_OPDS) +
        ' AND X_PaymentState = 0' +
        ' AND Closed = ' + QuotedStr('N') +
        ' ORDER BY ID', mIDs);

      LogInfoStr := 'order_payments.loaded count=' + IntToStr(mIDs.Count) + NxCrLf;

      for i := 0 to mIDs.Count - 1 do begin
        try
          mOrder := OS.CreateObject(Class_ReceivedOrder);
          try
            mOrder.Load(mIDs.Strings[i], nil);

            if (mOrder.GetFieldValueAsString('DocQueue_ID') = cMQ_RO_DocQueue_ID_OPDS) and
               (mOrder.GetFieldValueAsInteger('X_PaymentState') = 0) and
               not mOrder.GetFieldValueAsBoolean('Closed') then begin
              if MQ_IsOrderPaid(OS, mOrder.OID) then begin
                mOrder.SetFieldValueAsInteger('X_PaymentState', cMQ_PaymentState_ZAPLACENO);
                // Validate_Hook may release a waiting OP; paused OP stays paused.
                mOrder.Save;
                mUpdated := mUpdated + 1;

                LogInfoStr := LogInfoStr +
                  'order_payments.updated received_order_id=' + mOrder.OID +
                  ' pmstate_id=' + mOrder.GetFieldValueAsString('PMState_ID') + NxCrLf;
              end;
            end;
          finally
            mOrder.Free;
          end;
        except
          mErrors := mErrors + 1;
          LogInfoStr := LogInfoStr +
            'order_payments.error received_order_id=' + mIDs.Strings[i] +
            ' error=' + MQ_LogValueToSingleLine(ExceptionMessage) + NxCrLf;
        end;
      end;

      Success := mErrors = 0;
      LogInfoStr := LogInfoStr + 'order_payments.finished updated=' + IntToStr(mUpdated) +
        ' errors=' + IntToStr(mErrors) + NxCrLf;
    except
      Success := False;
      LogInfoStr := LogInfoStr + 'order_payments.failed error=' +
        MQ_LogValueToSingleLine(ExceptionMessage) + NxCrLf;
    end;
  finally
    mIDs.Free;
  end;
end;


procedure Auto_ProcessOrderPayments(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mStepSuccess: Boolean;
  mStepLog: String;
begin
  Success := False;
  LogInfoStr := '';

  SetOPDSPaid(OS, mStepSuccess, mStepLog);
  LogInfoStr := mStepLog;
  if not mStepSuccess then begin
    LogInfoStr := LogInfoStr + 'payment_deadlines.skipped reason=payment_update_failed' + NxCrLf;
    Exit;
  end;

  Auto_CheckOrderPaymentDeadlines(OS, mStepSuccess, mStepLog);
  LogInfoStr := LogInfoStr + mStepLog;
  Success := mStepSuccess;
end;

function GetHorizontalSplitter(aLength: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to aLength do
    Result := Result + '─';
end;


begin
end.
