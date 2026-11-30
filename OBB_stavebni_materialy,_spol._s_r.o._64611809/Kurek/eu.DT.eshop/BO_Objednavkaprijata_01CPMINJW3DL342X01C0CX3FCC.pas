uses 'eu.dt.eshop.fce';

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if self.GetFieldValueAsBoolean('X_Paid') and NxIsBlank(self.GetFieldValueAsString('X_PinToPickUp')) then begin
      Self.SetFieldValueAsString('X_PinToPickUp', GenerateNum(4))
  end;
end;

begin
end.