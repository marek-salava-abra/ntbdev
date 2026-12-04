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
  mSite: TBusRollSiteForm;
begin
  //if Highlight then
  //  exit;
  mGrid := TDBGrid(Sender);
  mSite := TBusRollSiteForm(mGrid.Owner);
  if Assigned(mSite.CurrentObject) then begin
   if not(NxIsEmptyOID(mSite.CurrentObject.GetFieldValueAsString('X_SCState_ID'))) then begin
    if mSite.CurrentObject.GetFieldValueAsInteger('X_SCState_ID.X_styl') = 1 then AFont.Color := clBlue;
    if mSite.CurrentObject.GetFieldValueAsInteger('X_SCState_ID.X_Styl') = 3 then begin
      AFont.Color := clRed;
      AFont.Style:=[fsStrikeOut];
    end;
    if msite.CurrentObject.GetFieldValueAsInteger('X_SCState_ID.X_Styl') = 2 then AFont.Color := clRed;
   end;
  end;

end;



begin
end.
