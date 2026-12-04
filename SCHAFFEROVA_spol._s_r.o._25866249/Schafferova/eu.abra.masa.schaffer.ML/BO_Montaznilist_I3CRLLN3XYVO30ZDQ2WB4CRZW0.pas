{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  self.SetFieldValueAsString('X_provozovatel_ID',self.GetFieldValueAsString('ServiceDocument_ID.ServicedObject_ID.Firm_ID'));
  self.SetFieldValueAsString('X_ServicedObject_ID',self.GetFieldValueAsString('ServiceDocument_ID.ServicedObject_ID'));
end;

begin
end.