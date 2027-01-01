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
procedure _AfterCloneRec_Hook(Self: TDynSiteForm);
begin
  TDynSiteForm(self).CurrentObject.SetFieldValueAsBoolean('X_Sent',false);
  TDynSiteForm(self).CurrentObject.SetFieldValueAsBoolean('X_Approved',false);
  TDynSiteForm(self).CurrentObject.SetFieldValueAsBoolean('X_Rejected',false);
  TDynSiteForm(self).CurrentObject.SetFieldValueAsBoolean('Issued',false);
  TDynSiteForm(self).ActiveDataSet.RefreshCurrentItem;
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
 { mInputItems:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Inputs'));
  mList:=tstringlist.Create;
  for i:=0 to mInputItems.count-1 do begin
   if not(NxIsEmptyOID(mInputItems.BusinessObject[i].GetFieldValueAsString('Owner_ID.InputItem_ID.U_naterovySystem_ID'))) then begin
    if mlist.IndexOf(mInputItems.BusinessObject[i].GetFieldValueAsString('Owner_ID.InputItem_ID.U_naterovySystem_ID'))<0 then
    mlist.Add(mInputItems.BusinessObject[i].GetFieldValueAsString('Owner_ID.InputItem_ID.U_naterovySystem_ID'));
   end;

  end; }
  // if (mlist.Count>0) and ((mlist.IndexOf('2SC0000101')>0) or (mlist.IndexOf('1KEU100101')>0)) then begin
  //if not(NxGetActualUserID_1(mBO) in ['A200000101']) then begin
   if (mbo.GetFieldValueAsBoolean('X_Sent')) and not(mbo.GetFieldValueAsBoolean('X_Approved')) then Background:= RGBToColor(255,153,102);
   if (mbo.GetFieldValueAsBoolean('X_Approved')) and not(mbo.GetFieldValueAsBoolean('Issued')) then Background:= RGBToColor(153,255,153);
  //end;
  end;
end;

begin
end.
