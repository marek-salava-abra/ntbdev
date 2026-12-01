procedure _AfterNewRec_Hook(Self: TDynSiteForm);
var
  mCreateIncomingTransfer: TCheckBox;

begin
    mCreateIncomingTransfer := TCheckBox(Self.FindChildControl('chkIncomingTransfer'));
    if Assigned(mCreateIncomingTransfer) then begin
      mCreateIncomingTransfer.Checked := True;
    end;
end;

procedure _PrefillObject_Hook(Self: TDynSiteForm; AObject: TNxCustomBusinessObject);
begin
   AObject.SetFieldValueAsString('PlannedReverseDocumentDocQu_ID','2010000101');
   //AObject.SetFieldValueAsString('PlannedReverseDocumentStore_ID','');
end;

begin
end.