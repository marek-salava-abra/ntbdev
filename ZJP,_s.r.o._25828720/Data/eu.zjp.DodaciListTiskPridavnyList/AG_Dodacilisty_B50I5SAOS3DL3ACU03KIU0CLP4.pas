procedure InitSite_Hook(Self: TSiteForm);
var
  mAct0: TBasicAction;
begin
  mAct0 := Self.GetNewAction;
  mAct0.Name := 'actTiskDLH';
  mAct0.Caption := 'Tisk DLH';
  mAct0.Hint := 'Provede tisk DL s titulní stranou a DL vybraných dokladů';
  mAct0.Category := 'tabList';
  mAct0.OnExecute := @procTiskTitulList;
end;

procedure procTiskTitulList(Sender: Tcomponent);
var
  mSite: TSiteForm;
  mIDs: TStringList;
  i: integer;
begin
  mSite:=TComponent(Sender).DynSite;

  if (Assigned(mSite)) and (mSite is TDynSiteForm) then
  begin
    try
      mIDs:=TStringList.Create;
      TDynSiteForm(mSite).List.GetSelectedId(mIDs);
      //potvrzení u velké množství tisků
      if (mIDs.count > 5) and (NxMessageBox('','Skutečně tisknout ' + IntToStr(mIDs.count) + ' záznamů ?',mdConfirm, mdbYesNo,mrYes,nil,true,nil) = mrNo) then begin
        mIDs.Free;
        exit;
      end;
      if mIDs.Count > 0 then begin
        //dialog náhledu
        NxPrintByIDs(mSite.SiteContext, mIDs, '05DOXDMCSZDL3FUD00C5OG4NF4', 'F4D3000101', rtoPreview, pekARP, '', '');
        NxPrintByIDs(mSite.SiteContext, mIDs, '05DOXDMCSZDL3FUD00C5OG4NF4', '7433000101', rtoPreview, pekARP, '', '');
        //přímo na tiskárnu s počtem kopií
        ///NxPrintByIDs(mSite.SiteContext, mIDs, '05DOXDMCSZDL3FUD00C5OG4NF4', '4000000001', rtoPrint, pekARP, 'JIE TA 2500ci KX', '',2);
      end;
    finally
      mIDs.Free;
    end;
  end;
end;

begin
end.