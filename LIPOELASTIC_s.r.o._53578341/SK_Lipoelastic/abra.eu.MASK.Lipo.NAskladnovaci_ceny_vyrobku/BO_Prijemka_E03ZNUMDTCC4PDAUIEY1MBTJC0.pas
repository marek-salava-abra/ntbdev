{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID')) then self.setFieldValueAsString('Firm_ID','17V3000101') ;
  if self.GetFieldValueAsString('DocQueue_ID.code')='SPVM' then begin
       if (osNew in self.State) and (CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe) then begin
                     self.SetFieldValueAsDateTime('DocDate$Date', Now) ;
                     self.setFieldValueAsString('Description', self.GetFieldValueAsString('X_ExternalDocument') +' - ' + self.GetFieldValueAsString('Description')) ;
       end;
  end;

end;

begin
end.