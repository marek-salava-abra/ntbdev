uses '.IssuedOrders', '.const', '.MQLog', '.API';

procedure Cancel_Order_In_CZ(AOrder: TNxCustomBusinessObject);
var
  mOS: TNxCustomObjectSpace;
  mIDs: TStringList;
  mRequest, mResponse, mIssuedOrder: TJSONSuperObject;
  mTargetID, mResult, mMessage: String;
  i: Integer;
begin
  mOS := AOrder.ObjectSpace;
  mTargetID := AOrder.GetFieldValueAsString('X_MQ_External_ID');
  mIDs := TStringList.Create;
  mRequest := nil;
  mResponse := nil;
  try
    mOS.SQLSelect('SELECT DISTINCT TargetHeader_ID FROM ReceivedOrdersToIssuedOrders' +
      ' WHERE SourceHeader_ID = ' + QuotedStr(AOrder.OID), mIDs);
    if (mIDs.Count = 0) and NxIsEmptyOID(mTargetID) then
      Exit;

    mRequest := TJSONSuperObject.Create;
    mRequest.S['ReceivedOrder_ID'] := mTargetID;
    mRequest.S['SourceVATIdentNumber'] := NxCreateContext(mOS).GetCompanyCache.VATIdentNumber;
    for i := 0 to mIDs.Count - 1 do begin
      mIssuedOrder := TJSONSuperObject.Create;
      try
        mIssuedOrder.S['ID'] := mIDs.Strings[i];
        mRequest.A['IssuedOrders'].Add(mIssuedOrder);
        mIssuedOrder := nil;
      finally
        mIssuedOrder.Free;
      end;
    end;
    mResponse := API_POST(mOS, mRequest,
      'script/eu.abra.lipoelastic.MessageQueue/receivedOrder/CancelReceivedOrder', False);
    if not Assigned(mResponse) then
      RaiseException('Storno nelze uložit. CZ neposkytlo výsledek kontroly.');

    mResult := mResponse.S['cancellation'];
    if mResult = 'delivery_exists' then begin
      mMessage := 'Storno nelze uložit. K české objednávce je vystaven dodací list ' +
        mResponse.S['BillOfDelivery'] + '.';
      MQ_SaveTechnicalLog(NxCreateContext(mOS), 'order.cancel.delivery_exists', 'RO', AOrder.OID,
        'CancelReceivedOrder', '', mResponse.AsString, mMessage, Now);
      RaiseException(mMessage);
    end;
    if (mResult <> 'cancelled') and (mResult <> 'not_created') then
      RaiseException('Storno nelze uložit. Ověření české objednávky selhalo. ' +
        Get_API_Response_ErrorMessage(mResponse));
    MQ_AppendLog(AOrder, cMQ_LOG_LEVEL_INFO, 'ORDER', 'CANCEL',
      'Výsledek storna v CZ', mResult + ' ' + mResponse.S['ReceivedOrder_ID']);
  finally
    mResponse.Free;
    mRequest.Free;
    mIDs.Free;
  end;
end;


procedure MQ_ZeroDepositInvoices(AOrder: TNxCustomBusinessObject);
var
  mIDs: TStringList;
  mDeposit: TNxCustomBusinessObject;
  mRows: TNxCustomBusinessMonikerCollection;
  i, j: Integer;
begin
  mIDs := TStringList.Create;
  try
    AOrder.ObjectSpace.SQLSelect(
      'SELECT ID FROM IssuedDInvoices WHERE ReceivedOrder_ID = ' +
      QuotedStr(AOrder.OID) + ' ORDER BY ID', mIDs);

    for i := 0 to mIDs.Count - 1 do begin
      // Use the OP ObjectSpace; transaction ownership stays with the caller.
      mDeposit := AOrder.ObjectSpace.CreateObject(Class_IssuedDepositInvoice);
      try
        mDeposit.Load(mIDs.Strings[i], nil);
        mRows := mDeposit.GetLoadedCollectionMonikerForFieldCode(mDeposit.GetFieldCode('Rows'));
        try
          for j := 0 to mRows.Count - 1 do begin
            mRows.BusinessObject[j].SetFieldValueAsFloat('UnitPrice', 0);
            mRows.BusinessObject[j].SetFieldValueAsFloat('TAmount', 0);
            mRows.BusinessObject[j].SetFieldValueAsFloat('LocalTAmount', 0);
          end;
          mDeposit.SetFieldValueAsFloat('Amount', 0);
          mDeposit.SetFieldValueAsFloat('LocalAmount', 0);
          // PaidAmount and UsedAmount describe actual payments/usages.
          mDeposit.Save;

          if (mDeposit.GetFieldValueAsFloat('Amount') <> 0) or
             (mDeposit.GetFieldValueAsFloat('LocalAmount') <> 0) then
            RaiseException('order.cancel.deposit_not_zero received_order_id=' +
              AOrder.OID + ' issued_deposit_invoice_id=' + mDeposit.OID);
        finally
          mRows.Free;
        end;
      finally
        mDeposit.Free;
      end;
    end;
  finally
    mIDs.Free;
  end;
