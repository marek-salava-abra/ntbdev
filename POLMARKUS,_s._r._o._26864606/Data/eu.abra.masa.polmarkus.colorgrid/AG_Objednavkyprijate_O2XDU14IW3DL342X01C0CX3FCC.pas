function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;

procedure SetBackgroundColor(Sender: TObject; AColumn: TNxMultiGridCustomColumn; const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean; var ABckColor: TColor);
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
  rows := AColumn.Grid.DataSource.DataSet;
  if rows.FieldByName('RowType').AsInteger <> 3 then
    Exit;

  storeCardID := rows.FieldByName('StoreCard_ID').AsString;
  if NxIsEmptyOID(storeCardID) then
    Exit;

  orderRow := TNxRowsObjectDataSet(rows).ActiveObject;
  if not Assigned(orderRow) then
    Exit;

  storeID := rows.FieldByName('Store_ID').AsString;
  orderQuantity := NxFloatToIBStr(orderRow.GetFieldValueAsFloat('Quantity'));

  stockCheck := TStringList.Create;
  try
    rows.Site.BaseObjectSpace.SQLSelect(
      Format(cStockCheckSQL, [QuotedStr(storeCardID), QuotedStr(storeID), orderQuantity,
        QuotedStr(orderRow.GetFieldValueAsString('Parent_ID'))]), stockCheck);
    if stockCheck.Count > 0 then
    begin
      if stockCheck.Strings[0] = '2' then
        ABckColor := RGBToColor(255, 128, 128)
      else if stockCheck.Strings[0] = '1' then
        ABckColor := RGBToColor(179, 240, 255);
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