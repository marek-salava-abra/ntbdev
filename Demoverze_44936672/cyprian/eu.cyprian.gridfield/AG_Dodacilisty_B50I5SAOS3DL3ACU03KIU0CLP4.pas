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
      if mMG.Columns[i].FieldName = 'U_identifikator' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_identifikator', ftWideString, 0, False, 302);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_identifikator', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_identifikator';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 0, 2);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_identifikator';
      mMGCol.Caption := 'Identifikátor';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := False;
      mMGCol.Width := 100;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 2;
      mMG.AddColumn(mMGCol);
    end;
    b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'U_VYP_Number' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_VYP_Number', ftWideString, 0, False, 307);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_VYP_Number', False) do begin
        ReadOnly:= True;
        FieldName:= 'U_VYP_Number';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 0, 7);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_VYP_Number';
      mMGCol.Caption := 'Výrobní příkaz';
      mMGCol.ReadOnly := True;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := False;
      mMGCol.Width := 100;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 7;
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