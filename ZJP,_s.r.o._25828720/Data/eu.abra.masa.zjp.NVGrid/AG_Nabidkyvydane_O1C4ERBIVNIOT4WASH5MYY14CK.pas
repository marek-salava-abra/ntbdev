

procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMG: TMultiGrid;
  mFieldDef: TFieldDef;
  i, mLayout, mLine, mOrder: Integer;
  mMGCol: TNxMultiGridColumn;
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
  mMG := TMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdRows'));
  if Assigned(mMG) then begin
    b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'U_material' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_material', ftWideString, 0, False, 304);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_material', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_material';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 1, 24);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_material';
      mMGCol.Caption := 'Norma';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 100;
      mMGCol.Layout := 3;
      mMGCol.Line := 1;
      mMGCol.Order := 24;
      mMG.AddColumn(mMGCol);
    end;



      b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'U_tloustka' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_tloustka', ftFloat, 0, False, 305);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_tloustka', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_tloustka';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 1, 25);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_tloustka';
      mMGCol.Caption := 'Tloušťka';
      mMGCol.ReadOnly := False;
      //mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 80;
      mMGCol.Layout := 3;
      mMGCol.Line := 1;
      mMGCol.Order := 25;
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

function FindColumnByFieldName2(AMG: TMultiGrid; AFieldName: String): TNxMultiGridColumn;
var
  i: Integer;
begin
  Result := nil;
  if Assigned(AMG) then
    for i:=AMG.ColumnCount-1 downto 0 do
      if AMG.Columns[i].FieldName = AFieldName then
        Result := TNxMultiGridColumn(AMG.Columns[i]);
end;



begin
end.
