procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XML';
  mAction.Hint := 'XML';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportXMLFirms;
end;

procedure ImportXMLFirms(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS:TNxCustomObjectSpace;
  mXML, currNode, EntryNode, tmpNode: Variant;
  mOpenDlg: TOpenDialog;
  mCount, i: integer;
  mVarSymbol, mDocDate, mDueDate, mVatDate, mCurrencyCode, mDocNumber, mFirmICO:string;
  mPohodaID, mFirm_ID, mText, mPriceLow, mPriceHigh, mPriceLowVAT, mPriceHighVAT, mPriceNone, mPriceSum, mCurrRate, mTypeID:string;
  mBO, mRowBO:TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
  mCurrRateF:Extended;
begin
  mSite := TComponent(Sender).Site;
  mOS:=msite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import z XML';
    mOpenDlg.Filter := 'Soubory s daty (*.xml)|*.xml';
    if mOpenDlg.Execute then begin
      mXML := CreateOleObject('Msxml2.DOMDocument.6.0');
      mXML.async := false;
      mXML.resolveExternals := false;
      mXML.validateOnParse := false;

      if mXML.load(mOpenDlg.FileName) then begin
        EntryNode := mXML.documentElement.selectNodes('//*[local-name()="invoice"]');

        if not VarIsNull(EntryNode) then
          mCount := min(100000000, EntryNode.Length)
        else
          mCount := 0;
        mBO:=mOS.CreateObject(Class_ReceivedInvoice);
        for i := 0 to mCount - 1 do begin
          currNode := EntryNode.Item(i);
          mPohodaID:='';
          mFirmICO:='';
          mText:='';
          mDocDate:='';
          mDueDate:='';
          mVatDate:='';
          mVarSymbol:='';
          mDocNumber:='';
          mCurrencyCode:='';
          mPriceNone:='';
          mPriceLow:='';
          mPriceLowVAT:='';
          mPriceHigh:='';
          mPriceHighVAT:='';
          mPriceSum:='';
          mTypeID:='';
          try mTypeID := currNode.selectSingleNode('.//*[local-name()="classificationVAT"]/*[local-name()="id"]').text; except end;
          try mPohodaID := currNode.selectSingleNode('.//*[local-name()="partnerIdentity"]/*[local-name()="id"]').text; except end;
          try mFirmICO := currNode.selectSingleNode('.//*[local-name()="partnerIdentity"]/*[local-name()="address"]/*[local-name()="ico"]').text; except end;
          try mText := currNode.selectSingleNode('.//*[local-name()="invoiceHeader"]/*[local-name()="text"]').text; except end;
          try mDocDate := currNode.selectSingleNode('.//*[local-name()="invoiceHeader"]/*[local-name()="date"]').text; except end;
          try mDueDate := currNode.selectSingleNode('.//*[local-name()="invoiceHeader"]/*[local-name()="dateDue"]').text; except end;
          try mVatDate := currNode.selectSingleNode('.//*[local-name()="invoiceHeader"]/*[local-name()="dateTax"]').text; except end;
          try mVarSymbol := currNode.selectSingleNode('.//*[local-name()="invoiceHeader"]/*[local-name()="symVar"]').text; except end;
          try mDocNumber := currNode.selectSingleNode('.//*[local-name()="invoiceHeader"]/*[local-name()="originalDocument"]').text; except end;
          try mCurrencyCode := currNode.selectSingleNode('.//*[local-name()="foreignCurrency"]/*[local-name()="currency"]/*[local-name()="ids"]').text; except end;
          try mCurrRate := currNode.selectSingleNode('.//*[local-name()="foreignCurrency"]/*[local-name()="rate"]').text; except end;
          try mPriceSum := currNode.selectSingleNode('.//*[local-name()="foreignCurrency"]/*[local-name()="currency"]/*[local-name()="priceSum"]').text; except end;
          try mPriceNone := currNode.selectSingleNode('.//*[local-name()="invoiceSummary"]/*[local-name()="homeCurrency"]/*[local-name()="priceNone"]').text; except end;
          try mPriceLow := currNode.selectSingleNode('.//*[local-name()="invoiceSummary"]/*[local-name()="homeCurrency"]/*[local-name()="priceLow"]').text; except end;
          try mPriceLowVAT := currNode.selectSingleNode('.//*[local-name()="invoiceSummary"]/*[local-name()="homeCurrency"]/*[local-name()="priceLowVAT"]').text; except end;
          try mPriceHigh := currNode.selectSingleNode('.//*[local-name()="invoiceSummary"]/*[local-name()="homeCurrency"]/*[local-name()="priceHigh"]').text; except end;
          try mPriceHighVAT := currNode.selectSingleNode('.//*[local-name()="invoiceSummary"]/*[local-name()="homeCurrency"]/*[local-name()="priceHighVAT"]').text; except end;
          mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and X_PohodaID='+QuotedStr(mPohodaID),'');
          if NxIsEmptyOID(mFirm_ID) then
           mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and OrgIdentNumber='+QuotedStr(mFirmICO),'');
          if NxIsEmptyOID(mFirm_ID) then mFirm_ID:='AAA1000000';
          //if i<5 then NxShowSimpleMessage(mCurrRate,msite);
          mCurrRateF:=1;
          mBO.New;
          mBO.Prefill;
          mBO.SetFieldValueAsString('DocQueue_ID','1060000101');
          mBo.SetFieldValueAsString('Firm_ID',mFirm_ID);
          mBO.SetFieldValueAsString('Varsymbol', AnsiLeftStr(StripOnlyNumbers(mVarSymbol),10));
          mBO.SetFieldValueAsString('ExternalNumber', mDocNumber);
          mBO.SetFieldValueAsBoolean('VATDocument',true);
          mBO.SetFieldValueAsString('Period_ID',mOS.SQLSelectFirstAsString('select id from periods where code='+QuotedStr(AnsiLeftStr(mVatDate,4)),''));
          mBO.SetFieldValueAsDateTime('DocDate$Date',ParseISODate(mDocDate));
          mBO.SetFieldValueAsDateTime('DueDate$Date',ParseISODate(mDueDate));
          mBO.SetFieldValueAsDateTime('VATDate$Date',ParseISODate(mVatDate));
          mBO.SetFieldValueAsDateTime('VATAdmitDate$Date',ParseISODate(mVatDate));
          mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('rows'));
          if not(NxIsBlank(mCurrencyCode)) and (mTypeID='214') then begin
           //NxShowSimpleMessage(mbo.GetFieldValueAsString('Firm_ID.VATCountry_ID'),mSite);
           mBO.SetFieldValueAsString('Currency_ID',mOS.SQLSelectFirstAsString('select id from currencies where code='+QuotedStr(mCurrencyCode),''));
           mBO.SetFieldValueAsString('Country_ID',mbo.GetFieldValueAsString('Firm_ID.VATCountry_ID'));
           mBO.SetFieldValueAsInteger('TradeType',2);
           mBO.SetFieldValueAsBoolean('IsReverseChargeDeclared',false);
           mBO.SetFieldValueAsFloat('CurrRate',NxIBStrToFloat(mCurrRate));
           mRowBO:=mRows.AddNewObject;
           mRowBO.Prefill;
           mRowBO.SetFieldValueAsString('Text', mText);
           mRowBO.SetFieldValueAsString('Division_ID','1000000101');
           mRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
           mRowBO.SetFieldValueAsFloat('TAmountWithoutVAT', NxIBStrToFloat(mPriceSum));
          end;
          if (mTypeID in ['211'])  then begin
           mBO.SetFieldValueAsString('Currency_ID',mOS.SQLSelectFirstAsString('select id from currencies where code='+QuotedStr(mCurrencyCode),'0000CZK000'));
           if not(mbo.GetFieldValueAsString('Currency_ID')='0000CZK000') then mCurrRateF:=NxIBStrToFloat(mCurrRate);
           if NxIBStrToFloat(mPriceLow)>0 then begin
             mRowBO:=mRows.AddNewObject;
             mRowBO.Prefill;
             mRowBO.SetFieldValueAsString('Text', mText);
             mRowBO.SetFieldValueAsString('Division_ID','1000000101');
             mRowBO.SetFieldValueAsString('VatRate_ID','01200X0000');
             mRowBO.SetFieldValueAsFloat('TAmountWithoutVAT', NxIBStrToFloat(mPriceLow)/mCurrRateF);
             mRowBO.SetFieldValueAsFloat('VATTAmount', NxIBStrToFloat(mPriceLowVAT)/mCurrRateF);
           end;
           if NxIBStrToFloat(mPriceHigh)>0 then begin
             mRowBO:=mRows.AddNewObject;
             mRowBO.Prefill;
             mRowBO.SetFieldValueAsString('Text', mText);
             mRowBO.SetFieldValueAsString('Division_ID','1000000101');
             mRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
             mRowBO.SetFieldValueAsFloat('TAmountWithoutVAT', NxIBStrToFloat(mPriceHigh)/mCurrRateF);
             mRowBO.SetFieldValueAsFloat('VATTAmount', NxIBStrToFloat(mPriceHighVAT)/mCurrRateF);
           end;
          end;
          if mTypeID='245' then begin
             mRowBO:=mRows.AddNewObject;
             mRowBO.Prefill;
             mRowBO.SetFieldValueAsString('Text', mText);
             mRowBO.SetFieldValueAsString('Division_ID','1000000101');
             mRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
             mRowBO.SetFieldValueAsFloat('TAmountWithoutVAT', NxIBStrToFloat(mPriceNone)/mCurrRateF);
          end else begin
           if NxIBStrToFloat(mPriceNone)>0 then mBo.SetFieldValueAsFloat('RoundingAmount',NxIBStrToFloat(mPriceNone)/mCurrRateF);
          end;
          mBo.save;
        end;
      end;
    end;
  finally
    mOpenDlg.Free;
  end;
end;

function StripOnlyNumbers(s:string):string;
var
  i,j:Integer;
begin
  for i:=1 to Length(s) do begin
    if (s[i] in ['0','1','2','3','4','5','6','7','8','9']) then
    begin
     result:= result + s[i];
    end;
  end;
end;

function ParseISODate(const ADateStr: string): TDateTime;
var
  y, m, d: Word;
begin
  y := StrToInt(Copy(ADateStr, 1, 4));
  m := StrToInt(Copy(ADateStr, 6, 2));
  d := StrToInt(Copy(ADateStr, 9, 2));
  Result := EncodeDate(y, m, d);
end;

begin
end.