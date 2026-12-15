
{PrintToBase64 - eu.abra.alec.TPDF.qr.PrintToBase64(AReportHelper:TNxQRScriptHelper; AObjectID, ADynSource, AReportID:String):String;}

const
  cEbNamespace = 'http://www.ebinterface.at/schema/6p1/';
  cEbSupplierID = '';
  cEbInvoiceDeliveryRows = ' FROM IssuedInvoices2 II2 JOIN StoreDocuments2 SD2 ON SD2.ID = II2.ProvideRow_ID JOIN StoreDocuments SD ON SD.ID = SD2.Parent_ID AND SD.DocumentType = ''21'' ';

function PrintToBase64(AReportHelper:TNxQRScriptHelper; AObjectID, ADataSource, AReportID:String):String;
var
  mBytes: TBytes;
  mContext: TNxContext;
  mList: TStringList;
begin
  Result:= '';
  mContext:= NxCreateContext(AReportHelper.ObjectSpace);
  mList:= TStringList.Create;
  try
    mList.Add(AObjectID);
    mBytes:= CFxReportManager.PrintByIDsToBytes(mContext, mList, ADataSource, AReportID, pekPDF);
    Result:= EncodeBase64(mBytes);
  finally
    mList.Free;
  end;
end;

// ebInterface 6.1 for e-Rechnung.gv.at. The QR library name is retained for existing AEF callers.
// Specification: https://github.com/austriapro/ebinterface-standards/tree/master/schemas/ebInterface6p1
// TODO comments mark unresolved business mappings; no placeholder data is emitted.

function EbAddElement(AParent: Variant; AName: string): Variant;
var
  mDocument, mNode: Variant;
begin
  mDocument:= AParent.ownerDocument;
  mNode:= mDocument.createNode(1, AName, cEbNamespace);
  AParent.appendChild(mNode);
  Result:= mNode;
end;

function EbAddText(AParent: Variant; AName, AValue: string): Variant;
var
  mNode: Variant;
begin
  mNode:= EbAddElement(AParent, AName);
  mNode.text:= AValue;
  Result:= mNode;
end;

function EbAmount(AValue: Extended): string;
begin
  Result:= NxIBFormatFloat('0.00', AValue);
end;

function EbRequired(AValue, AField: string): string;
begin
  Result:= Trim(AValue);
  if Result = '' then RaiseException('ebInterface: missing ' + AField);
end;

function EbIdentifier(AValue, AField: string): string;
begin
  Result:= EbRequired(AValue, AField);
  if Length(Result) > 255 then RaiseException('ebInterface: value too long for ' + AField);
end;

function EbIsNumeric(AValue: string): Boolean;
var
  i: Integer;
begin
  Result:= False;
  if AValue = '' then Exit;
  for i:= 1 to Length(AValue) do
    if (AValue[i] < '0') or (AValue[i] > '9') then Exit;
  Result:= True;
end;

function EbRequiresOrderPositions(AOrderID: string): Boolean;
begin
  Result:= (Length(AOrderID) = 10) and EbIsNumeric(AOrderID);
end;

function EbFindOrderDisplayName(AInvoice: TNxCustomBusinessObject): string;
var
  mOrderIDs: TStringList;
  mOrder: TNxCustomBusinessObject;
begin
  Result:= '';
  mOrderIDs:= TStringList.Create;
  try
    AInvoice.ObjectSpace.SQLSelect('SELECT DISTINCT RO.ID' + cEbInvoiceDeliveryRows + 'LEFT JOIN ReceivedOrders2 RO2 ON RO2.ID = SD2.ProvideRow_ID JOIN ReceivedOrders RO ON RO.ID = COALESCE(RO2.Parent_ID, SD2.Provide_ID) ' +
      'WHERE II2.RowType BETWEEN 1 AND 3 AND II2.Parent_ID = ' + QuotedStr(AInvoice.OID), mOrderIDs);
    if mOrderIDs.Count <> 1 then Exit;
    mOrder:= AInvoice.ObjectSpace.CreateObject(Class_ReceivedOrder);
    try
      mOrder.Load(mOrderIDs.Strings[0], nil);
      Result:= mOrder.DisplayName;
    finally
      mOrder.Free;
    end;
  finally
    mOrderIDs.Free;
  end;
end;

