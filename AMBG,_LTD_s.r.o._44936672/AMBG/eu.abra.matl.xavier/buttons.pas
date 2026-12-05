const
  cNewExternalID = 0;
  cEditExternalID = 1;
  cDeleteExternalID = 2;

function CurrentRowID(ADataSet: TDataSet): String;
var
  mField: TField;
begin
  Result := '';
  if not Assigned(ADataSet) then Exit;
  if not ADataSet.Active then Exit;
  if ADataSet.IsEmpty then Exit;

  mField := ADataSet.FindField('ID');
  if Assigned(mField) then
    Result := mField.AsString;
end;

function CurrentOfficeID(ASite: TBusRollSiteForm; AFromFirms: Boolean): String;
var
  mDataSet: TComponent;
  mOffice: TNxCustomBusinessObject;
begin
  Result := '';
  if AFromFirms then
  begin
    mDataSet := ASite.FindComponent('dtFirmOffices');
    if not (mDataSet is TNxRowsObjectDataSet) then Exit;
    if not TNxRowsObjectDataSet(mDataSet).Active then Exit;
    mOffice := TNxRowsObjectDataSet(mDataSet).CurrentObject;
  end
  else
    mOffice := ASite.CurrentObject;

  try
    if Assigned(mOffice) then
      Result := mOffice.OID;
  finally
    mOffice.Free;
  end;
end;

function CurrentExternalIDRow(ASite: TSiteForm; AFromFirms: Boolean): String;
var
  mPanel, mGrid: TControl;
begin
  Result := '';
  if AFromFirms then
    mPanel := ASite.FindChildControl('UserFormPanelNamegrdFirmOffices')
  else
    mPanel := ASite.FindChildControl('tabSiteUserFormX');

  mGrid := nil;
  if mPanel is TWinControl then
    mGrid := TWinControl(mPanel).FindChildControl('pnMain.Grid');
  if not Assigned(mGrid) and AFromFirms then
    mGrid := ASite.FindChildControl('tabFirmOffices.pnMain.Grid');
  if not (mGrid is TDBGrid) then Exit;
  if Assigned(TDBGrid(mGrid).DataSource) then
    Result := CurrentRowID(TDBGrid(mGrid).DataSource.DataSet);
end;

function ExternalIDFirmName(AOS: TNxCustomObjectSpace; AFirmID: String): String;
var
  mFirm: TNxCustomBusinessObject;
begin
  Result := '';
  if NxIsEmptyOID(AFirmID) then Exit;

  mFirm := AOS.LoadWhenExists(Class_Firm, AFirmID);
  try
    if Assigned(mFirm) then
      Result := mFirm.GetFieldValueAsString('Name')
    else
      Result := AFirmID;
  finally
    mFirm.Free;
  end;
end;

procedure SelectExternalIDFirm(Sender: TObject);
var
  mForm: TForm;
  mSite: TSiteForm;
  mFirmName, mFirmID: TEdit;
  mApplication, mAgenda, mPreviousParent: Variant;
  mSelectedID: String;
begin
  mForm := TButton(Sender).GetParentForm;
  mSite := TSiteForm(mForm.Owner);
  mFirmName := TEdit(mForm.FindComponent('edFirmName'));
  mFirmID := TEdit(mForm.FindComponent('edFirmID'));

  mApplication := mSite.GetAbraOLEApplication;
  mPreviousParent := mApplication.WndParent;
  mApplication.WndParent := mForm.Handle;
  try
    mAgenda := mApplication.GetAgenda(Site_Firms);
    mSelectedID := mAgenda.SingleSelect2('', mFirmID.Text);
  finally
    mApplication.WndParent := mPreviousParent;
  end;

  if NxIsEmptyOID(mSelectedID) then Exit;
  mFirmName.Text := ExternalIDFirmName(mSite.BaseObjectSpace, mSelectedID);
  mFirmID.Text := mSelectedID;
end;

function ShowExternalIDDialog(ASite: TSiteForm; ACaption: String;
  var AFirmID, AExternalID: String): Boolean;
var
  mForm: TForm;
  mLabel: TLabel;
  mFirmName, mFirmID, mExternalID: TEdit;
  mSelectFirm, mOK, mCancel: TButton;
