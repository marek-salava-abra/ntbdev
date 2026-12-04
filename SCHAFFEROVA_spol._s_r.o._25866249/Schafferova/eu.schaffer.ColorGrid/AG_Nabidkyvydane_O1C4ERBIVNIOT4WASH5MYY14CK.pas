procedure OnGetCellFontProps(Sender: TObject; var AActColumn: TNxMultiGridCustomColumn; var AFont: TFont);
var
  mMG: TMultiGrid;
  mRowDS: TNxRowsObjectDataSet;
begin
  mMG := TMultiGrid(Sender);
  mRowDS := TNxRowsObjectDataSet(mMG.DataSource.DataSet);
  if not Assigned(mRowDS.ActiveObject) then
    Exit;
  if mRowDS.CurrentObject.GetFieldValueAsInteger('RowType')=3 then begin
      if not NxIsEmptyOID(mRowDS.CurrentObject.GetFieldValueAsString('StoreCard_ID.X_SCState_ID')) then  begin
          if mRowDS.CurrentObject.GetFieldValueAsInteger('StoreCard_ID.X_SCState_ID.X_Styl')=1 then AFont.Color:=clBlue;
          if mRowDS.CurrentObject.GetFieldValueAsInteger('StoreCard_ID.X_SCState_ID.X_Styl')=2 then AFont.Color:=clRed;
          if mRowDS.CurrentObject.GetFieldValueAsInteger('StoreCard_ID.X_SCState_ID.X_Styl')=3 then begin
            AFont.Color:=clRed;
            AFont.Style:=[fsStrikeOut];
          end;
       end;
  end;
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
 mMG: TMultiGrid;
begin
    mMG := TMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdRows'));
    mMG.OnGetCellFontProps := @OnGetCellFontProps;
end;

begin
end.