end;


procedure Sync_InvoicedOrder_ToCZ(AOrder: TNxCustomBusinessObject);
var
  mCZOrder_ID: String;
  mJSON, mResultJSON: TJSONSuperObject;
begin
  mCZOrder_ID := AOrder.GetFieldValueAsString('X_MQ_External_ID');
  if NxIsEmptyOID(mCZOrder_ID) then
    RaiseException('state_sync.missing field=X_MQ_External_ID received_order_id=' + AOrder.OID);

  mJSON := TJSONSuperObject.Create;
  mResultJSON := nil;
  try
    mJSON.S['pmstate_id'] := cMQ_CZ_RO_PMState_ID_VYFAKTUROVANA;
    mResultJSON := API_PUT(AOrder.ObjectSpace, mJSON, 'ReceivedOrders', mCZOrder_ID, 'pmchangestate');
    if not Is_API_Response_Successful(mResultJSON) then
      RaiseException('state_sync.failed target_received_order_id=' + mCZOrder_ID +
        ' error=' + Get_API_Response_ErrorMessage(mResultJSON));
  finally
    mResultJSON.Free;
    mJSON.Free;
  end;
end;


{
Vyvoláva sa po uložení vlastných dát objektu do databázy.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mOrigState_ID:string;
 mDocPost, mDocResult:TJSONSuperObject;
begin
 if self.GetFieldValueAsString('DocQueue_ID')=cMQ_RO_DocQueue_ID_OPDS then begin
   self.GetOriginalValue('PMState_ID',mOrigState_ID);
   if not(mOrigState_ID=self.GetFieldValueAsString('PMState_ID')) then begin
     if Self.GetFieldValueAsString('PMState_ID') = cMQ_RO_PMState_ID_STORNOVANA then
       MQ_ZeroDepositInvoices(Self);

     if Self.GetFieldValueAsString('PMState_ID') = cMQ_RO_PMState_ID_VYFAKTUROVANA then
       Sync_InvoicedOrder_ToCZ(Self);

     mDocPost:=TJSONSuperObject.Create;
     mDocPost.S['event_type']:='order.state_changed';
     mDocPost.S['source_instance']:=AnsiLeftStr(NxCreateContext_1(Self).GetCompanyCache.VATIdentNumber,2);
     mDocPost.S['doc_id']:=self.OID;
     mDocPost.S['pm_state_id']:=self.GetFieldValueAsString('PMState_ID');
     mDocResult:=HUB_API_POST(self.ObjectSpace, mDocPost);
     CFxLog.SaveLog(NxCreateContext(self.ObjectSpace),'LA','Save '+self.DisplayName,mDocPost.AsString+NxCrlf+Nxcrlf+mDocResult.AsString,ltScripting,Now);
   end;
 end;
end;


function MQ_HasPendingManualChangeLog(AObject: TNxCustomBusinessObject; AStep: String): Boolean;
var
  mOriginalLog, mCurrentLog, mPendingLog: String;
begin
  Result := False;
  if not Assigned(AObject) then
    Exit;

  try
    AObject.GetOriginalValue(cMQ_LOG_FIELD, mOriginalLog);
    mCurrentLog := AObject.GetFieldValueAsString(cMQ_LOG_FIELD);
    if Length(mCurrentLog) <= Length(mOriginalLog) then
      Exit;

    mPendingLog := Copy(mCurrentLog, Length(mOriginalLog) + 1, Length(mCurrentLog) - Length(mOriginalLog));
    Result := Pos('| WARNING | VALIDATION | ' + UpperCase(Trim(AStep)) + ' |', UpperCase(mPendingLog)) > 0;
  except
    Result := False;
  end;
end;


function MQ_WasContactVerified(AOrder: TNxCustomBusinessObject; AField: String): Boolean;
var
  mOriginalValue: String;
begin
  AOrder.GetOriginalValue(AField, mOriginalValue);
  Result := SameText(mOriginalValue, 'True') or SameText(mOriginalValue, 'A') or
    (mOriginalValue = '1') or (mOriginalValue = '-1');
end;


function MQ_GetDeliveryAddressMoniker(AOrder: TNxCustomBusinessObject; var AFirmOfficeMoniker: TNxBusinessMoniker): TNxBusinessMoniker;
var
  mOfficeField: String;
  mFirmOffice: TNxCustomBusinessObject;
begin
  Result := nil;
  case AOrder.GetFieldValueAsInteger('DeliveryType') of
    0, 1: mOfficeField := 'FirmOffice_ID';
    2: mOfficeField := 'DeliveryFirmOffice_ID';
    3: begin
      Result := AOrder.GetMonikerForFieldCode(AOrder.GetFieldCode('DeliveryAddress_ID'));
      Exit;
    end;
    else Exit;
  end;

  AFirmOfficeMoniker := AOrder.GetMonikerForFieldCode(AOrder.GetFieldCode(mOfficeField));
  if not Assigned(AFirmOfficeMoniker) then Exit;
  if AFirmOfficeMoniker.IsNull then Exit;
  mFirmOffice := AFirmOfficeMoniker.BusinessObject;
  Result := mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID'));
end;


procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mAddressField: String;
  mIsPickupPoint: Boolean;
  mOriginalEmail, mOriginalPhone: String;
  mOriginalStreet, mOriginalCity, mOriginalPostCode, mOriginalCountryCode: String;
  mCurrentAddress, mOriginalAddress: String;
  mUserName: String;
  mAddressBO: TNxCustomBusinessObject;
  mAddressMoniker, mFirmOfficeMoniker: TNxBusinessMoniker;
begin
  if not AResult or (osNew in Self.State) then
    Exit;
  if Self.GetFieldValueAsString('DocQueue_ID') <> cMQ_RO_DocQueue_ID_OPDS then
    Exit;

  mAddressMoniker := nil;
  mFirmOfficeMoniker := nil;

  try
    mAddressField := Get_DeliveryAddressField(Self.GetFieldValueAsInteger('DeliveryType'));
    if NxIsBlank(mAddressField) then
      Exit;
    mIsPickupPoint := not NxIsBlank(Self.GetFieldValueAsString(mAddressField + '.X_PickupPoint'));

    mAddressMoniker := MQ_GetDeliveryAddressMoniker(Self, mFirmOfficeMoniker);
    if not Assigned(mAddressMoniker) then Exit;
    if mAddressMoniker.IsNull then Exit;
    mAddressBO := mAddressMoniker.BusinessObject;

    mUserName := NxGetUserName;

    if MQ_WasContactVerified(Self, 'U_Foxentry_Email_Valid') and mAddressBO.DifferentFromOriginal_1('Email') and not MQ_HasPendingManualChangeLog(Self, 'FOXENTRY_EMAIL_MANUAL_CHANGE') then
    begin
      mAddressBO.GetOriginalValue('Email', mOriginalEmail);
      if NxMessageBox('Upozornění', 'E-mailová adresa již byla ověřena službou FoxEntry. Opravdu si přejete e-mailovou adresu změnit?', mdConfirm, mdbYesNo, mrNo, nil, False, nil) = mrNo then
      begin
        AResult := False;
        Self.AddValidateError(Self.GetFieldCode('U_Foxentry_Email_Valid'), 'Uložení změny e-mailové adresy bylo zrušeno uživatelem.');
        Exit;
      end;

      MQ_AppendLog(Self, cMQ_LOG_LEVEL_WARNING, 'VALIDATION', 'FOXENTRY_EMAIL_MANUAL_CHANGE', mUserName + ': manuální změna již validovaného e-mailu.', 'Původní hodnota: "' + mOriginalEmail + '"; nová hodnota: "' + mAddressBO.GetFieldValueAsString('Email') + '".');
    end;

    if MQ_WasContactVerified(Self, 'U_FoxEntry_Phone_Valid') and mAddressBO.DifferentFromOriginal_1('PhoneNumber1') and not MQ_HasPendingManualChangeLog(Self, 'FOXENTRY_PHONE_MANUAL_CHANGE') then begin
      mAddressBO.GetOriginalValue('PhoneNumber1', mOriginalPhone);
      if NxMessageBox('Upozornění', 'Telefonní číslo již bylo ověřeno službou FoxEntry. Opravdu si přejete číslo změnit?', mdConfirm, mdbYesNo, mrNo, nil, False, nil) = mrNo then
      begin
        AResult := False;
        Self.AddValidateError(Self.GetFieldCode('U_FoxEntry_Phone_Valid'), 'Uložení změny telefonního čísla bylo zrušeno uživatelem.');
        Exit;
      end;

      MQ_AppendLog(Self, cMQ_LOG_LEVEL_WARNING, 'VALIDATION', 'FOXENTRY_PHONE_MANUAL_CHANGE', mUserName + ': manuální změna již validovaného telefonního čísla.', 'Původní hodnota: "' + mOriginalPhone + '"; nová hodnota: "' + mAddressBO.GetFieldValueAsString('PhoneNumber1') + '".');
    end;

    if not mIsPickupPoint and MQ_WasContactVerified(Self, 'U_FoxEntry_Address_Valid') and (mAddressBO.DifferentFromOriginal_1('Street') or mAddressBO.DifferentFromOriginal_1('City') or mAddressBO.DifferentFromOriginal_1('PostCode') or mAddressBO.DifferentFromOriginal_1('CountryCode')) and not MQ_HasPendingManualChangeLog(Self, 'FOXENTRY_ADDRESS_MANUAL_CHANGE') then begin
      mAddressBO.GetOriginalValue('Street', mOriginalStreet);
      mAddressBO.GetOriginalValue('City', mOriginalCity);
      mAddressBO.GetOriginalValue('PostCode', mOriginalPostCode);
      mAddressBO.GetOriginalValue('CountryCode', mOriginalCountryCode);

      if NxMessageBox('Upozornění', 'Dodací adresa již byla ověřena službou FoxEntry. Opravdu si přejete adresu změnit?', mdConfirm, mdbYesNo, mrNo, nil, False, nil) = mrNo then
      begin
        AResult := False;
        Self.AddValidateError(Self.GetFieldCode('U_FoxEntry_Address_Valid'), 'Uložení změny dodací adresy bylo zrušeno uživatelem.');
        Exit;
      end;

      mOriginalAddress := mOriginalStreet + ', ' + mOriginalCity + ', ' +
        mOriginalPostCode + ', ' + mOriginalCountryCode;
      mCurrentAddress := mAddressBO.GetFieldValueAsString('Street') + ', ' + mAddressBO.GetFieldValueAsString('City') + ', ' + mAddressBO.GetFieldValueAsString('PostCode') + ', ' + mAddressBO.GetFieldValueAsString('CountryCode');

      MQ_AppendLog(Self, cMQ_LOG_LEVEL_WARNING, 'VALIDATION', 'FOXENTRY_ADDRESS_MANUAL_CHANGE', mUserName + ': manuální změna již validované dodací adresy.', 'Původní hodnota: "' + mOriginalAddress + '"; nová hodnota: "' + mCurrentAddress + '".');
    end;

  finally
    mAddressMoniker.Free;
    mFirmOfficeMoniker.Free;
  end;
end;


procedure MQ_VerifyOrderContacts(Self: TNxCustomBusinessObject; AAddressField: String; AIsPickupPoint: Boolean);
var
  mErrorMessage: String;
  mHasValidationError: Boolean;
  mResultJSON: TJSONSuperObject;
begin
  mHasValidationError := False;
  mResultJSON := nil;
  try
    if not Self.GetFieldValueAsBoolean('U_Foxentry_Email_Valid') then begin
      try
        if FOXENTRY_ValidateEmail(Self.ObjectSpace, Self.GetFieldValueAsString(AAddressField + '.Email'), mResultJSON) then begin
          Self.SetFieldValueAsBoolean('U_Foxentry_Email_Valid', True);
          MQ_AppendLog(Self, cMQ_LOG_LEVEL_INFO, 'VALIDATION', 'FOXENTRY_EMAIL_VALIDATION', 'E-mailová adresa byla ověřena.', '', FOXENTRY_HTTPStatusDetail(mResultJSON));
        end else begin
          mHasValidationError := True;
          MQ_AppendLog(Self, cMQ_LOG_LEVEL_ERROR, 'VALIDATION', 'FOXENTRY_EMAIL_VALIDATION', 'Emailová adresa není validní.', '', FOXENTRY_HTTPStatusDetail(mResultJSON));
        end;
      except
        mHasValidationError := True;
        mErrorMessage := ExceptionMessage;
        MQ_AppendLog(Self, cMQ_LOG_LEVEL_ERROR, 'VALIDATION', 'FOXENTRY_EMAIL_VALIDATION', 'Foxentry kontrola emailu selhala.', mErrorMessage);
      end;
      mResultJSON.Free;
      mResultJSON := nil;
    end;

    if not Self.GetFieldValueAsBoolean('U_FoxEntry_Phone_Valid') then begin
      try
        if FOXENTRY_ValidatePhone(Self.ObjectSpace, Self.GetFieldValueAsString(AAddressField + '.PhoneNumber1'), mResultJSON) then begin
          Self.SetFieldValueAsBoolean('U_FoxEntry_Phone_Valid', True);
          MQ_AppendLog(Self, cMQ_LOG_LEVEL_INFO, 'VALIDATION', 'FOXENTRY_PHONE_VALIDATION', 'Telefonní číslo bylo ověřeno.', '', FOXENTRY_HTTPStatusDetail(mResultJSON));
        end else begin
          mHasValidationError := True;
          MQ_AppendLog(Self, cMQ_LOG_LEVEL_ERROR, 'VALIDATION', 'FOXENTRY_PHONE_VALIDATION', 'Telefonní číslo "' + Self.GetFieldValueAsString(AAddressField + '.PhoneNumber1') + '" není validní.', '', FOXENTRY_HTTPStatusDetail(mResultJSON));
        end;
      except
        mHasValidationError := True;
        mErrorMessage := ExceptionMessage;
        MQ_AppendLog(Self, cMQ_LOG_LEVEL_ERROR, 'VALIDATION', 'FOXENTRY_PHONE_VALIDATION', 'Foxentry kontrola telefonního čísla selhala.', mErrorMessage);
      end;
      mResultJSON.Free;
      mResultJSON := nil;
    end;

    if not AIsPickupPoint and not Self.GetFieldValueAsBoolean('U_FoxEntry_Address_Valid') then begin
      try
        if FOXENTRY_ValidateAddress(
          Self.ObjectSpace,
          Self.GetFieldValueAsString(AAddressField + '.Street'),
          Self.GetFieldValueAsString(AAddressField + '.City'),
          Self.GetFieldValueAsString(AAddressField + '.PostCode'),
          Self.GetFieldValueAsString(AAddressField + '.CountryCode'),
          mResultJSON
        ) then begin
          Self.SetFieldValueAsBoolean('U_FoxEntry_Address_Valid', True);
          MQ_AppendLog(Self, cMQ_LOG_LEVEL_INFO, 'VALIDATION', 'FOXENTRY_ADDRESS_VALIDATION', 'Dodací adresa byla ověřena.', '', FOXENTRY_HTTPStatusDetail(mResultJSON));
        end else begin
          mHasValidationError := True;
          MQ_AppendLog(Self, cMQ_LOG_LEVEL_ERROR, 'VALIDATION', 'FOXENTRY_ADDRESS_VALIDATION', 'Dodací adresa není validní.', '', FOXENTRY_HTTPStatusDetail(mResultJSON));
        end;
      except
        mHasValidationError := True;
        mErrorMessage := ExceptionMessage;
        MQ_AppendLog(Self, cMQ_LOG_LEVEL_ERROR, 'VALIDATION', 'FOXENTRY_ADDRESS_VALIDATION', 'Foxentry kontrola adresy selhala.', mErrorMessage);
      end;
    end;

    // Výsledek kontroly mění stav pouze v úvodní fázi objednávky.
    if (Self.GetFieldValueAsString('PMState_ID') = cMQ_RO_PMState_ID_ZALOZENA) or
       (Self.GetFieldValueAsString('PMState_ID') = cMQ_RO_PMState_ID_ADRESA_NEOVERENA) or
       (Self.GetFieldValueAsString('PMState_ID') = cMQ_RO_PMState_ID_ADRESA_OVERENA) then begin
      if mHasValidationError then
        Self.SetFieldValueAsString('PMState_ID', cMQ_RO_PMState_ID_ADRESA_NEOVERENA)
      else if Self.GetFieldValueAsBoolean('U_Foxentry_Email_Valid') and
              Self.GetFieldValueAsBoolean('U_FoxEntry_Phone_Valid') and
              (AIsPickupPoint or Self.GetFieldValueAsBoolean('U_FoxEntry_Address_Valid')) then
        Self.SetFieldValueAsString('PMState_ID', cMQ_RO_PMState_ID_ADRESA_OVERENA);
    end;
  finally
    mResultJSON.Free;
  end;
end;


procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mOriginalState, mState, mAddressField: String;
  mIsPickupPoint, mContactsValid: Boolean;
  mAddressMoniker, mFirmOfficeMoniker: TNxBusinessMoniker;
begin
  if Self.GetFieldValueAsString('DocQueue_ID') <> cMQ_RO_DocQueue_ID_OPDS then
    Exit;

  mState := Self.GetFieldValueAsString('PMState_ID');
  Self.GetOriginalValue('PMState_ID', mOriginalState);
  if (mOriginalState = cMQ_RO_PMState_ID_STORNOVANA) and
     ((mState = cMQ_RO_PMState_ID_OBJEDNANA_V_CZ) or (mState = cMQ_RO_PMState_ID_ZPRACOVAVA_SE)) then
    RaiseException('order.cancel.source_already_cancelled id=' + Self.OID);
  if (mState = cMQ_RO_PMState_ID_STORNOVANA) and
     (mOriginalState <> cMQ_RO_PMState_ID_STORNOVANA) then begin
    Cancel_Order_In_CZ(Self);
    Self.SetFieldValueAsBoolean('Closed', True);
    Self.SetFieldValueAsBoolean('X_canceled', True);
    Exit;
  end;

  mAddressField := Get_DeliveryAddressField(Self.GetFieldValueAsInteger('DeliveryType'));
  if NxIsBlank(mAddressField) then
    Exit;
  mIsPickupPoint := not NxIsBlank(Self.GetFieldValueAsString(mAddressField + '.X_PickupPoint'));
  mAddressMoniker := nil;
  mFirmOfficeMoniker := nil;
  try
    mAddressMoniker := MQ_GetDeliveryAddressMoniker(Self, mFirmOfficeMoniker);
    if Assigned(mAddressMoniker) then begin
      if not mAddressMoniker.IsNull then
        MQ_VerifyOrderContacts(Self, mAddressField, mIsPickupPoint);
    end;
  finally
    mAddressMoniker.Free;
    mFirmOfficeMoniker.Free;
  end;

  mState := Self.GetFieldValueAsString('PMState_ID');
  if (mState <> cMQ_RO_PMState_ID_ADRESA_OVERENA) and
     (mState <> cMQ_RO_PMState_ID_CEKA_NA_PLATBU) then
    Exit;
  if Self.GetFieldValueAsBoolean('Closed') then
    Exit;

  mContactsValid :=
    Self.GetFieldValueAsBoolean('U_Foxentry_Email_Valid') and
    Self.GetFieldValueAsBoolean('U_FoxEntry_Phone_Valid') and
    (mIsPickupPoint or Self.GetFieldValueAsBoolean('U_FoxEntry_Address_Valid'));
  if not mContactsValid then
    Exit;

  if (Self.GetFieldValueAsInteger('X_PaymentState') = cMQ_PaymentState_ZAPLACENO) or
     (Self.GetFieldValueAsInteger('PaymentType_ID.PaymentKind') = cMQ_PaymentKind_DOBIRKA) then
    Self.SetFieldValueAsString('PMState_ID', cMQ_RO_PMState_ID_UVOLNENA)
  else
    Self.SetFieldValueAsString('PMState_ID', cMQ_RO_PMState_ID_CEKA_NA_PLATBU);
end;


begin
end.
