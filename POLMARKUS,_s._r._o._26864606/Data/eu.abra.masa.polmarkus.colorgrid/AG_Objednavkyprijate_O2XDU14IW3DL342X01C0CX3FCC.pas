function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;

function GetStockStatus(AColumn: TNxMultiGridCustomColumn): String;
const
  cStockCheckSQL =
    'SELECT CASE WHEN sc.X_SCActivity = 1 THEN 2 ' +
    '  WHEN COALESCE(stock.Quantity, 0) - COALESCE(stock.BookedQuantity, 0) < %2:s THEN 1 ' +
    '  ELSE 0 END ' +
    'FROM StoreCards sc ' +
    'LEFT JOIN StoreSubCards stock ON stock.StoreCard_ID = sc.ID AND stock.Store_ID = %1:s ' +
    'WHERE sc.ID = %0:s ' +
    '  AND NOT EXISTS (SELECT 1 FROM ReceivedOrders ro WHERE ro.ID = %3:s AND ro.Closed = ''A'')';
var
  rows: TDataSet;
  orderRow: TNxCustomBusinessObject;
  storeCardID, storeID, orderQuantity: String;
  stockCheck: TStringList;
begin
  Result := '';
  if not Assigned(AColumn) then
    Exit;

  rows := AColumn.Grid.DataSource.DataSet;
  if rows.FieldByName('RowType').AsInteger <> 3 then
    Exit;

  storeCardID := rows.FieldByName('StoreCard_ID').AsString;
  if NxIsEmptyOID(storeCardID) then
    Exit;

  orderRow := TNxRowsObjectDataSet(rows).ActiveObject;
  if not Assigned(orderRow) then
    Exit;

  if orderRow.GetFieldValueAsString('Parent_ID.DocQueue_ID') <> '3200000101' then
    Exit;

  storeID := rows.FieldByName('Store_ID').AsString;
  orderQuantity := NxFloatToIBStr(orderRow.GetFieldValueAsFloat('Quantity'));

  stockCheck := TStringList.Create;
  try
    rows.Site.BaseObjectSpace.SQLSelect(
      Format(cStockCheckSQL, [QuotedStr(storeCardID), QuotedStr(storeID), orderQuantity,
        QuotedStr(orderRow.GetFieldValueAsString('Parent_ID'))]), stockCheck);
    if stockCheck.Count > 0 then
      Result := stockCheck.Strings[0];
  finally
    stockCheck.Free;
  end;
end;

procedure SetBackgroundColor(Sender: TObject; AColumn: TNxMultiGridCustomColumn; const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean; var ABckColor: TColor);
var
  stockStatus: String;
begin
  stockStatus := GetStockStatus(AColumn);
  if stockStatus = '2' then
    ABckColor := RGBToColor(255, 128, 128)
  else if stockStatus = '1' then
    ABckColor := RGBToColor(179, 240, 255);
end;

procedure SetCellFontProps(Sender: TObject; var AActColumn: TNxMultiGridCustomColumn; var AFont: TFont);
begin
  if GetStockStatus(AActColumn) = '1' then
    AFont.Color := RGBToColor(0, 0, 0);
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
    mGrdRows.OnGetCellFontProps:= @SetCellFontProps;
end;

begin
end.
