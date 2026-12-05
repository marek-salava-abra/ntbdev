procedure RoundingAmount (AObj: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
 mVatRate, mAmount, mAmountVAT:Extended;
begin
     mAmount:=AObj.GetFieldValueAsFloat('Amount');
     mAmountVAT:=NxRoundByValue(mAmount,ctUp,1);
     AObj.SetFieldValueAsFloat('Amount',mAmountVAT);
end;


begin
end.