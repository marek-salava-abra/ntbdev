uses
  '_Books_803.uScFunc';

var
  gOnChangeRunning: Boolean;

procedure InitSelf_PostHook2(Self: TSiteForm);
var
  mMG: TNxMultiGrid;
  mFieldDef: TFieldDef;
  mField, mFieldQuantity: TField;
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

  procedure iPreparePositionAfterField(ALayout, ALine: Integer; AField: String);
  var
    ii: Integer;
    mmOrder: Integer;
  begin
    mmOrder := -1;
    for ii:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[ii].FieldName = AField then
        mmOrder := mMG.Columns[ii].Order;
    if mmOrder = -1 then
      exit;
    for ii:=mMG.ColumnCount-1 downto 0 do
      if (mMG.Columns[ii].Layout = ALayout) and (mMG.Columns[ii].Line = ALine) and
        (mMG.Columns[ii].Order >= mmOrder) then
        mMG.Columns[ii].Order := mMG.Columns[ii].Order + 1;
  end;

begin
  gOnChangeRunning := False;
  mMG := TNxMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdRows'));
  if Assigned(mMG) then begin
    b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'FAKE_Quantity2' then
        b := False;
    if b then begin
      mFieldQuantity := mMG.DataSource.DataSet.Fields.FieldByName('UnitQuantity');
      mFieldQuantity.OnChange := @FieldQuantity_OnChange;
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'FAKE_Quantity2', ftFloat, 0, False, 301);
      mFieldDef.Precision := 3;
      mField := mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'FAKE_Quantity2', False);
      with mField do begin
        ReadOnly := False;
        FieldName := 'FAKE_Quantity2';
        FieldKind := fkData;
        OnChange := @FieldFakeQuantity_OnChange;
      end;
      SetPropValue(mField, 'DisplayFormat', '0.000');
      iPreparePositionAfterField(3, 0, 'Quantity');
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'FAKE_Quantity2';
      mMGCol.Caption := 'Krabice';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 50;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 4;
      mMG.AddColumn(mMGCol);
    end;
    mMG.OnKeyDown := @mMG_OnKeyDown;
    mMG.OnGetColumnReadOnly := @mMG_OnGetColumnReadOnly;
  end;
end;

function FindColumnByFieldName(ASiteForm: TSiteForm; AFieldName: String): TNxMultiGridColumn;
var
  mMG: TNxMultiGrid;
  i: Integer;
begin
  Result := nil;
  mMG := TNxMultiGrid(NxFindChildControl(ASiteForm.GetSiteAppForm, 'grdRows'));
  if Assigned(mMG) then
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = AFieldName then
        Result := TNxMultiGridColumn(mMG.Columns[i]);
end;
{
function FindColumnByFieldName2(AMG: TNxMultiGrid; AFieldName: String): TNxMultiGridColumn;
var
  i: Integer;
begin
  Result := nil;
  if Assigned(AMG) then
    for i:=AMG.ColumnCount-1 downto 0 do
      if AMG.Columns[i].FieldName = AFieldName then
        Result := TNxMultiGridColumn(AMG.Columns[i]);
end;
 }
function FindColumnByFieldName2(AMG: TNxMultiGrid; ALayout: Integer; AFieldName: String): TNxMultiGridColumn;
var
  i: Integer;
begin
  Result := nil;
  if Assigned(AMG) then
    for i:=AMG.ColumnCount-1 downto 0 do
      if (AMG.Columns[i].FieldName = AFieldName) and (AMG.Columns[i].Layout = ALayout) then
        Result := TNxMultiGridColumn(AMG.Columns[i]);
end;

function FindColumnByFieldName3(AMG: TNxMultiGrid; AFieldName: String; ALayout: Integer): TNxMultiGridColumn;
var
  i: Integer;
begin
  Result := nil;
  if Assigned(AMG) then
    for i:=AMG.ColumnCount-1 downto 0 do
      if (AMG.Columns[i].FieldName = AFieldName) and (AMG.Columns[i].Layout = ALayout) then
        Result := TNxMultiGridColumn(AMG.Columns[i]);
