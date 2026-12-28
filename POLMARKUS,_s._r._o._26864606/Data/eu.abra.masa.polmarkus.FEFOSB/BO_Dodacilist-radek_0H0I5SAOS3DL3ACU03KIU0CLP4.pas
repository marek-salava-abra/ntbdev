uses 'eu.abra.masa.polmarkus.FEFOSB.lib';

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  {if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then} MyValidate_Hook(Self);
end;




begin
end.