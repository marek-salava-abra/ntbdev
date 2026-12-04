uses 'eu.abra.masa.schafferova.CSB.lib';

{procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if (CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe) and (self.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code')='DLLCT')
   then MyValidate_Hook(Self);
end;   }

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe) and (self.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code')='DLLCT') and (osNew in self.State)
   then MyValidate_Hook(Self);
end;


{procedure _BeforeValidate_PreHook(Self: TNxCustomBusinessObject);
begin
  if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then MyValidate_Hook(Self);
end; }

begin
end.