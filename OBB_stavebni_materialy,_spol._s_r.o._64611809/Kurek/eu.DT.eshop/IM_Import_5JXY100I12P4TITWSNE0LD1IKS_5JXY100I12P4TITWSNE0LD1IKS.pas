
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  self.OutputDocument.SetFieldValueAsString('X_Target_Name',self.InputHeaders[0].GetFieldValueAsString('Firm_ID.Name'));
  self.OutputDocument.SetFieldValueAsString('X_Target_Street',self.InputHeaders[0].GetFieldValueAsString('FirmOffice_ID.Address_ID.Street'));
  self.OutputDocument.SetFieldValueAsString('X_Target_City',self.InputHeaders[0].GetFieldValueAsString('FirmOffice_ID.Address_ID.City'));
  self.OutputDocument.SetFieldValueAsString('X_Target_PostCode',self.InputHeaders[0].GetFieldValueAsString('FirmOffice_ID.Address_ID.PostCode'));
  self.OutputDocument.SetFieldValueAsString('X_Target_Email',self.InputHeaders[0].GetFieldValueAsString('FirmOffice_ID.Address_ID.Email'));
  self.OutputDocument.SetFieldValueAsString('X_Target_PhoneNumber',self.InputHeaders[0].GetFieldValueAsString('FirmOffice_ID.Address_ID.PhoneNumber1'));
  self.OutputDocument.SetFieldValueAsString('X_PinToPickup',self.InputHeaders[0].GetFieldValueAsString('X_PinToPickup'));
  if not(NxIsBlank(self.InputHeaders[0].GetFieldValueAsString('ExternalNumber'))) then
   self.OutputDocument.SetFieldValueAsString('ExternalNumber',self.InputHeaders[0].GetFieldValueAsString('ExternalNumber')) else
   self.OutputDocument.SetFieldValueAsString('ExternalNumber',self.InputHeaders[0].DisplayName);
  self.OutputDocument.SetFieldValueAsString('U_TransportText',self.InputHeaders[0].GetFieldValueAsString('TransportationType_ID.Name'));
  self.OutputDocument.SetFieldValueAsString('U_Note',self.InputHeaders[0].GetFieldValueAsString('U_Note'));
  self.OutputDocument.SetFieldValueAsBoolean('X_Paid',self.InputHeaders[0].GetFieldValueAsBoolean('X_Paid'));
  if self.InputHeaders[0].GetFieldValueAsString('PaymentType_ID')='#000000001' then self.OutputDocument.SetFieldValueAsBoolean('X_CashOnDelivery',true);
  if self.InputHeaders[0].GetFieldValueAsBoolean('PricesWithVAT') then self.OutputDocument.SetFieldValueAsBoolean('PricesWithVAT',true) else
       self.OutputDocument.SetFieldValueAsBoolean('PricesWithVAT',false);
  self.OutputDocument.SetFieldValueAsInteger('VATAlgorithm',self.InputHeaders[0].GetFieldValueAsInteger('VATAlgorithm'));
  self.OutputDocument.SetFieldValueAsInteger('VATFromAbovePrecision',self.InputHeaders[0].GetFieldValueAsInteger('VATFromAbovePrecision'));
  self.OutputDocument.SetFieldValueAsInteger('VATFromAboveType',self.InputHeaders[0].GetFieldValueAsInteger('VATFromAboveType'));
  self.OutputDocument.SetFieldValueAsInteger('VATRounding',self.InputHeaders[0].GetFieldValueAsInteger('VATRounding'));
end;

procedure AfterFillOutputRowFromInputRow_Hook(Self: TNxDocumentImportManager; AInputRow: TNxCustomBusinessObject; aOutputRow: TNxCustomBusinessObject);
begin
  //if self.InputHeaders[0].GetFieldValueAsBoolean('PricesWithVAT') then
  //aOutputRow.SetFieldValueAsFloat('UnitPrice',AInputRow.GetFieldValueAsFloat('UnitPrice')/((100+AInputRow.GetFieldValueAsFloat('VatRate'))/100)) else
  //NxShowSimpleMessage(FloatToStr(AInputRow.GetFieldValueAsFloat('TamountWithoutVat')),nil);
  if aOutputRow.GetFieldValueAsInteger('RowType')=3 then begin
    aOutputRow.SetFieldValueAsFloat('UnitPrice',AInputRow.GetFieldValueAsFloat('UnitPrice'));
    aOutputRow.SetFieldValueAsFloat('TotalPrice',AInputRow.GetFieldValueAsFloat('TotalPrice'));
  end;
  if aOutputRow.GetFieldValueAsInteger('RowType')=2 then begin
    aOutputRow.SetFieldValueAsFloat('UnitPrice',AInputRow.GetFieldValueAsFloat('UnitPrice'));
    //aOutputRow.SetFieldValueAsFloat('TotalPrice',AInputRow.GetFieldValueAsFloat('TotalPrice'));
  end;
end;



begin
end.