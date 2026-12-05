uses 'MATL_functions.fcs';

const
  cNAuthState = 'FIRMDEF000';

function HasUnauthorizedFirm(ASite: TDynSiteForm): Boolean;
var
  mOrderIDs: TStringList;
  mOrderID: String;
begin
  Result := False;
  if not Assigned(ASite.ActiveDataSet) then Exit;
  if ASite.ActiveDataSet.IsEmpty then Exit;

  mOrderIDs := TStringList.Create;
  try
    if Assigned(ASite.List) then
      ASite.List.GetSelectedId(mOrderIDs);

    if mOrderIDs.Count = 0 then begin
      mOrderID := ASite.ActiveDataSet.FieldByName('ID').AsString;
      if NxIsEmptyOID(mOrderID) then Exit;
      mOrderIDs.Add(mOrderID);
    end;

    Result := ASite.BaseObjectSpace.SQLSelectFirstAsInteger(
      'select count(ro.id) from receivedorders ro join firms fi ' +
      'on ro.firm_id = fi.id ' +
      'where ro.id in (' + ListToSQLIn(mOrderIDs) + ') and fi.pmstate_id = ' +
      QuotedStr(cNAuthState), 0) > 0;
  finally
    mOrderIDs.Free;
  end;
end;

procedure UpdateDocumentActions(ASite: TDynSiteForm);
var
  mActions: TActionList;
  mAction: TBasicAction;
  mShowActions: Boolean;
  i: Integer;
begin
  mActions := ASite.GetMainActionList;
  if not Assigned(mActions) then Exit;

  mShowActions := not HasUnauthorizedFirm(ASite);
  for i := 0 to mActions.ActionCount - 1 do begin
    mAction := mActions.Actions[i];
    if AnsiLowerCase(mAction.Name) in ['actcreatebyselected', 'actbods', 'actouttransf'] then
      mAction.Visible := mShowActions;
  end;
end;

procedure AfterSiteOpen_Hook(Self: TSiteForm);
begin
  if Self is TDynSiteForm then
    UpdateDocumentActions(TDynSiteForm(Self));
end;

procedure _MainDatasetAfterScroll_Hook(Self: TDynSiteForm);
begin
  UpdateDocumentActions(Self);
end;

procedure _AfterListSelectionChange_Hook(Self: TDynSiteForm);
begin
  UpdateDocumentActions(Self);
end;

begin
end.
