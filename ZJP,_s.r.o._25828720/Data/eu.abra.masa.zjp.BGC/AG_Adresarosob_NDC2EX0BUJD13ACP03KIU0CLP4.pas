var
  mColorDialog: TColorDialog;
  mButton: TButton;
  mPanel: TPanel;

function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;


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

    if mSite.CurrentObject.GetFieldValueAsBoolean('IsEmployee') then begin
      //NxShowSimpleMessage(msite.CurrentObject.DisplayName,nil);
      //Background:= RGBToColor(255, 170, 128);
      if YearsBetween(date,mSite.CurrentObject.GetFieldValueAsDateTime('DateOfBirth$DATE'))>49 then
      AFont.Color := clblue;
      //Background:= 16777215;
    end;
       // Background:= 16777215;
  end;

end;



begin
end.