procedure EbLoadOrderPositions(AInvoice: TNxCustomBusinessObject; APositions: TStringList);
var
  mRows: TMemoryDataset;
  mPosition: string;
begin
  mRows:= TMemoryDataset.Create(nil);
  try
    AInvoice.ObjectSpace.SQLSelect2('SELECT II2.ID AS InvoiceRowID, RO2.PosIndex AS OrderPosition' + cEbInvoiceDeliveryRows +
      'JOIN ReceivedOrders2 RO2 ON RO2.ID = SD2.ProvideRow_ID WHERE II2.RowType BETWEEN 1 AND 3 AND II2.Parent_ID = ' + QuotedStr(AInvoice.OID), mRows);
    if not mRows.Active then Exit;
    mRows.First;
    while not mRows.Eof do
    begin
      mPosition:= Trim(mRows.FieldByName('OrderPosition').AsString);
      if EbIsNumeric(mPosition) then APositions.Values[mRows.FieldByName('InvoiceRowID').AsString]:= mPosition;
      mRows.Next;
    end;
  finally
    mRows.Free;
  end;
end;

function EbLineDescription(ARow: TNxCustomBusinessObject; ARowType: Integer): string;
begin
  if ARowType = 3 then Result:= ARow.GetFieldValueAsString('StoreCard_ID.Name')
  else Result:= ARow.GetFieldValueAsString('Text');
end;

procedure EbAddPayment(AInvoiceNode: Variant; AInvoice: TNxCustomBusinessObject; APayable: Extended);
var
  mIBAN, mReference: string;
  mMethod, mTransfer, mAccount: Variant;
  mPaymentKind: Integer;
begin
  if APayable < -0.004 then RaiseException('ebInterface: a negative payable amount requires a credit note.');
  mMethod:= EbAddElement(AInvoiceNode, 'PaymentMethod');
  if Abs(APayable) <= 0.004 then
  begin
    EbAddElement(mMethod, 'NoPayment');
    Exit;
  end;
  if NxIsEmptyOID(AInvoice.GetFieldValueAsString('PaymentType_ID')) then RaiseException('ebInterface: select a payment type on the invoice.');
  mPaymentKind:= AInvoice.GetFieldValueAsInteger('PaymentType_ID.PaymentKind');
  if mPaymentKind <> 0 then RaiseException('ebInterface: unsupported payment type (PaymentKind=' + IntToStr(mPaymentKind) + '). Bank transfer requires PaymentKind=0.');
  mIBAN:= UpperCase(NxSearchReplace(Trim(AInvoice.GetFieldValueAsString('BankAccount_ID.IBANCode')), ' ', '', [srAll]));
  if (Length(mIBAN) < 15) or (Length(mIBAN) > 34) then RaiseException('ebInterface: the IBAN for the bank account on the invoice is missing or invalid.');
  mTransfer:= EbAddElement(mMethod, 'UniversalBankTransaction');
  mAccount:= EbAddElement(mTransfer, 'BeneficiaryAccount');
  EbAddText(mAccount, 'IBAN', mIBAN);
  mReference:= Trim(AInvoice.GetFieldValueAsString('VarSymbol'));
  if (mReference <> '') and (Length(mReference) <= 35) then EbAddText(mTransfer, 'PaymentReference', mReference);
end;

procedure EbAddFurtherIdentification(ABiller: Variant; AKind, AValue: string);
var
  mIdentification: Variant;
begin
  mIdentification:= EbAddText(ABiller, 'FurtherIdentification', EbIdentifier(AValue, AKind));
  mIdentification.setAttribute('IdentificationType', AKind);
end;

procedure EbAddAddress(AParty: Variant; AName, AStreet, ATown, AZIP, ACountry, AEmail: string);
var
  mAddress, mCountry: Variant;
begin
  mAddress:= EbAddElement(AParty, 'Address');
  EbAddText(mAddress, 'Name', EbRequired(AName, 'Address/Name'));
  if Trim(AStreet) <> '' then EbAddText(mAddress, 'Street', AStreet);
  EbAddText(mAddress, 'Town', EbRequired(ATown, 'Address/Town'));
  EbAddText(mAddress, 'ZIP', EbRequired(AZIP, 'Address/ZIP'));
  mCountry:= EbAddText(mAddress, 'Country', ACountry);
  mCountry.setAttribute('CountryCode', EbRequired(ACountry, 'CountryCode'));
  if Trim(AEmail) <> '' then EbAddText(mAddress, 'Email', AEmail);
