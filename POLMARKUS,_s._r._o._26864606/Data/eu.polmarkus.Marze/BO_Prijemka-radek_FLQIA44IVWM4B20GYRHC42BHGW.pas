{
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mPrice:Extended;
begin
   mPrice:=NxEvalObjectExprAsFloatDef(self,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', ' + QuotedStr(Self.GetFieldValueAsString('StoreCard_ID')) + ','+Quotedstr('1000000101')+', '+Quotedstr(self.GetFieldValueAsString('StoreCard_ID.MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
   if (AFieldCode=self.GetFieldCode('Quantity')) or (AFieldCode=self.GetFieldCode('UnitPrice')) then begin
     self.SetFieldValueAsFloat('X_OldMargin',100-(100*(mPrice-self.GetFieldValueAsFloat('UnitPrice'))/mPrice));
   end;
end;}




{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mPrice:Extended;
begin
   if not(NxGetActualUserID_1(self)='SUPER00000') then begin
     mPrice:=NxEvalObjectExprAsFloatDef(self,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', ' + QuotedStr(Self.GetFieldValueAsString('StoreCard_ID')) + ','+Quotedstr('1000000101')+', '+Quotedstr(self.GetFieldValueAsString('StoreCard_ID.MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
     if (AFieldCode=self.GetFieldCode('UnitQuantity')) or (AFieldCode=self.GetFieldCode('UnitPrice')) then begin
       if mPrice>0 then begin
        try
         self.SetFieldValueAsFloat('X_OldMargin',(100*(mPrice-(self.GetFieldValueAsFloat('UnitPrice')*self.GetFieldValueAsFloat('Parent_ID.CurrRate')))/mPrice));
        Except

        end;
       end;
     end;
     if AFieldCode=self.GetFieldCode('X_Margin') then begin
       if (self.GetFieldValueAsFloat('X_Margin')>0) and (self.GetFieldValueAsFloat('X_Margin')<100.01)
       then self.SetFieldValueAsFloat('X_SellPrice', (self.GetFieldValueAsFloat('UnitPrice')*self.GetFieldValueAsFloat('Parent_ID.CurrRate'))/((100-self.GetFieldValueAsFloat('X_Margin'))/100)) else
       self.SetFieldValueAsFloat('X_SellPrice',0);
     end;
   end;
end;

begin
end.