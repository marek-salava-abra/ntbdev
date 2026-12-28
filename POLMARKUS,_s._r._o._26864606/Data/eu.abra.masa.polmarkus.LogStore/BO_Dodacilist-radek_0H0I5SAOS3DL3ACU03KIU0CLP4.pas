uses '.lib';

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe) and (self.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code')='DLCT') and (osNew in self.State)
   then MyValidate_Hook(Self);
end;

begin
end.