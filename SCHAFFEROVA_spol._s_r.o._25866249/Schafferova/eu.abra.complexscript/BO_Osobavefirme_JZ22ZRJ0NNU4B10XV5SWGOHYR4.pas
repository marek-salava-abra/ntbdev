{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mAddressBO:TNxCustomBusinessObject;
 mAddMoniker:TNxBusinessMoniker;
begin
  if AFieldCode=self.GetFieldCode('U_tmp') then begin
      showmessage(self.OID);
      mAddMoniker:=self.GetMonikerForFieldCode(self.GetFieldCode('Address_ID'));
      ShowMessage(mAddMoniker.OID);
      mAddressBO:=self.ObjectSpace.CreateObject('4C3EXM5PQBCL35CH000ILPWJF4');
      mAddressBO.load(mAddMoniker.OID,nil);
      mAddressBO.SetFieldValueAsString('Street','Ulice');
      
  end;
end;

begin
end.