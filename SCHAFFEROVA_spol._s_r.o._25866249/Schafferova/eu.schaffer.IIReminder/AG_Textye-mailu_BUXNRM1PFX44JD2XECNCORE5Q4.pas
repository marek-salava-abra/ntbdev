procedure _CanEdit_Hook(Self: TRollSiteForm; var ACanEdit: Boolean);
begin
  if not(NxGetActualUserID(self.BaseObjectSpace)='SUPER00000') then begin
    if TBusRollSiteForm(Self).CurrentObject.oid in ['5EC4000101','4EC4000101','6EC4000101','7EC4000101'] then begin
      ACanEdit:=False;
      NxShowSimpleMessage('Nelze editovat bez uživatele SUPERVISOR, nutno poté otestovat skripty pro odeslání emailů typu hromadné oznámení.',Self);
    end;
  end;
end;

begin
end.