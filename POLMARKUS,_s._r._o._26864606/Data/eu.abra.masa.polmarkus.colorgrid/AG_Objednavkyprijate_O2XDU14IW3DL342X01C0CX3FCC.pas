function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;

procedure SetBackgroundColor(Sender: TObject; AColumn: TNxMultiGridCustomColumn; const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean; var ABckColor: TColor);
const
  cStockCheckSQL =
    'SELECT CASE WHEN sc.IsProduct = ''A'' THEN ' +
    '  CASE WHEN EXISTS ( ' +
    '    SELECT 1 FROM SPMNorms n ' +
    '    WHERE n.StoreCard_ID = sc.ID AND n.Quantity > 0 ' +
    '      AND EXISTS (SELECT 1 FROM SPMNorms2 m WHERE m.Parent_ID = n.ID) ' +
    '      AND NOT EXISTS ( ' +
    '        SELECT 1 FROM SPMNorms2 m ' +
    '        LEFT JOIN StoreSubCards s ON s.StoreCard_ID = m.StoreCard_ID ' +
    '          AND s.Store_ID = %1:s ' +
    '        WHERE m.Parent_ID = n.ID ' +
    '        GROUP BY m.StoreCard_ID, s.Quantity ' +
    '        HAVING COALESCE(s.Quantity, 0) < ROUND(' +
    '          SUM(CAST(m.Quantity AS DOUBLE PRECISION) * (1 + m.WastePercentage / 100.00)) ' +
    '          * %2:s * su.UnitRate / NULLIF(n.Quantity, 0), 6) ' +
    '      ) ' +
    '  ) THEN 0 ELSE 2 END ' +
    '  WHEN COALESCE((SELECT s.Quantity FROM StoreSubCards s ' +
    '    WHERE s.StoreCard_ID = sc.ID AND s.Store_ID = %1:s), 0) < %2:s * su.UnitRate THEN 1 ' +
    '  ELSE 0 END ' +
    'FROM StoreCards sc ' +
    'JOIN StoreUnits su ON su.Parent_ID = sc.ID AND su.Code = sc.MainUnitCode ' +
    'WHERE sc.ID = %0:s';
var
  rows: TDataSet;
  storeCardID, storeID, orderUnitQuantity: String;
  stockCheck: TStringList;
begin
  rows := AColumn.Grid.DataSource.DataSet;
  if rows.FieldByName('RowType').AsInteger <> 3 then
    Exit;

  storeCardID := rows.FieldByName('StoreCard_ID').AsString;
  if NxIsEmptyOID(storeCardID) then
    Exit;

  storeID := rows.FieldByName('Store_ID').AsString;
  orderUnitQuantity := NxFloatToIBStr(rows.FieldByName('UnitQuantity').AsFloat);

  stockCheck := TStringList.Create;
  try
    rows.Site.BaseObjectSpace.SQLSelect(
      Format(cStockCheckSQL, [QuotedStr(storeCardID), QuotedStr(storeID), orderUnitQuantity]), stockCheck);
    if stockCheck.Count > 0 then
    begin
      if stockCheck.Strings[0] = '2' then
        ABckColor := RGBToColor(255, 218, 170)
      else if stockCheck.Strings[0] = '1' then
        ABckColor := RGBToColor(102, 204, 255);
    end;
  finally
    stockCheck.Free;
  end;
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var mGrdRows: TMultiGrid;
 i:Integer;
 mText:string;
begin
    mGrdRows:= TMultiGrid(NxFindChildControl(Self, 'grdRows'));
    mGrdRows.OnGetBackgroundColor:= @SetBackgroundColor;
end;

begin
end.