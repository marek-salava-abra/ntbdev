procedure _AfterEditRec_Hook(Self: TRollSiteForm);
var
 mUser_ID:string;
begin
  mUser_ID:=NxGetActualUserID_1(TBusRollSiteForm(Self).CurrentObject);
  if not(mUser_ID in ['SUPER00000','3H00000101','3K90000101','1K20000101','9K50000101','1KK0000101','1KJ0000101']) then begin
    DisableControlWithNameOnSite(Self.GetSiteAppForm, 'mpn_X_Category');
    DisableControlWithNameOnSite(Self.GetSiteAppForm, 'mpn_X_SCActivity');
  end;
  if not(mUser_ID in ['SUPER00000','3H00000101','1K20000101']) then begin
    DisableControlWithNameOnSite(Self.GetSiteAppForm, 'mpn_X_NotForSale');
  end;
end;

procedure DisableControlWithNameOnSite(AParent: TWinControl; AName: String);
var
  mControl: TControl;
begin
  mControl := NxFindChildControl(AParent, AName);
  if Assigned(mControl) then begin
    DisableAllControlsOnControl(mControl);
  end else;
end;

procedure DisableAllControlsOnControl(AComponent: TComponent);
var
  i: Integer;
begin
  for i := AComponent.ComponentCount-1 downto 0 do begin
    DisableAllControlsOnControl(AComponent.Components(i));
  end;
  if AComponent is TControl then begin
    TControl(AComponent).Enabled := false;
  end;
end;

begin
end.