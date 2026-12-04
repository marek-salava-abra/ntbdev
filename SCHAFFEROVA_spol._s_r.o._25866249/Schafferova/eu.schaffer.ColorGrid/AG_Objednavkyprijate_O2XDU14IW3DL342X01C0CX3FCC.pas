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

function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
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

procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mGrid: TDBGrid;
begin
  mGrid := TDBGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdList'));
  if Assigned(mGrid) then begin
    mGrid.OnGetCellParams := @OnGetCellParamsList;
  end;
end;

procedure OnGetCellParamsList(Sender: TObject; Field: TField; AFont: TFont; var Background: TColor; Highlight: Boolean);
var
  mGrid: TDBGrid;
  mDS: TNxCustomObjectDataSet;
  mAO: TNxCustomBusinessObject;
  mContext: TNxContext;
  mSite: TDynSiteForm;
begin
  //if Highlight then
  //  exit;
  mGrid := TDBGrid(Sender);
  mSite := TDynSiteForm(mGrid.Owner);
  if Assigned(mSite.CurrentObject) then begin
   if (mSite.CurrentObject.GetFieldValueAsBoolean('Firm_ID.X_Non_Payer')) and
      not(mSite.CurrentObject.GetFieldValueAsBoolean('Closed'))
       then
          Background:=RGBToColor(255, 224, 102);
   if (mSite.CurrentObject.GetFieldValueAsBoolean('Firm_ID.X_LongTerm_Non_Payer')) and
      not(mSite.CurrentObject.GetFieldValueAsBoolean('Closed'))
       then
          Background:=RGBToColor(255, 102, 102);
  end;

end;


begin
end.