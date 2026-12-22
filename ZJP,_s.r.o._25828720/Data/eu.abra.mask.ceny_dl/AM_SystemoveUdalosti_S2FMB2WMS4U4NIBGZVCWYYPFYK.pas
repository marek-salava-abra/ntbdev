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
  if (ABusinessObject.ClassName <> 'TNxBillOFDeliveryRow') then exit;
  if (ABusinessObject.GetFieldCode('U_Cena_celkem')=0)  then begin
    mOLE:=GetAbraOLEApplication;
    mEval := 'NxRoundByValue(NxGetStoreCardUnitPriceDef(' + QuotedStr('') + ',' + QuotedStr('') + ','
       + QuotedStr(ABusinessObject.GetFieldValueAsString('StoreCard_ID')) + ','
       + QuotedStr(cPrice) + ','
       + QuotedStr(ABusinessObject.GetFieldValueAsString('QUnit')) + ',' + 'false,'
       + QuotedStr(ABusinessObject.GetFieldValueAsString('Parent_ID.Currency_ID'))
       + ', NxNow()),1,0.01)';
    mUnitPrice :=  strtofloat(mOLE.Evaluate(mEval));
    ShowMessage(FloatToStr(munitprice));
    ABusinessObject.SetFieldValueAsFloat('U_Cena_celkem',mUnitPrice);
  end;
end;

begin
end.
