{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (self.GetFieldValueAsString('DocQueue_ID.Code') in ['OVOB','OVSM']) and NxIsEmptyOID(self.GetFieldValueAsString('X_MasterBusOrder_ID')) then begin
     self.AddValidateError(self.GetFieldCode('X_MasterBusOrder_ID'), 'Není vyplněná nádřízená zakázka.');
     AResult:=False;
  end;
end;

begin
end.