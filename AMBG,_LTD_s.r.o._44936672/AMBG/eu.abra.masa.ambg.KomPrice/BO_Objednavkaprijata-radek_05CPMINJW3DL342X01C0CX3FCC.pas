{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mPrice:Extended;
begin
  if (AFieldCode=self.GetFieldCode('StoreCard_ID'))
     and (CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe)
     and not(AValue.AsString=AOriginalValue.AsString) and (self.GetFieldValueAsInteger('RowType')=3) then begin
     if not(NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID.DocQueue_ID'))) then begin
       if self.GetFieldValueAsBoolean('Parent_ID.DocQueue_ID.X_Komise') then begin
        if self.GetFieldValueAsString('Parent_ID.Currency_ID.Code')='CZK' then begin
         mPrice:=NxEvalObjectExprAsFloatDef(self,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
                                      + QuotedStr(self.GetFieldValueAsString('StoreCard_ID')) + ','
                                       +Quotedstr('1500000101')+', '
                                       +Quotedstr(self.GetFieldValueAsString('qunit'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
         self.SetFieldValueAsFloat('UnitPrice',mPrice);
        end;
        if self.GetFieldValueAsString('Parent_ID.Currency_ID.Code')='EUR' then begin
         mPrice:=NxEvalObjectExprAsFloatDef(self,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
                                      + QuotedStr(self.GetFieldValueAsString('StoreCard_ID')) + ','
                                       +Quotedstr('2500000101')+', '
                                       +Quotedstr(self.GetFieldValueAsString('qunit'))+',false,'+QuotedStr('0000EUR000')+','+inttostr(trunc(Date))+')',0);
         self.SetFieldValueAsFloat('UnitPrice',mPrice);
        end;
       end;
     end;
  end;
end;

begin
end.