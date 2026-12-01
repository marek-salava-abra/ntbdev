procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMG: TMultiGrid;
  mFieldDef: TFieldDef;
  i, mLayout, mLine, mOrder: Integer;
  mMGCol: TNxMultiGridColumn;
  mMGCol2: TNxMultiGridBooleanColumn;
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
  mMG := TMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdDocRowBatch'));
  if Assigned(mMG) then begin
    b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'X_FaultType_ID' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_FaultType_ID', ftWideString, 0, False, 333);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_FaultType_ID1', False) do begin
        ReadOnly:= False;
        FieldName:= 'X_FaultType_ID';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 1, 8);
      mMGColRoll:= (TNxMultiGridObjectRollColumn.Create(mMG.Owner));
      mMGColRoll.FieldName := 'X_FaultType_ID';
      mMGColRoll.Name := 'colFaultType';
      mMGColRoll.Caption := 'Nezhoda';
      mMGColRoll.ReadOnly := False;
      mMGColRoll.Kind := ckText;
      mMGColRoll.Elastic := True;
      mMGColRoll.Width := 200;
      mMGColRoll.Layout := 0;
      mMGColRoll.Line := 1;
      mMGColRoll.Order := 8;
      mMGColRoll.Kind := ckUser;
      mMGColRoll.ClassID:=Roll_PLMFaultType;
      mMGColRoll.TextField:='Name';
      mMG.AddColumn(mMGColRoll);
    end;
  end;
end;


begin
end.