end;

procedure _FieldQuantity_OnChange(Sender: TField; AWhatField: String);
var
  mField: TField;
  mDS: TNxObjectDataSet;
  mO, mOUnit, mOSC: TNxCustomBusinessObject;
  mCollUnits: TNxCustomBusinessMonikerCollection;
  mBalRate: Extended;
  i: Integer;
begin
  if gOnChangeRunning then
    Exit;
  gOnChangeRunning := True;
  try
    mDS := TNxObjectDataSet(Sender.DataSet);
    mO := mDS.CurrentObject;
    if not Assigned(mO) then
      Exit;
    if NxIsEmptyOID(mO.GetFieldValueAsString('StoreCard_ID')) then
      Exit;
    mOSC := mO.GetMonikerForFieldCode(mO.GetFieldCode('StoreCard_ID')).BusinessObject;
    if not Assigned(mOSC) then
      Exit;
    mCollUnits := mOSC.GetCollectionMonikerForFieldCode(mOSC.GetFieldCode('StoreUnits'));
    mBalRate := 1;
    for i:=0 to mCollUnits.Count-1 do begin
      mOUnit := mCollUnits.BusinessObject(i);
      if UpperCase(mOUnit.GetFieldValueAsString('Code')) = 'VKR' then
        mBalRate := mOUnit.GetFieldValueAsFloat('UnitRate');
    end;
    mField := mDS.Fields.FieldByName(AWhatField);
    if AWhatField = 'FAKE_Quantity2' then
      mField.Value := Sender.Value / mBalRate
    else
      mField.Value := Sender.Value * mBalRate;
  finally
    gOnChangeRunning := False;
  end;
end;

procedure FieldQuantity_OnChange(Sender: TField);
begin
  _FieldQuantity_OnChange(Sender, 'FAKE_Quantity2');
end;

procedure FieldFakeQuantity_OnChange(Sender: TField);
begin
  _FieldQuantity_OnChange(Sender, 'UnitQuantity');
end;

procedure mMG_OnKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  mSite: TSiteForm;
  mMG: TNxMultiGrid;
  mCol1, mCol2, mCol3: TNxMultiGridColumn;
  mO: TNxCustomBusinessObject;
begin
  EXIT;
  mSite := NxFindSiteForm(TComponent(Sender));
  if not Assigned(mSite) then
    exit;
  mCol1 := FindColumnByFieldName(mSite, 'X_Length');
  mCol2 := FindColumnByFieldName(mSite, 'X_PCQuantity');
  mCol3 := FindColumnByFieldName(mSite, 'UnitQuantity');
  if Assigned(mCol1) and Assigned(mCol2) and Assigned(mCol3) then begin
    mMG := TNxMultiGrid(NxFindChildControl(mSite.GetSiteAppForm, 'grdRows'));
    mO := GetActiveRow(TComponent(mMG));
    if Assigned(mO) then begin
      mCol3.ReadOnly := mO.GetFieldValueAsFloat('X_Length') > 0;
      mCol2.ReadOnly := mO.GetFieldValueAsFloat('X_Length') = 0;
    end;
  end;
end;

procedure mMG_OnGetColumnReadOnly(Sender: TNxMultiGridCustomColumn; var AReadOnly: Boolean);
var
  mCol_QUnit: TNxMultiGridLookupColumn;
  mO: TNxCustomBusinessObject;
begin
  if Sender.FieldName = 'FAKE_Quantity2' then begin
    mO := GetActiveRow(TComponent(Sender.Grid));
    mCol_QUnit := TNxMultiGridLookupColumn(FindColumnByFieldName3(Sender.Grid, 'QUnit', 3));
    try
      if Assigned(mCol_QUnit) then
        AReadOnly := Pos('VKR', UpperCase(mCol_QUnit.Values.Text)) = 0;
    except
    end;
  end;
end;

begin
end.
