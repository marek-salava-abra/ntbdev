{
Vyvolává se po změně každé položky. A to vždy.
}
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode=self.GetFieldCode('DocQueue_ID') then begin
     if (self.GetFieldValueAsString('DocQueue_ID.Code')='OPS') or (self.GetFieldValueAsString('DocQueue_ID.Code')='OPST') then
     self.SetFieldValueAsString('BankAccount_ID','2000000102')
      else
     self.SetFieldValueAsString('BankAccount_ID','1000000102');

  end;
end;

begin
end.