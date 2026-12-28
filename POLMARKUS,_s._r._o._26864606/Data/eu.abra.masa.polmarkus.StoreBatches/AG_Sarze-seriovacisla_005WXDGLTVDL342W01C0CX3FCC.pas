var
  mColorDialog: TColorDialog;
  mButton: TButton;
  mPanel: TPanel;


procedure FormCreate_Hook(Self: TSiteForm);
begin
 // FormCreate(Self);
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
  mSite: TBusRollSiteForm;
  mPozNumm, mStoreCard_ID, mParent_ID: string;
  mList:Tstringlist;
  mBO: TNxCustomBusinessObject;
  mInputItems:TNxCustomBusinessMonikerCollection;
  i:integer;
begin
  if Highlight then
    exit;
  mGrid := TDBGrid(Sender);
  mSite := TBusRollSiteForm(mGrid.Owner);
  mbo:=TBusRollSiteForm(msite).CurrentObject;
  if Assigned(mBO) then begin
   if ((mbo.GetFieldValueAsDateTime('ExpirationDate$DATE')-date) <0) then begin

      Background:= RGBToColor(255, 102, 255);

    end;
  end;
end;

begin
end.
