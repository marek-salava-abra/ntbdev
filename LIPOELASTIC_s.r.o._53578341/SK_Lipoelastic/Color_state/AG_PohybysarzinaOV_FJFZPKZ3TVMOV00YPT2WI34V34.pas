{//barva řádku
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
  if Highlight then
    exit;
  mGrid := TDBGrid(Sender);
  mSite := TBusRollSiteForm(mGrid.Owner);
  if Assigned(mSite.CurrentObject) then
    if ((copy(mSite.CurrentObject.GetFieldValueAsString('X_Batches.name'),8,1)='0') or (copy(mSite.CurrentObject.GetFieldValueAsString('X_Batches.name'),8,1)='1')) then begin
       // Background := clFuchsia;
      //  AFont.Style:=[fsStrikeOut] ;
    end;

    if ((copy(mSite.CurrentObject.GetFieldValueAsString('X_Batches.name'),8,1)='2') or (copy(mSite.CurrentObject.GetFieldValueAsString('X_Batches.name'),8,1)='3')) then begin
       // Background := clYellow;
      //  AFont.Style:=[fsStrikeOut] ;
    end;

end;


 }
begin
end.
