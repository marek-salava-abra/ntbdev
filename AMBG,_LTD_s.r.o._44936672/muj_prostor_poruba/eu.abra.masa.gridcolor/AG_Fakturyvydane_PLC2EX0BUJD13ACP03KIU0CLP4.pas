var
  mColorDialog: TColorDialog;
  mButton: TButton;
  mPanel: TPanel;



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
  mGrid := TDBGrid(Sender);
  mSite := TDynSiteForm(mGrid.Owner);
  if Assigned(mSite.CurrentObject) then begin
    if not(mSite.CurrentObject.GetFieldValueAsFloat('Amount')+
        mSite.CurrentObject.GetFieldValueAsFloat('PaidCreditAmount')-
        mSite.CurrentObject.GetFieldValueAsFloat('PaidAmount')-
        mSite.CurrentObject.GetFieldValueAsFloat('CreditAmount') = 0) then AFont.Color := clRed;
  end;
end;



begin
end.