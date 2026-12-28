procedure RoundingAmount (AObj: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
 mVatRate, mAmount, mAmountVAT:Extended;
begin
    mAmount:=AObj.GetFieldValueAsFloat('Amount');
    mAmount:=NxRoundByValue(mAmount,ctArithmetic,0.01);
    AObj.SetFieldValueAsFloat('Amount',mAmount);
end;

begin
end.