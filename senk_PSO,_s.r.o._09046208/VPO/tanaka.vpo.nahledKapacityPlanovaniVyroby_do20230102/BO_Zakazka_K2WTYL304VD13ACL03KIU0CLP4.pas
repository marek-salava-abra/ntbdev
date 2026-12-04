uses
  'tanaka.vpo.nahledKapacityPlanovaniVyroby.common';

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  loPlan: TNxCustomBusinessObject;
begin
  if AValue.AsString = AOriginalValue.AsString then exit;
  
  if AnsiLowerCase(AValue.Name) in ['x_plan_id', 'x_planatyp_id'] then
  begin
    if NxIsEmptyOID(AValue.AsString) then
    begin
      Self.SetFieldValueAsDateTime('X_PredpoklDatumNaskladneni', 0);
      exit;
    end;
    
    loPlan := Self.GetMonikerForFieldCode(AFieldCode).BusinessObject;
    if not Assigned(loPlan) then
    begin
      Self.SetFieldValueAsDateTime('X_PredpoklDatumNaskladneni', 0);
      exit;
    end;
    
    Self.SetFieldValueAsDateTime('X_PredpoklDatumNaskladneni',
      getStoreDelaySubDate(
        Self.ObjectSpace, Self.GetFieldValueAsString('Code'),
        loPlan.GetFieldValueAsDateTime('X_datefrom'), AnsiLowerCase(AValue.Name) <> 'x_plan_id',
        Self.GetFieldValueAsBoolean('X_express')
      )
    );
  end;
end;

begin
end.