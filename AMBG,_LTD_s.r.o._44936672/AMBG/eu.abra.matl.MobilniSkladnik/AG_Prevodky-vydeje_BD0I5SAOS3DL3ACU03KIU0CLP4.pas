procedure InitSite_Hook(Self: TSiteForm);
var
  mpnIncomingTransferStore: TNxNonObjectRollMovablePanel;
  mpnFirm_ID: TNxFirmComboMovablePanel;
begin
  mpnIncomingTransferStore:=TNxNonObjectRollMovablePanel(Self.FindChildControl('mpnIncomingTransferStore'));
  if Assigned(mpnIncomingTransferStore) then begin
    mpnIncomingTransferStore.onInEditAdmit:=@EditAdmit;
  end;

  mpnFirm_ID:=TNxFirmComboMovablePanel(Self.FindChildControl('mpnFirm_ID'));
  if Assigned(mpnFirm_ID) then begin
    mpnFirm_ID.onInEditAdmit:=@EditAdmit;
  end;
end;

procedure EditAdmit(sender:TComponent);
var
  mDynSite: TDynSiteForm;
  mpnIntrastatDate: TNxDateEditMovablePanel;
  mpnViesKindHeading: TNxLabelMovablePanel;
  mpnViesKind: TNxEnumerationComboMovablePanel;
  mBO: TNxCustomBusinessObject;
begin
  mDynSite:=sender.DynSite;
  mBO:=mDynSite.CurrentObject;
  mpnIntrastatDate:=TNxDateEditMovablePanel(mDynSite.FindChildControl('mpnIntrastatDate'));
  mpnViesKindHeading:=TNxLabelMovablePanel(mDynSite.FindChildControl('mpnViesKindHeading'));
  mpnViesKind:=TNxEnumerationComboMovablePanel(mDynSite.FindChildControl('mpnViesKind'));

  if mBO.GetFieldValueAsString('TradeType') in ['3','6'] then begin
    mpnViesKindHeading.Show;
    mpnViesKind.Show;
  end
  else begin
    mpnViesKindHeading.Hide;
    mpnViesKind.Hide;
  end;

  if mBO.GetFieldValueAsInteger('TradeType') = 6 then begin
    mpnIntrastatDate.Show;
  end
  else begin
    mpnIntrastatDate.Hide;
  end;
end;

begin
end.