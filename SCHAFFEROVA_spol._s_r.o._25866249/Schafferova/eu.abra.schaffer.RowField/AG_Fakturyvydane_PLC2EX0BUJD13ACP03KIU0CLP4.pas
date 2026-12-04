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
      if mMG.Columns[i].FieldName = 'DealerDiscount' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'DealerDiscount', ftFloat, 0, False, 301);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'DealerDiscount2', False) do begin
        ReadOnly:= False;
        FieldName:= 'DealerDiscount';
        FieldKind:= fkData;
      end;
      mMG.OnGetCellFontProps := @mMG_OnGetCellFontProps;
      iPreparePosition(3, 0, 12);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'DealerDiscount';
      mMGCol.Caption := 'VIP/sortiment';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 70;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 12;
      mMG.AddColumn(mMGCol);
    end;
  end;
end;
{procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMG: TMultiGrid;
  mFieldDef: TFieldDef;
  i: Integer;
  mMGCol: TNxMultiGridColumn;
begin
  mMG := TMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdRows'));
  if Assigned(mMG) then begin
    mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'DealerDiscount', ftFloat, 0, False, 30);
    with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'DealerDiscount', False) do begin
      ReadOnly:= False;
      FieldName:= 'DealerDiscount';
      FieldKind:= fkData;
    end;
    mMG.OnGetCellFontProps := @mMG_OnGetCellFontProps;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'DealerDiscount' then
        exit;
    for i:=0 to mMG.ColumnCount-1 do
      if mMG.Columns[i].FieldName = 'CalcIODocs' then begin
        mMG.Columns[i].FieldName := 'DealerDiscount';
        mMG.Columns[i].Caption := 'Dealerská sleva';
        mMG.Columns[i].ReadOnly := True;
        mMG.Columns[i].Kind := ckText;
        mMG.Columns[i].Elastic := True;
        mMG.Columns[i].SetNoReadOnlyBackup;
{        mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
        mMGCol.FieldName := 'StoreCard_ID.X_AverageSales';
        mMGCol.Caption := 'Průměrná měs.cena';
        mMGCol.ReadOnly := True;
        mMGCol.Kind := ckText;
        mMGCol.Elastic := True;
        mMGCol.Layout := mMG.Columns[i].Layout;
        mMGCol.Line := mMG.Columns[i].Line;
        mMGCol.Order := mMG.Columns[i].Order + 3;
        mMG.AddColumn(mMGCol);
      end;
  end;
end;}

procedure mMG_OnGetCellFontProps(Sender : TObject; var AActColumn: TNxMultiGridCustomColumn; var AFont : TFont);
begin
  if AActColumn.FieldName = 'DealerDiscount' then begin
    AFont.Style := [fsBold];
    AFont.Color := clBlue;
  end
  else
    AFont.Style := 0;
end;

begin
end.
.