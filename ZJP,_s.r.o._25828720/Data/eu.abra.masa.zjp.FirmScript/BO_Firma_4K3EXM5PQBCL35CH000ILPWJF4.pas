{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if osNew in self.state then begin
    if NxIsEmptyOID(self.GetFieldValueAsString('Paymenttype_ID')) then begin
      if NxIsBlank(self.GetFieldValueAsString('OrgIdentNumber')) then
       self.SetFieldValueAsString('Paymenttype_ID','00000D1000') else
       self.SetFieldValueAsString('Paymenttype_ID','3110000101')

    end;

  end;
end;

begin
end.