end;

procedure EbAddTaxItem(AParent: Variant; ABase, ATax, ARate: Extended);
var
  mItem, mPercent: Variant;
begin
  // TODO: map VAT regimes to S/Z/E/AE/K/G/O and exemption reasons.
  // A zero rate does not identify the tax regime. Never guess its category.
  if ARate <= 0 then RaiseException('ebInterface TODO: zero/exempt/reverse-charge VAT category is not mapped.');
  mItem:= EbAddElement(AParent, 'TaxItem');
  EbAddText(mItem, 'TaxableAmount', EbAmount(ABase));
  mPercent:= EbAddText(mItem, 'TaxPercent', EbAmount(ARate));
  mPercent.setAttribute('TaxCategoryCode', 'S');
  EbAddText(mItem, 'TaxAmount', EbAmount(ATax));
end;

procedure EbAddTaxTotals(ABases, ATaxes: TStringList; ARate, ABase, ATax: Extended);
var
  mKey: string;
begin
  mKey:= EbAmount(ARate);
  if ABases.IndexOfName(mKey) < 0 then
  begin
    ABases.Values[mKey]:= '0.00';
    ATaxes.Values[mKey]:= '0.00';
  end;
  ABases.Values[mKey]:= EbAmount(NxIBStrToFloat(ABases.Values[mKey]) + ABase);
  ATaxes.Values[mKey]:= EbAmount(NxIBStrToFloat(ATaxes.Values[mKey]) + ATax);
end;

function BuildEbInterfaceXML(AInvoice: TNxCustomBusinessObject): TBytes;
var
  mRows: TNxCustomBusinessMonikerCollection;
  mRow: TNxCustomBusinessObject;
  mBases, mTaxes, mOrderPositions: TStringList;
  mXML, mInvoiceNode, mItems, mItem, mQuantityNode, mOrderReference: Variant;
  mBiller, mRecipient, mDetails, mTax, mConditions: Variant;
  mXMLText, mNotes, mRateKey, mUnit, mPrice: string;
  mCurrency, mSellerEmail, mSellerVAT, mRecipientVAT, mOrderID, mOrderPosition, mSupplierID: string;
  mNet, mGross, mPaid, mLineNet, mLineTax, mRate, mQuantity: Extended;
  mSumNet, mSumTax, mRounding, mRowRounding: Extended;
  mTaxableBase, mRecordedTax, mExpectedTax: Extended;
  mDueDate: TDateTime;
  i, mRowType, mLineCount, mRoundingRowCount: Integer;
  mRequireOrderPositions: Boolean;
