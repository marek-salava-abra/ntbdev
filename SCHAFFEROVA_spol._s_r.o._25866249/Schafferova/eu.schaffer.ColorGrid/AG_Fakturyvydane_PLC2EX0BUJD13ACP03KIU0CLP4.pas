var
  mColorDialog: TColorDialog;
  mButton: TButton;
  mPanel: TPanel;

function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;

//barva řádku
procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mGrid: TDBGrid;
begin
  mGrid := TDBGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdList'));
  if Assigned(mGrid) then begin
    mGrid.OnGetCellParams := @OnGetCellParams;
  end;
end;

procedure OnGetCellParams(Sender: TObject; Field: TField; AFont: TFont; var Background: TColor; Highlight: Boolean);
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
      (mSite.CurrentObject.GetFieldValueAsFloat('Amount')>mSite.CurrentObject.GetFieldValueAsFloat('PaidAmount'))
       then
          Background:=RGBToColor(255, 224, 102);
   if (mSite.CurrentObject.GetFieldValueAsBoolean('Firm_ID.X_LongTerm_Non_Payer')) and
      (mSite.CurrentObject.GetFieldValueAsFloat('Amount')>mSite.CurrentObject.GetFieldValueAsFloat('PaidAmount'))
       then
          Background:=RGBToColor(255, 102, 102);
  end;

end;



begin
end.
