{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('StoreCard_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
       if (self.GetFieldValueAsString('Parent_ID.Firm_ID.Currency_ID')='0000EUR000') then begin
        if self.GetFieldValueAsFloat('X_Price2')=0 then
         self.SetFieldValueAsFloat('X_price2',NxEvalObjectExprAsFloatDef(Self,'NxGetStoreCardUnitPriceDef('+Quotedstr(self.GetFieldValueAsString('Parent_ID.Firm_ID'))+', '+Quotedstr(self.GetFieldValueAsString('Store_ID'))+', ' + QuotedStr(self.GetFieldValueAsString('StoreCard_ID')) + ','+Quotedstr(self.GetFieldValueAsString('Parent_ID.Firm_ID.Price_ID'))+', '+Quotedstr(self.GetFieldValueAsString('Qunit'))+',false,'+QuotedStr('0000EUR000')+','+inttostr(trunc(Date))+')',0));

       end;
       if not(self.GetFieldValueAsString('Parent_ID.Firm_ID.Currency_ID')='0000EUR000') then begin
        if self.GetFieldValueAsFloat('X_Price2')=0 then
         self.SetFieldValueAsFloat('X_price2',NxEvalObjectExprAsFloatDef(Self,'NxGetStoreCardUnitPriceDef('+Quotedstr(self.GetFieldValueAsString('Parent_ID.Firm_ID'))+', '+Quotedstr(self.GetFieldValueAsString('Store_ID'))+', ' + QuotedStr(self.GetFieldValueAsString('StoreCard_ID')) + ','+Quotedstr(self.GetFieldValueAsString('Parent_ID.Firm_ID.Price_ID'))+', '+Quotedstr(self.GetFieldValueAsString('Qunit'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0));

       end;
  end;
end;

begin
end.