

procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMG: TMultiGrid;
  mFieldDef: TFieldDef;
  i, mLayout, mLine, mOrder: Integer;
  mMGCol: TNxMultiGridBooleanColumn;
  b: Boolean;

  procedure iPreparePosition(ALayout, ALine, ARequestPosition: Integer);
  var
    ii: Integer;
  begin
    for ii:=mMG.ColumnCount-1 downto 0 do
      if (mMG.Columns[ii].Layout = ALayout) and (mMG.Columns[ii].Line = ALine) and
        (mMG.Columns[ii].Order >= ARequestPosition) then
        mMG.Columns[ii].Order := mMG.Columns[ii].Order + 1;
  end;

begin
  mMG := TMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdAssortmentDiscounts'));
  if Assigned(mMG) then begin
    b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'X_publikovat' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_publikovat', ftBoolean, 0, False, 006);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_publikovat', False) do begin
        ReadOnly:= False;
        FieldName:= 'X_publikovat';
        FieldKind:= fkData;
      end;
      iPreparePosition(1, 0, 6);
      mMGCol := TNxMultiGridBooleanColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'X_publikovat';
      mMGCol.Caption := 'Publikovat';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckCombo;
      mMGCol.Elastic := True;
      mMGCol.Width := 100;
      mMGCol.Layout := 0;
      mMGCol.Line := 0;
      mMGCol.Order := 6;
      mMG.AddColumn(mMGCol);
    end;



  end;
end;

function FindColumnByFieldName(ASiteForm: TSiteForm; AFieldName: String): TNxMultiGridColumn;
var
  mMG: TMultiGrid;
  i: Integer;
begin
  Result := nil;
  mMG := TMultiGrid(NxFindChildControl(ASiteForm.GetSiteAppForm, 'grdRows'));
  if Assigned(mMG) then
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = AFieldName then
        Result := TNxMultiGridColumn(mMG.Columns[i]);
end;



begin
end.
