uses
  'REST_SkladTerm.U_Func',
  'REST_SkladTerm.U_Translation';

{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
var
  mNumber: Integer;
begin
  mNumber := Self.ObjectSpace.SQLSelectFirstAsInteger(GetNextFromSequenceString('REST_PackageSequence'));

  if mNumber = 0 then
    RaiseException(getString('error_cannot_get_package_number'));

  Self.SetFieldValueAsString('Code', Format('%.10d', [mNumber]));
  Self.SetFieldValueAsString('Name', Self.GetFieldValueAsString('Code'));
end;

begin
end.