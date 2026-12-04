{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if osNew in Self.State then self.SetFieldValueAsString('Description', 'Záloha obchod '+floattostr(self.GetFieldValueAsFloat('Amount'))+ ' Kč');
end;

begin
end.