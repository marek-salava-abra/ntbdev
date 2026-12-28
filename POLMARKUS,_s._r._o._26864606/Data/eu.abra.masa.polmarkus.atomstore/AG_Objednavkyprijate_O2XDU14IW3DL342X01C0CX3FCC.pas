function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;

procedure My_OnGetBackgroundColor(Sender : TObject; AColumn: TNxMultiGridCustomColumn; const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean; var ABckColor: TColor);
var
   mFieldData: String;
   mDataSetRows: TDataSet;
   mCount:integer;
   mQuantity, mOtherQuantity, mOrderedQuantity:extended;
   mRowBO:TNxCustomBusinessObject;
   mIO_ID:string;
begin
   mDataSetRows:= AColumn.Grid.DataSource.DataSet;
   mRowBO:=TNxRowsObjectDataSet(mDataSetRows).ActiveObject;

     if (mDataSetRows.FieldByName('RowType').AsInteger = 3) and not(NxIsEmptyOID(mDataSetRows.FieldByName('StoreCard_ID').AsString))
      and not(NxIsEmptyOID(mDataSetRows.FieldByName('Store_ID').AsString)) then begin
      if (mRowBO.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code') in ['OPE']) then begin
        if mRowBO.GetFieldValueAsFloat('X_WZ_Quantity')>0 then begin
          if mRowBO.GetFieldValueAsFloat('X_WZ_Quantity')<mRowBO.GetFieldValueAsFloat('Quantity') then ABckColor:=RGBToColor(255,204,128)
           else ABckColor:=RGBToColor(173,235,173);
        end;
     end;

   end;
end;




{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
   grdRows: TMultiGrid;
   mFieldDef: TFieldDef;
   mField: TFIeld;
   mDataSet: TDataSet;
   mCol: TNxMultiGridColumn;
   i: Integer;
begin
   grdRows:= TMultiGrid(Self.FindChildControl('grdRows'));
   if Assigned(grdRows) then
   begin
     if not(TDynSiteForm(self).Edit) then
      grdRows.OnGetBackgroundColor:= @My_OnGetBackgroundColor;
   end;
end;

begin
end.