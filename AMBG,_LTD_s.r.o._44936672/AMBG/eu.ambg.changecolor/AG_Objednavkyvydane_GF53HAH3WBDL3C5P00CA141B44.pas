function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;

Procedure SetCellFontProps  (Sender : TObject; var AActColumn: TNxMultiGridCustomColumn; var AFont : TFont);
  begin
    AFont.Color:= RGBToColor(0,0,0);
  end;

Procedure SetBackgroundColor(Sender : TObject; AColumn: TNxMultiGridCustomColumn; const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean; var ABckColor: TColor);
Var
   mDataSetList: TDataSet;
   mDataSetRows: TDataSet;
   ColorS, mSQL1, mSQL2: String;
   Color: Integer;
   mSite: TSiteForm;
   mGrdList: TMultiGrid;
   mPriceList, mQuantityList: TStringList;
   mPrice, mQuantity:Extended;
begin
  try
   //if AColumn.Name = 'colUnitPrice3' then
//   if AColumn.Name = 'colStore_ID' then
  // begin
      mDataSetRows:= AColumn.Grid.DataSource.DataSet;
      if mDataSetRows.FieldByName('RowType').AsInteger = 3 then
      begin
        mPriceList:=TStringList.Create;
        mQuantityList:=TStringList.Create;
        mSQL1:='Select sum(quantity) from storesubcards where storecard_id=''%s'' and (store_id=''1000000101'' or store_id=''3660000101'') ';
        //mSQL2:='Select quantity from IssuedOrders2 where id=''%s'' ';
        mDataSetRows.Site.BaseObjectSpace.SQLSelect(Format(mSQL1,[mDataSetRows.FieldByName('StoreCard_ID').AsString]),mPricelist);
        //mDataSetRows.Site.BaseObjectSpace.SQLSelect(Format(mSQL2,[mDataSetRows.FieldByName('ID').AsString]),mQuantityList);
        mprice:=0;
        mQuantity:=0;
        if mPriceList.count>0 then mPrice:=StrToFloat(mPriceList.Strings[0]);
        if mQuantityList.count>0 then mQuantity:=StrToFloat(mQuantityList.Strings[0]);
        if  mprice=1 then ABckColor:=RGBToColor(255,228,181);
        if  mprice=0 then ABckColor:=RGBToColor(255,182,193);
        if mDataSetRows.FieldByName('deliveredquantity').AsFloat=mDataSetRows.FieldByName('UnitQuantity').AsFloat then ABckColor:=RGBToColor(230,255,247);
        if not(mDataSetRows.FieldByName('deliveredquantity').AsFloat=mDataSetRows.FieldByName('UnitQuantity').AsFloat)  and
          (mDataSetRows.FieldByName('deliveredquantity').AsFloat>0)  then ABckColor:=RGBToColor(153,235,255);
      end;
   ///end;
  except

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
    mGrdRows.OnGetCellFontProps:= @SetCellFontProps;
end;

begin
end.