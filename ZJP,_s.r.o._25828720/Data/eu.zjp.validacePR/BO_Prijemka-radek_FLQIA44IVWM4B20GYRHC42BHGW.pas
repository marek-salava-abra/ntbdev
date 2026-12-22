{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if NxIsEmptyOID(self.GetFieldValueAsString('ProvideRow_ID')) and (self.GetFieldValueAsInteger('StoreCard_ID.Category')<3) then begin
     self.AddValidateError(self.GetFieldCode('StoreCard_ID'),'Tato položka nepochází z objednávky vydané');
     AResult:=False;

  end;
end;

begin
end.