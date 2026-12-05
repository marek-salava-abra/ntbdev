procedure _AfterNewRec_Hook(Self: TDynSiteForm);
var
 mControl: TControl;
begin
  mControl := Self.FindChildControl('chkIncomingTransfer');
  if Assigned(mControl) then
  begin
    TCheckBox(mControl).Checked := True;
  end;
end;

begin
end.