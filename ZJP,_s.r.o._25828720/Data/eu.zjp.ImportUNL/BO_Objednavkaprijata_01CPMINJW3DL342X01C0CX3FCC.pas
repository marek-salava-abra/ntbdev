{
Vyvolává se bezprostředně před provedením softvalidace objektu.

procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
 if self.GetFieldValueAsString('Currency_ID.Code')='CZK' then begin
  if self.GetFieldValueAsFloat('LocalLocalAmount')=0 then self.SetFieldValueAsFloat('LocalAmount',self.GetFieldValueAsFloat('Amount'));
  if self.GetFieldValueAsFloat('LocalAmountWithoutVAT')=0 then self.SetFieldValueAsFloat('LocalAmountWithoutVAT',self.GetFieldValueAsFloat('AmountWithoutVAT'));
 end;
end;    }

begin
end.