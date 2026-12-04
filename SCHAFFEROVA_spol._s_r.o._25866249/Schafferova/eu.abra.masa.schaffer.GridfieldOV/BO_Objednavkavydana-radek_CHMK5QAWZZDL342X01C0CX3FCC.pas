
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mOrigDate:extended;
begin
  self.GetOriginalValue_1('DeliveryDate$Date',mOrigDate);
  if (AFieldCode=self.GetFieldCode('DeliveryDate$Date')) and not(AValue.AsFloat=AOriginalValue.AsFloat) then begin
    if self.GetFieldValueAsDateTime('X_OldDeliveryDate')=0 then self.SetFieldValueAsDateTime('X_OldDeliveryDate',mOrigDate);

  end;
end;

begin
end.