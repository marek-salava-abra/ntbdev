

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin

  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) {and (CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe)} then begin
     if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.VatCountry_ID'))) and  not(self.GetFieldValueAsString('Firm_ID.VatCountry_ID.code') in ['CZ'])
        and not(NxIsBlank(self.GetFieldValueAsString('Firm_ID.VATIdentNumber'))) then begin
        if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
          self.SetFieldValueAsInteger('TradeType',2);
          Self.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
          self.SetFieldValueAsString('IntrastatTransactionType_ID','1001000000');
          self.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');
          {if not(nxisemptyoid(self.GetFieldValueAsString('Firm_ID.Currency_ID'))) then
           self.SetFieldValueAsString('Currency_ID',self.GetFieldValueAsString('Firm_ID.Currency_ID'));}
          if not(nxisemptyoid(self.GetFieldValueAsString('Firm_ID'))) then begin
           if not(nxisemptyoid(self.GetFieldValueAsString('Firm_ID.VatCountry_ID'))) then
            self.SetFieldValueAsString('Country_ID',self.GetFieldValueAsString('Firm_ID.VatCountry_ID'));
          end;
        end;
     end;
     if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.U_bankAccount_ID'))) then begin
        self.SetFieldValueAsString('BankAccount_ID',self.GetFieldValueAsString('Firm_ID.U_bankAccount_ID'));
     end;
  end;
end;

// Pořešení přepočtu do HUF při poslání OP z E-shopu
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mRows: TNxCustomBusinessMonikerCollection;
  i: Integer;
  mPrice: Extended;
  mSC_ID:String;
begin
  if CFxNxRuntime.NxGetEnvironmentType = reWebServices then begin
    if osNew in Self.State then begin
      if self.GetFieldValueAsString('Firm_ID.Currency_ID.Code') = 'HUF' then begin
        if self.GetFieldValueAsString('Currency_ID.code') = 'HUF' then begin
          mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('rows'));
          if mRows.Count > 0 then begin

            (*mStockType_ID:=self.ObjectSpace.SQLSelectFirstAsString(
              'select top 1 id from pricedefinitions where hidden = ''N'' and '+
              'currency_id = '+QuotedStr(self.GetFieldValueAsString('Currency_ID'))
            ,'');*)

            for i:=0 to mRows.Count - 1 do begin
              (*mPrice:=0;
              mPrice:=NxEvalObjectExprAsFloatDef(Self,
                'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+
                Quotedstr('')+', ' +
                QuotedStr(mrows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'))+','+
                Quotedstr(mStockType_ID)+', '+
                Quotedstr(mrows.BusinessObject[i].GetFieldValueAsString('Qunit'))+
                ',false,'+
                QuotedStr(mrows.BusinessObject[i].GetFieldValueAsString('Parent_ID.Currency_ID'))+','+
                inttostr(trunc(self.GetFieldValueAsFloat('docdate$date')))+')',0);*)

              mSC_ID:=mRows.BusinessObject[i].GetFieldValueAsString('Storecard_id');
              mrows.BusinessObject[i].SetFieldValueAsString('StoreCard_ID','');
              mrows.BusinessObject[i].SetFieldValueAsString('StoreCard_ID',mSC_ID);
            end;
          end;
        end;
      end;
    end;
  end;
end;

begin
end.