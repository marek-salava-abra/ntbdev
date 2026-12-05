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
      if mMG.Columns[i].FieldName = 'U_poznamka' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_poznamka', ftWideString, 0, False, 003);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_poznamka2', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_poznamka';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 0, 3);
      mMGColJednotka:= TNxMultiGridColumn.Create(mMG.Owner);
      mMGColJednotka.FieldName := 'U_poznamka';
      mMGColJednotka.Caption := 'Poznámka';
      mMGColJednotka.ReadOnly := False;
      mMGColJednotka.Kind := ckText;
      mMGColJednotka.Elastic := False;
      mMGColJednotka.Width := 170;
      mMGColJednotka.Layout := 0;
      mMGColJednotka.Line := 0;
      mMGColJednotka.Order := 3;
      mMG.AddColumn(mMGColJednotka);
    end;
  end;
end;

begin
end.