begin
  mForm := TForm.Create(ASite);
  try
    mForm.Caption := ACaption;
    mForm.BorderStyle := bsDialog;
    mForm.Position := poScreenCenter;
    mForm.ClientWidth := 380;
    mForm.ClientHeight := 130;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.SetBounds(12, 17, 90, 16);
    mLabel.Caption := 'Firma';

    mFirmID := TEdit.Create(mForm);
    mFirmID.Name := 'edFirmID';
    mFirmID.Visible := False;
    mFirmID.Parent := mForm;
    mFirmID.Text := AFirmID;

    mFirmName := TEdit.Create(mForm);
    mFirmName.Name := 'edFirmName';
    mFirmName.Parent := mForm;
    mFirmName.SetBounds(106, 12, 174, 24);
    mFirmName.ReadOnly := True;
    mFirmName.TabStop := False;
    mFirmName.Text := ExternalIDFirmName(ASite.BaseObjectSpace, AFirmID);

    mSelectFirm := TButton.Create(mForm);
    mSelectFirm.Parent := mForm;
    mSelectFirm.SetBounds(286, 12, 82, 25);
    mSelectFirm.Caption := 'Vybrat...';
    mSelectFirm.OnClick := @SelectExternalIDFirm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.SetBounds(12, 53, 90, 16);
    mLabel.Caption := 'Externí ID';

    mExternalID := TEdit.Create(mForm);
    mExternalID.Parent := mForm;
    mExternalID.SetBounds(106, 48, 262, 24);
    mExternalID.Text := AExternalID;

    mOK := TButton.Create(mForm);
    mOK.Parent := mForm;
    mOK.SetBounds(204, 92, 78, 25);
    mOK.Caption := 'OK';
    mOK.ModalResult := mrOk;
    mOK.Default := True;

    mCancel := TButton.Create(mForm);
    mCancel.Parent := mForm;
    mCancel.SetBounds(290, 92, 78, 25);
    mCancel.Caption := 'Storno';
    mCancel.ModalResult := mrCancel;
    mCancel.Cancel := True;

    Result := mForm.ShowModal(ASite) = mrOk;
    if Result then
    begin
      AFirmID := mFirmID.Text;
      AExternalID := mExternalID.Text;
    end;
  finally
    mForm.Free;
  end;
end;

procedure ChangeExternalID(ASite: TSiteForm; AOperation: Integer);
var
  mSite: TBusRollSiteForm;
  mOffice, mRecord: TNxCustomBusinessObject;
  mExternalIDs: TNxCustomBusinessMonikerCollection;
  mSiteID, mOfficeID, mRecordID, mFirmID, mExternalID, mCaption: String;
  mFromFirms: Boolean;
  mIndex: Integer;
begin
  if not (ASite is TBusRollSiteForm) then Exit;
  mSite := TBusRollSiteForm(ASite);
  mSiteID := mSite.GetSiteCLSID;
  mFromFirms := mSiteID = Site_Firms;
  if not mFromFirms and (mSiteID <> Site_FirmOfficesRoll) and
    (mSiteID <> Site_FirmOffices) then Exit;

  if mSite.Edit then
  begin
    NxShowSimpleMessage('Nejprve ukončete editaci aktuálního záznamu.', ASite);
    Exit;
  end;

  mOfficeID := CurrentOfficeID(mSite, mFromFirms);
  if NxIsEmptyOID(mOfficeID) then
  begin
    NxShowSimpleMessage('Vyberte provozovnu.', ASite);
    Exit;
  end;

  mRecordID := '';
  if AOperation <> cNewExternalID then
  begin
    mRecordID := CurrentExternalIDRow(ASite, mFromFirms);
    if NxIsEmptyOID(mRecordID) then
    begin
      NxShowSimpleMessage('Vyberte řádek s externím ID.', ASite);
      Exit;
    end;
  end;

  mOffice := mSite.BaseObjectSpace.CreateObject(Class_FirmOffice);
  try
    mOffice.Load(mOfficeID, nil);
    mExternalIDs := mOffice.GetLoadedCollectionMonikerForFieldCode(mOffice.GetFieldCode('ExternalIDs'));

    mRecord := nil;
    mFirmID := '';
    mExternalID := '';
    mCaption := 'Nové externí ID';
    if AOperation <> cNewExternalID then
    begin
      mIndex := mExternalIDs.IndexOfOID(mRecordID);
      if mIndex < 0 then Exit;

      mRecord := mExternalIDs.BusinessObject[mIndex];
      if AOperation = cEditExternalID then
      begin
        mFirmID := mRecord.GetFieldValueAsString('X_Firm_ID');
        mExternalID := mRecord.GetFieldValueAsString('ExternalID');
        mCaption := 'Oprava externího ID';
      end;
    end;

    if AOperation = cDeleteExternalID then
      mRecord.MarkForDelete
    else
    begin
      if not ShowExternalIDDialog(ASite, mCaption, mFirmID, mExternalID) then Exit;
      if AOperation = cNewExternalID then
      begin
        // Kolekce ExternalIDs nastaví Parent_ID na OID provozovny.
        mRecord := mExternalIDs.AddNewObject;
        mRecord.Prefill;
      end;
      mRecord.SetFieldValueAsString('X_Firm_ID', mFirmID);
      mRecord.SetFieldValueAsString('ExternalID', mExternalID);
    end;
    mOffice.Save;
  finally
    mOffice.Free;
  end;

  mSite.RefreshData;
end;

procedure New(Self: TSiteForm);
begin
  ChangeExternalID(Self, cNewExternalID);
end;

procedure Edit(Self: TSiteForm);
begin
  ChangeExternalID(Self, cEditExternalID);
end;

procedure Delete(Self: TSiteForm);
begin
  ChangeExternalID(Self, cDeleteExternalID);
end;

begin
end.
