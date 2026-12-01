{
Umožňuje ovplyvniť validáciu.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if osNew in self.state then begin
    self.SetFieldValueAsString('X_ExternalDocument','');
    AResult:=True;
  end;
end;

begin
end.