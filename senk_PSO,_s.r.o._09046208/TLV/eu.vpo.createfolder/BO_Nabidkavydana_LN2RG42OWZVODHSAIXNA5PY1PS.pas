{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if not(DirectoryExists('\\dom.vpo.local\vpo\B_abra\'+self.GetFieldValueAsString('DocQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]))) then begin
  NxCreateDir('\\dom.vpo.local\vpo\B_abra\'+self.GetFieldValueAsString('DocQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]));
  end;
end;

begin
end.