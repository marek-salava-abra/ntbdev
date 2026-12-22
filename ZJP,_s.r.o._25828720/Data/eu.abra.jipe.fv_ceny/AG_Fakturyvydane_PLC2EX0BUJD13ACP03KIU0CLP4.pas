
procedure OnGetCellFontProps(Sender : TNxMultiGrid; var AActColumn: TNxMultiGridCustomColumn; var AFont : TFont);
var
  mMG: TNxMultiGrid;
  mRowDS: TNxRowsObjectDataSet;
 begin
  mMG := TNxMultiGrid(Sender);
  mRowDS := TNxRowsObjectDataSet(mMG.DataSource.DataSet);
  if not Assigned(mRowDS.ActiveObject) then
    Exit;
  if mRowDS.ActiveObject.GetFieldValueAsInteger('RowType')<> 3 then
    Exit;
  if NxIsEmptyOID(mRowDS.ActiveObject.GetFieldValueAsString('Storecard_ID')) then
    Exit;
  if (mRowDS.ActiveObject.GetFieldValueAsFloat('UnitPrice') <> mRowDS.ActiveObject.GetFieldValueAsFloat('X_UnitPrice')) then begin
      AFont.Style := [fsBold];
      AFont.Color := clBlue;
    end;
end;

{Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.}
procedure InitSite_Hook(Self: TSiteForm);
var
  mForm: TCustomForm;
  grdRows: TNxMultiGrid;
  mButton: TButton;
begin
  mForm := NxGetSiteAppForm(Self);
  grdRows := TNxMultiGrid(NxFindChildControl(mForm, 'grdRows'));
  if Assigned(grdRows) then begin
    grdRows.OnGetCellFontProps := @OnGetCellFontProps;
  end;
end;


begin
end.