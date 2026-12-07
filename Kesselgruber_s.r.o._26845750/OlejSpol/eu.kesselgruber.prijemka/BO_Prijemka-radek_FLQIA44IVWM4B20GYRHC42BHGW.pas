{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mPrice1, mPrice2,mPrice3,mPrice4:Extended;
 mNewPrice1, mNewPrice2,mNewPrice3,mNewPrice4:Extended;
 mContext:TNxContext;
begin
  if (AFieldCode=self.GetFieldCode('StoreCard_ID')) and not(avalue.AsString=AOriginalValue.AsString) then begin
   if NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID')) then begin
      self.SetFieldValueAsFloat('U_cenik',0);
      self.SetFieldValueAsFloat('U_novacena',0);
      self.SetFieldValueAsBoolean('U_precenit',false);

   end;
    if not(NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID'))) then begin
    mPrice1:=NxEvalObjectExprAsFloatDef(self,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
     + QuotedStr(self.GetFieldValueAsString('StoreCard_ID')) + ','+Quotedstr('1000000101')+', '+Quotedstr(self.GetFieldValueAsString('Qunit'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
    mPrice2:=NxEvalObjectExprAsFloatDef(self,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
     + QuotedStr(self.GetFieldValueAsString('StoreCard_ID')) + ','+Quotedstr('2000000101')+', '+Quotedstr(self.GetFieldValueAsString('Qunit'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
    //mContext:=NxCreateContext_1(self);
    //
   // NxShowSimpleMessage('test',nil);
    end;
  end;
end;


Function GetPrices(var mContext:TNxContext;var mPrice1, mPrice2,mPrice3,mPrice4,mNewPrice1, mNewPrice2,mNewPrice3,mNewPrice4:Extended;):boolean;
var
 mLabel:TLabel;
 mButOk, mButCancel : TButton;
 mResult : integer;
 mForm : TForm;


begin
    //mForm:= TForm.Create(mContext);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 410;
    mForm.Height:= 230;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro platbu';

end;

begin
end.