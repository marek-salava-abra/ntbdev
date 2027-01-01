var
  mColorDialog: TColorDialog;
  mButton: TButton;
  mPanel: TPanel;


procedure FormCreate_Hook(Self: TSiteForm);
begin
 // FormCreate(Self);
end;

{
Vyvolá se po pohybu na hlavním datasetu.
}


procedure _MainDatasetAfterScroll_Hook(Self: TDynSiteForm);
begin
  ScrollDataset(Self);
end;


procedure ScrollDataset(ASiteForm:TDynSiteForm);
var
  mDataset: TDataset;
  mColorPanel: TPanel;
  mControl: TControl;
begin
  if Assigned(ASiteForm.CurrentObject) then begin
    mControl := NxFindChildControl(ASiteForm.MainPanel, 'tabDetail');
    if Assigned(mControl) then
      mControl := NxFindChildControl(TWinControl(mControl), 'pnDetail');
    if Assigned(mControl) then
      mControl := NxFindChildControl(TWinControl(mControl), 'pnDetailDefinable');
    if Assigned(mControl) then
      mColorPanel := TPanel(NxFindChildControl(TWinControl(mControl), 'pnJOColor'));
    if Assigned(mColorPanel) then
      mColorPanel.Color := clred
  end;
end;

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
  mPozNumm, mStoreCard_ID, mParent_ID: string;
  mList:Tstringlist;
  mBO: TNxCustomBusinessObject;
  mInputItems:TNxCustomBusinessMonikerCollection;
  i:integer;
begin
  if Highlight then
    exit;
  mGrid := TDBGrid(Sender);
  mSite := TDynSiteForm(mGrid.Owner);
  mbo:=TDynSiteForm(msite).CurrentObject;
  if Assigned(mBO) then begin
   if not(mbo.GetFieldValueAsBoolean('Closed'))  then Background:= RGBToColor(127,253,174);
  end;
end;

begin
end.