begin
  if not Assigned(AInvoice) then RaiseException('ebInterface: select an issued invoice.');
  mRecipientVAT:= EbRequired(AInvoice.GetFieldValueAsString('Firm_ID.VATIdentNumber'), 'recipient VAT identification number (Firm_ID.VATIdentNumber)');
  mOrderID:= Trim(EbFindOrderDisplayName(AInvoice));
  if mOrderID = '' then mOrderID:= AInvoice.GetFieldValueAsString('VarSymbol');
  mOrderID:= EbIdentifier(mOrderID, 'InvoiceRecipient/OrderReference/OrderID');
  mSupplierID:= EbIdentifier(cEbSupplierID, 'Biller/InvoiceRecipientsBillerID (cEbSupplierID)');
  mRequireOrderPositions:= EbRequiresOrderPositions(mOrderID);
  mCurrency:= EbRequired(AInvoice.GetFieldValueAsString('Currency_ID.Code'), 'InvoiceCurrency');
  mNet:= AInvoice.GetFieldValueAsFloat('AmountWithoutVAT');
  mGross:= AInvoice.GetFieldValueAsFloat('Amount');
  mPaid:= AInvoice.GetFieldValueAsFloat('PaidAmount');
  // TODO: CreditMemo, advances, final settlement and deposit deductions.
  if (mNet < 0) or (mGross < 0) then RaiseException('ebInterface TODO: credit documents are not mapped.');
  mRounding:= AInvoice.GetFieldValueAsFloat('RoundingAmount');

  mRows:= AInvoice.GetLoadedCollectionMonikerForFieldCode(AInvoice.GetFieldCode('Rows'));
  mBases:= TStringList.Create;
  mTaxes:= TStringList.Create;
  mOrderPositions:= nil;
  try
    if mRequireOrderPositions then
    begin
      mOrderPositions:= TStringList.Create;
      EbLoadOrderPositions(AInvoice, mOrderPositions);
    end;
    mXML:= CreateOleObject('Msxml2.DOMDocument.6.0');
    if VarIsNull(mXML) then RaiseException('ebInterface: MSXML 6.0 is unavailable.');
    mItems:= mXML.createNode(1, 'ItemList', cEbNamespace);
    mNotes:= '';
    mSumNet:= 0;
    mSumTax:= 0;
    mLineCount:= 0;
    mRowRounding:= 0;
    mRoundingRowCount:= 0;
    for i:= 0 to mRows.Count - 1 do
    begin
      mRow:= mRows.BusinessObject[i];
      mRowType:= mRow.GetFieldValueAsInteger('RowType');
      if mRowType = 4 then
      begin
        // PosIndex is only row order. Classification does not depend on row text.
        mLineNet:= mRow.GetFieldValueAsFloat('TAmountWithoutVAT');
        mLineTax:= mRow.GetFieldValueAsFloat('TAmount') - mLineNet;
        if NxIsEmptyOID(mRow.GetFieldValueAsString('VATRate_ID')) then
        begin
          if Abs(mLineTax) > 0.004 then RaiseException('ebInterface: rounding without VATRate_ID contains VAT.');
          mRowRounding:= mRowRounding + mRow.GetFieldValueAsFloat('TAmount');
          mRoundingRowCount:= mRoundingRowCount + 1;
        end
        else
        begin
          // A VAT rounding row can also change the taxable base (taxed invoice rounding).
          // TODO: represent nonzero base via ReductionAndSurchargeDetails, including its VAT.
          if Abs(mLineNet) > 0.004 then RaiseException('ebInterface TODO: VAT rounding changes the taxable base; map allowance/charge.');
          if Abs(mLineTax) > 0.004 then
          begin
            if mRow.GetFieldValueAsInteger('VATMode') <> 0 then RaiseException('ebInterface TODO: VAT rounding in a special VAT regime is not mapped.');
            mRate:= mRow.GetFieldValueAsFloat('VATRate');
            if mRate <= 0 then RaiseException('ebInterface: VAT rounding requires a positive VAT rate.');
            EbAddTaxTotals(mBases, mTaxes, mRate, 0, mLineTax);
            mSumTax:= mSumTax + mLineTax;
          end;
        end;
      end
      else if mRowType = 0 then
      begin
        mNotes:= mNotes + mRow.GetFieldValueAsString('Text') + #13#10;
      end
      else
      begin
        // TODO: map deposit deductions and other special row types explicitly.
        if mRowType = 5 then RaiseException('ebInterface TODO: VAT deposit deduction (RowType=5) is not mapped. Invoice=' + AInvoice.DisplayName + ', row ID=' + mRow.OID + ', PosIndex=' + IntToStr(mRow.GetFieldValueAsInteger('PosIndex')) + ' [ebInterface rounding-v2]');
        if (mRowType < 1) or (mRowType > 3) then RaiseException('ebInterface TODO: unsupported RowType=' + IntToStr(mRowType) + ', invoice=' + AInvoice.DisplayName + ', row ID=' + mRow.OID + ', PosIndex=' + IntToStr(mRow.GetFieldValueAsInteger('PosIndex')) + ' [ebInterface rounding-v2]');
        mLineNet:= mRow.GetFieldValueAsFloat('TAmountWithoutVAT');
        mLineTax:= mRow.GetFieldValueAsFloat('TAmount') - mLineNet;
        mRate:= mRow.GetFieldValueAsFloat('VATRate');
        if mRowType = 1 then
        begin
          mQuantity:= 1;
          mUnit:= 'C62';
          mPrice:= NxIBFormatFloat('0.0000', mLineNet);
        end
        else
        begin
          mQuantity:= mRow.GetFieldValueAsFloat('UnitQuantity');
          // ebInterface Unit permits the source unit; do not label everything C62.
          mUnit:= EbRequired(mRow.GetFieldValueAsString('QUnit'), 'Quantity/Unit');
          mPrice:= NxIBFormatFloat('0.0000', mRow.GetFieldValueAsFloat('UnitPrice'));
        end;
        if mQuantity <= 0 then RaiseException('ebInterface: quantity must be positive at position ' + IntToStr(i + 1));
        if mLineNet < 0 then RaiseException('ebInterface TODO: negative invoice lines are not mapped.');
        // The entered price can include VAT or exclude discounts. Preserve the recorded net line total.
        if Abs(NxIBStrToFloat(mPrice) * mQuantity - mLineNet) > 0.004 then
        begin
          mPrice:= NxIBFormatFloat('0.0000', mLineNet / mQuantity);
          if Abs(NxIBStrToFloat(mPrice) * mQuantity - mLineNet) > 0.004 then RaiseException('ebInterface TODO: BaseQuantity is needed at position ' + IntToStr(i + 1));
        end;
        mLineCount:= mLineCount + 1;
        if mLineCount > 999 then RaiseException('e-Rechnung.gv.at: maximum 999 invoice lines.');
        mItem:= EbAddElement(mItems, 'ListLineItem');
        EbAddText(mItem, 'PositionNumber', IntToStr(mLineCount));
        EbAddText(mItem, 'Description', EbRequired(EbLineDescription(mRow, mRowType), 'ListLineItem/Description'));
        mQuantityNode:= EbAddText(mItem, 'Quantity', NxIBFormatFloat('0.0000', mQuantity));
        mQuantityNode.setAttribute('Unit', mUnit);
        EbAddText(mItem, 'UnitPrice', mPrice);
        if mRequireOrderPositions then
        begin
          mOrderPosition:= mOrderPositions.Values[mRow.OID];
          if mOrderPosition = '' then mOrderPosition:= IntToStr(mRow.GetFieldValueAsInteger('PosIndex'));
          mOrderReference:= EbAddElement(mItem, 'InvoiceRecipientsOrderReference');
          EbAddText(mOrderReference, 'OrderID', mOrderID);
          EbAddText(mOrderReference, 'OrderPositionNumber', mOrderPosition);
        end;
        EbAddTaxItem(mItem, mLineNet, mLineTax, mRate);
        EbAddText(mItem, 'LineItemAmount', EbAmount(mLineNet));
        EbAddTaxTotals(mBases, mTaxes, mRate, mLineNet, mLineTax);
        mSumNet:= mSumNet + mLineNet;
        mSumTax:= mSumTax + mLineTax;
      end;
    end;
    if mLineCount = 0 then RaiseException('ebInterface: invoice has no billable lines.');
    // New ABRA algorithm stores rounding in rows AND the header; do not add both.
    // Old documents can have header-only rounding. Use the same amount once.
    if (mRoundingRowCount > 0) and (Abs(mRowRounding - mRounding) > 0.004) then RaiseException('ebInterface: header rounding differs from non-taxable rounding rows.');
    // ABRA Amount and AmountWithoutVAT include non-taxable rounding.
    if (Abs(mSumNet + mRounding - mNet) > 0.004) or (Abs(mSumNet + mSumTax + mRounding - mGross) > 0.004) then RaiseException('ebInterface TODO: line totals differ from invoice totals; resolve adjustments/deposits.');

    mInvoiceNode:= mXML.createNode(1, 'Invoice', cEbNamespace);
    mXML.appendChild(mInvoiceNode);
    mInvoiceNode.setAttribute('GeneratingSystem', 'ABRA Gen');
    mInvoiceNode.setAttribute('DocumentType', 'Invoice');
    mInvoiceNode.setAttribute('InvoiceCurrency', mCurrency);
    EbAddText(mInvoiceNode, 'InvoiceNumber', EbIdentifier(AInvoice.DisplayName, 'InvoiceNumber'));
    EbAddText(mInvoiceNode, 'InvoiceDate', FormatDateTime('yyyy-mm-dd', AInvoice.GetFieldValueAsDateTime('DocDate$DATE')));
    mBiller:= EbAddElement(mInvoiceNode, 'Biller');
    mSellerVAT:= EbRequired(NxEvalObjectExprAsString(AInvoice, 'NxGetCompanyVATIdentNumber'), 'Biller/VATIdentificationNumber');
    EbAddText(mBiller, 'VATIdentificationNumber', mSellerVAT);
    // Austrian entity: https://www.evi.gv.at/f/565868i and https://www.lipoelastic.at/impressum
    if UpperCase(mSellerVAT) = 'ATU77365478' then
    begin
      EbAddFurtherIdentification(mBiller, 'FS', 'Wien');
      EbAddFurtherIdentification(mBiller, 'FN', '565868i');
      EbAddFurtherIdentification(mBiller, 'FBG', 'Handelsgericht Wien');
    end;
    mSellerEmail:= EbRequired(NxEvalObjectExprAsString(AInvoice, 'NxGetCompanyAddress(''EMail'')'), 'Biller/Address/Email');
    EbAddAddress(mBiller, NxEvalObjectExprAsString(AInvoice, 'NxGetCompanyName'), NxEvalObjectExprAsString(AInvoice, 'NxGetCompanyAddress(''Street'')'), NxEvalObjectExprAsString(AInvoice, 'NxGetCompanyAddress(''City'')'), NxEvalObjectExprAsString(AInvoice, 'NxGetCompanyAddress(''PostCode'')'),
      'AT', mSellerEmail);
    EbAddText(mBiller, 'InvoiceRecipientsBillerID', mSupplierID);
    mRecipient:= EbAddElement(mInvoiceNode, 'InvoiceRecipient');
    EbAddText(mRecipient, 'VATIdentificationNumber', mRecipientVAT);
    mOrderReference:= EbAddElement(mRecipient, 'OrderReference');
    EbAddText(mOrderReference, 'OrderID', mOrderID);
    EbAddAddress(mRecipient, AInvoice.GetFieldValueAsString('Firm_ID.Name'), AInvoice.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Street'), AInvoice.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.City'), AInvoice.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PostCode'),
      AInvoice.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.CountryCode'), '');
    mDetails:= EbAddElement(mInvoiceNode, 'Details');
    if Trim(mNotes) <> '' then EbAddText(mDetails, 'HeaderDescription', Trim(mNotes));
    mDetails.appendChild(mItems);
    mTax:= EbAddElement(mInvoiceNode, 'Tax');
    for i:= 0 to mBases.Count - 1 do
    begin
      mRateKey:= mBases.Names[i];
      mRate:= NxIBStrToFloat(mRateKey);
      mTaxableBase:= NxIBStrToFloat(mBases.Values[mRateKey]);
      mRecordedTax:= NxIBStrToFloat(mTaxes.Values[mRateKey]);
      mExpectedTax:= NxIBStrToFloat(EbAmount(mTaxableBase * mRate / 100));
      if Abs(mRecordedTax - mExpectedTax) > 0.004 then RaiseException('ebInterface: VAT summary does not match taxable base and rate ' + mRateKey + '. Check VAT rounding settings; the exporter does not alter the recorded VAT.');
      EbAddTaxItem(mTax, mTaxableBase, mRecordedTax, mRate);
    end;
    EbAddText(mInvoiceNode, 'TotalGrossAmount', EbAmount(mGross - mRounding));
    if Abs(mPaid) > 0.004 then EbAddText(mInvoiceNode, 'PrepaidAmount', EbAmount(mPaid));
    if Abs(mRounding) > 0.004 then EbAddText(mInvoiceNode, 'RoundingAmount', EbAmount(mRounding));
    EbAddText(mInvoiceNode, 'PayableAmount', EbAmount(mGross - mPaid));
    EbAddPayment(mInvoiceNode, AInvoice, mGross - mPaid);
    mDueDate:= AInvoice.GetFieldValueAsDateTime('DueDate$DATE');
    if Trunc(mDueDate) > Date + 999 then RaiseException('e-Rechnung.gv.at: due date is more than 999 days in the future.');
    if mDueDate > 0 then
    begin
      mConditions:= EbAddElement(mInvoiceNode, 'PaymentConditions');
      EbAddText(mConditions, 'DueDate', FormatDateTime('yyyy-mm-dd', mDueDate));
    end;
    mXMLText:= mXML.xml;
    Result:= TEncoding.UTF8.GetBytes('<?xml version="1.0" encoding="UTF-8"?>' + #13#10 + mXMLText);
  finally
    if Assigned(mOrderPositions) then mOrderPositions.Free;
    mTaxes.Free;
    mBases.Free;
  end;
end;

begin
end.
