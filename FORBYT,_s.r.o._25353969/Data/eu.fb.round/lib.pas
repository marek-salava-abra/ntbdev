 procedure RoundingAmount (AObj: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
 mVatRate, mAmount, mAmountVAT:Extended;
begin
  //NxScriptingLog.EnterSection('Ceny');
    // NxScriptingLog.WriteEvent(logdebug, '1:' + AObj.OID);
     mVatRate:=AObj.GetFieldValueAsFloat('Parent_ID.StoreCard_ID.VATRate');
     mAmount:=AObj.GetFieldValueAsFloat('Amount');
    // NxScriptingLog.WriteEvent(logdebug, '2:' + FloatToStr(mAmount));
     mAmountVAT:= ((100+mVatRate)/100)*mAmount;
    // NxScriptingLog.WriteEvent(logdebug, '3:' + FloatToStr(mAmountVAT));
     if mAmountVAT<50.000 then mAmountVAT:=NxRoundByValue(mAmountVAT,ctArithmetic,1);
     if mAmountVAT>49.999 then mAmountVAT:=NxRoundByValue(mAmountVAT,ctUp,10)-1;
    // NxScriptingLog.WriteEvent(logdebug, '4:' + FloatToStr(mAmountVAT));
     mAmount:=mAmountVAT/((100+mVatRate)/100);
     //NxScriptingLog.WriteEvent(logdebug, '5:' + FloatToStr(mAmount));
     AObj.SetFieldValueAsFloat('Amount',mAmount);
  //NxScriptingLog.LeaveSection('Ceny');
end;




begin
end.