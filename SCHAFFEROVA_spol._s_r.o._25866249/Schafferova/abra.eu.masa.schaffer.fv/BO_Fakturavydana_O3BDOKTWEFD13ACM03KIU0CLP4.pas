

{
Vyvolává se bezprostředně před provedením softvalidace objektu.
}
procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
  if not(self.GetFieldValueAsDateTime('DocDate$Date')=self.GetFieldValueAsDateTime('VatDate$Date')) then self.SetFieldValueAsDateTime('VatDate$Date',self.GetFieldValueAsDateTime('DocDate$Date'));
end;

begin
end.