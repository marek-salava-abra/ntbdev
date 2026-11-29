uses 'eu.vpo.constants.const';
{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if not(DirectoryExists(cRootPath01+'vpo\B_abra\'+self.GetFieldValueAsString('DocQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]))) then begin
  NxCreateDir(cRootPath01+'vpo\B_abra\'+self.GetFieldValueAsString('DocQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]));
  end;
end;

begin
end.