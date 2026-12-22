{
Vyvolává se při výpočtu prodejní ceny
}
procedure StoreCardUnitPrice_Hook(AContext: TNxContext; var APrice: Double; ACurrency: string; APriceWithVat: Boolean; ABusinessObject: TNxCustomBusinessObject);
Const
  cPrice = '1000000101';
Var
  mOLE : Variant;
  mEval : string;
  mUnitPrice : double;
begin
  if (ABusinessObject.ClassName <> 'TNxIssuedInvoiceRow') then exit;
  if (ABusinessObject.GetFieldCode('X_UnitPrice')>0)  then begin
    mOLE:=GetAbraOLEApplication;
    mEval := 'NxRoundByValue(NxGetStoreCardUnitPriceDef(' + QuotedStr('') + ',' + QuotedStr('') + ','
       + QuotedStr(ABusinessObject.GetFieldValueAsString('StoreCard_ID')) + ','
       + QuotedStr(cPrice) + ','
       + QuotedStr(ABusinessObject.GetFieldValueAsString('QUnit')) + ',' + 'false,'
       + QuotedStr(ABusinessObject.GetFieldValueAsString('Parent_ID.Currency_ID'))
       + ', NxNow()),1,0.01)';
    //NxGetStoreCardUnitPriceDef(Firm_ID, Store_ID, StoreCard_ID, PriceDefinition_ID,
    // StoreUnit_ID.Code, False, NxGetCompanyCurrencyID, Date)
    mUnitPrice :=  strtofloat(mOLE.Evaluate(mEval));
    ABusinessObject.SetFieldValueAsFloat('X_UnitPrice',mUnitPrice);
    //ABusinessObject.SetFieldValueAsFloat('X_UnitPrice',APrice);
  end;
end;

begin
end.
