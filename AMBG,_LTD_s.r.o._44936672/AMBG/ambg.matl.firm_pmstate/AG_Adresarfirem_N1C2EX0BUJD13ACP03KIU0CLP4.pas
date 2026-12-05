// Druh skriptu: Agenda; agenda: Adresar firem.
// Standardni dialog provadi i ulozeni zmeny procesniho stavu.

procedure ChangeFirmPMStateExecute(Sender: TObject);
var
  mSite: TBusRollSiteForm;
  mFirm: TNxCustomBusinessObject;
  mChanged: Boolean;
begin
  mSite := TComponent(Sender).BusRollSite;
  if mSite.Edit then
    RaiseException('Nejprve dokončete editaci firmy.');
  if not mSite.DataSet.Active then Exit;
  if mSite.DataSet.IsEmpty then Exit;

  mChanged := False;
  mFirm := mSite.CurrentObject;
  try
    if not Assigned(mFirm) then Exit;
    if NxIsEmptyOID(mFirm.OID) then Exit;

    // Predava se pouze ID aktualni firmy, nikoli oznacene firmy v seznamu.
    mChanged := NxPMChangeStateDialog(mSite.SiteContext,
      mSite.GetSiteAppForm, mFirm.CLSID, mFirm.OID);
  finally
    mFirm.Free;
  end;

  if mChanged then
    mSite.RefreshData;
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name := 'actAMBGChangeFirmPMState';
  mAction.Caption := '# Autorizovat #';
  mAction.Hint := 'Otevře dialog změny procesního stavu aktuální firmy';
  mAction.Category := 'tabDetail';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.OnExecute := @ChangeFirmPMStateExecute;
end;

begin
end.
