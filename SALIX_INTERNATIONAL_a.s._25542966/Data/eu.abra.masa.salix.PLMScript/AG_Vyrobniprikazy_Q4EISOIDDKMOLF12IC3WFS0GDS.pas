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

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '##Zkontrolovat##';
  mAction.Items.Add('Zkontrolovat');
  mAction.Items.Add('Zrušit kontrolu');
  mAction.Hint := 'Provede kontrolu';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @CheckVYP;
end;

Procedure CheckVYP(Sender: TComponent;Index:integer);
var
  mSite: TSiteForm;
  mVypBO:TNxCustomBusinessObject;
begin
  mSite:=TComponent(Sender).DynSite;
  mVypBO:=TDynSiteForm(mSite).CurrentObject;
  if Assigned(mVypBO) then begin
    if Index=0 then begin
      mVypBO.SetFieldValueAsBoolean('X_Checked',true);
      mVypBO.save;
      TDynSiteForm(mSite).RefreshData;
      TDynSiteForm(mSite).ActiveDataSet.SeekID(mVypBO.OID);
    end;
    if Index=1 then begin
      mVypBO.SetFieldValueAsBoolean('X_Checked',False);
      mVypBO.save;
      TDynSiteForm(mSite).RefreshData;
      TDynSiteForm(mSite).ActiveDataSet.SeekID(mVypBO.OID);
    end;
  end;
end;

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
   //if not(mbo.GetFieldValueAsBoolean('X_Checked'))  then Background:= RGBToColor(127,253,174);
   if mbo.GetFieldValueAsDateTime('PlanedStartAt$Date')>0 then Background:=RGBToColor(127,253,174);
   if (mbo.GetFieldValueAsDateTime('ScheduledAt$Date')<Now) and NxIsEmptyOID(mbo.GetFieldValueAsString('FinishedBy_ID')) then Background:= RGBToColor(255, 133, 102);

  end;
end;

begin
end.
