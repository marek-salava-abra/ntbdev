procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMG: TMultiGrid;
  mFieldDef: TFieldDef;
  i, mLayout, mLine, mOrder: Integer;
  mMGCol, mMGColJednotka: TNxMultiGridColumn;
  mMGColRoll: TNxMultiGridObjectRollColumn;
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
      if mMG.Columns[i].FieldName = 'X_price' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_price', ftFloat, 0, False, 001);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_price', False) do begin
        ReadOnly:= False;
        FieldName:= 'X_price';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 0, 12);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'X_price';
      mMGCol.Caption := 'DealerCena';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 70;
      mMGCol.Layout := 0;
      mMGCol.Line := 0;
      mMGCol.Order := 12;
      mMG.AddColumn(mMGCol);
    end;
  end;
  if Assigned(mMG) then begin
    b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'X_price2' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_price2', ftFloat, 0, False, 001);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_price2', False) do begin
        ReadOnly:= False;
        FieldName:= 'X_price2';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 0, 12);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'X_price2';
      mMGCol.Caption := 'Prod. cena';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 70;
      mMGCol.Layout := 0;
      mMGCol.Line := 0;
      mMGCol.Order := 11;
      mMG.AddColumn(mMGCol);
    end;
  end;
  if Assigned(mMG) then begin
    b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'U_poznamka' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_poznamka', ftWideString, 0, False, 006);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_poznamka2', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_poznamka';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 0, 6);
      mMGColJednotka:= TNxMultiGridColumn.Create(mMG.Owner);
      mMGColJednotka.FieldName := 'U_poznamka';
      mMGColJednotka.Caption := 'Poznámka';
      mMGColJednotka.ReadOnly := False;
      mMGColJednotka.Kind := ckText;
      mMGColJednotka.Elastic := False;
      mMGColJednotka.Width := 170;
      mMGColJednotka.Layout := 0;
      mMGColJednotka.Line := 0;
      mMGColJednotka.Order := 6;
      mMG.AddColumn(mMGColJednotka);
    end;
  end;
end;

begin
end.