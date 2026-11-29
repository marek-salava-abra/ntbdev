procedure FormCreate_Hook(Self: TSiteForm);
var
  myAction,myAction1: TBasicAction;
begin
  myAction := self.GetNewAction;
  myAction.Name := 'btnInvServ';
  myAction.Caption := '+ Vytvořit OV';
  myAction.Hint := 'Vytvořit OV';
  myAction.Category := 'tabList';
  myAction.OnExecute := @CreateBD;
  myAction.OnUpdate := @CreateBDEnabled;
  myAction1 := self.GetNewAction;
  myAction1.Name := 'btnInvServ2';
  myAction1.Caption := '+ Vytvořit VM';
  myAction1.Hint := 'Vytvořit VM';
  myAction1.Category := 'tabList';
  myAction1.OnExecute := @CreateBoD;

  myAction1.OnUpdate := @CreateBDEnabled;
end;

//podmínka pro zobrazení tlačítka

procedure CreateBDEnabled(Sender: TObject);
var
  mSite: TSiteForm;
begin
  if Sender is TComponent then begin
    mSite := NxFindSiteForm(TComponent(Sender));
    if Assigned(mSite) then begin
      if mSite is TDynSiteForm then begin
        TBasicAction(Sender).Enabled := Assigned(TDynSiteForm(mSite).CurrentObject)
      end;
    end;
  end;
end;

procedure CreateBoD(Sender: TObject);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
  mCount, i: Integer;
  mGrid: TDBGrid;
  mList: TStrings;
  mReceipt_ID, mSQL: string;
  mText: string;
  mPrice: Double;
  mFirm_ID: string;
  mOS: TNxCustomObjectSpace;
begin
  try
    mCount := 0;
    mSiteForm := NxFindSiteForm(TComponent(Sender));
    mGrid := TDBGrid(NxFindChildControl(NxGetSiteAppForm(mSiteForm), 'grdList'));
    mList := TStringList.Create;
    if Assigned(mGrid) then begin
      mGrid.FillListFromSelectedRows_1(mList);
      mOS := TDynSiteForm(mSiteForm).BaseObjectSpace;
      if Assigned(mOS) then begin
        if mList.Count > 0 then begin
          mReceipt_ID := CreateBillOfDelivery(TDynSiteForm(mSiteForm), mList);
          if not NxIsEmptyOID(mReceipt_ID) then begin
            mBO:=mOS.CreateObject('050I5SAOS3DL3ACU03KIU0CLP4');
            mBO.Load(mReceipt_ID, nil);
            TDynSIteForm(mSiteForm).ActiveDataSet.RefreshAndRestoreLastSelectedItem;
            mSiteForm.ShowSite('B50I5SAOS3DL3ACU03KIU0CLP4', False, 'QueryByUserDynSQLCondition;A.ID='+QuotedStr(mReceipt_ID));
          end;
        end;
      end;
    end;
  finally
    mList.free;
  end;
end;

//vlastní vytvoření objednávky

function CreateBillOfDelivery(ASite: TDynSiteForm; AList: TStrings): string;
var
  mOS: TNxCustomObjectSpace;
  i: integer;
  mSQL: string;
  mManager: Variant;
  mOLEApp:Variant;
  mSelectedRows, mSelectedHeaders, mParamNames: Variant;
  mBO: TNxCustomBusinessObject;
begin
  result:='0000000000';
  mBO := ASite.CurrentObject;
  if Assigned(mBO) then begin
    mOS := mBO.ObjectSpace;
    mOLEApp:=GetAbraOLEApplication;
    if Assigned(mOS) then begin
      mSelectedRows := GetAbraOLEStrings;
      mParamNames := GetAbraOLEStrings;
      CopyList(AList, mSelectedRows);

      mSelectedHeaders := GetAbraOLEStrings;
      GetHeaders(AList, mSelectedHeaders, mOLEApp);
      mManager := mOLEApp.CreateDocumentImportManager('@ReceivedOrder', '@BillOfDelivery');
      mManager.clear;
      mManager.AddInputDocuments(mSelectedHeaders);
      mManager.SetParam('SelectedHeader', mSelectedHeaders.Strings[0]);
      mManager.SetParam('DocQueue_ID', '6C00000101');
//      mManager.GetParamNames(mParamNames);
//      SHowMessage(mParamNames.Text);
      mManager.SetParam('SelectedRows', mSelectedRows.Text);
      if mManager.ShowWizard then begin
        mManager.Execute;
        mManager.SaveOutputDocument;
        result:=mManager.OutputDocument.OID;
      end else
        result:='';
    end;
  end;
end;

//podmínka pro zobrazení tlačítka

procedure CreateBD(Sender: TObject);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
  mCount, i: Integer;
  mGrid: TDBGrid;
  mList: TStrings;
  mReceipt_ID, mSQL: string;
  mText: string;
  mPrice: Double;
  mFirm_ID: string;
  mOS: TNxCustomObjectSpace;
begin
  try
    mCount := 0;
    mSiteForm := NxFindSiteForm(TComponent(Sender));
    mGrid := TDBGrid(NxFindChildControl(NxGetSiteAppForm(mSiteForm), 'grdList'));
    mList := TStringList.Create;
    if Assigned(mGrid) then begin
      mGrid.FillListFromSelectedRows_1(mList);
      mOS := TDynSiteForm(mSiteForm).BaseObjectSpace;
      if Assigned(mOS) then begin
        if mList.Count > 0 then begin
          mReceipt_ID := CreateReceipt(TDynSiteForm(mSiteForm), mList);
          if not NxIsEmptyOID(mReceipt_ID) then begin
            mBO:=mOS.CreateObject('CDMK5QAWZZDL342X01C0CX3FCC');
            mBO.Load(mReceipt_ID, nil);
            TDynSIteForm(mSiteForm).ActiveDataSet.RefreshAndRestoreLastSelectedItem;
            mSiteForm.ShowSite('GF53HAH3WBDL3C5P00CA141B44', False, 'QueryByUserDynSQLCondition;A.ID='+QuotedStr(mReceipt_ID));
          end;
        end;
      end;
    end;
  finally
    mList.free;
  end;
end;

//vlastní vytvoření objednávky

function CreateReceipt(ASite: TDynSiteForm; AList: TStrings): string;
var
  mOS: TNxCustomObjectSpace;
  i: integer;
  mSQL: string;
  mManager: Variant;
  mOLEApp:Variant;
  mSelectedRows, mSelectedHeaders, mParamNames: Variant;
  mBO,mRBO: TNxCustomBusinessObject;
begin
  result:='0000000000';
  mBO := ASite.CurrentObject;
  if Assigned(mBO) then begin
    mOS := mBO.ObjectSpace;
    mOLEApp:=GetAbraOLEApplication;
    if Assigned(mOS) then begin
      mSelectedRows := GetAbraOLEStrings;
      mParamNames := GetAbraOLEStrings;
      CopyList(AList, mSelectedRows);

      mSelectedHeaders := GetAbraOLEStrings;
      GetHeaders(AList, mSelectedHeaders, mOLEApp);
      mManager := mOLEApp.CreateDocumentImportManager('@ReceivedOrder', '@IssuedOrder');
      mManager.clear;
      mManager.AddInputDocuments(mSelectedHeaders);
      mManager.SetParam('SelectedHeader', mSelectedHeaders.Strings[0]);
      mManager.SetParam('DocQueue_ID', '4K00000101');
      mManager.SetParam('Description','');
//      mManager.GetParamNames(mParamNames);
//      SHowMessage(mParamNames.Text);
      mManager.SetParam('SelectedRows', mSelectedRows.Text);
      if mManager.ShowWizard then begin
        mManager.Execute;
        mManager.SaveOutputDocument;
        result:=mManager.OutputDocument.OID;
        mrbo:=mos.CreateObject(Class_IssuedOrder);
        mRBO.Load(Result,nil);
        mRBO.SetFieldValueAsString('Description','');
        mrbo.Save;
        mRBO.free;
      end else
        result:='';
    end;
  end;
end;

procedure GetHeaders(ARowsList: TStrings; var AHeaders:Variant; AOLE: Variant);
var mSQL:String;
begin
  mSQL:='Select max(Parent_ID) from ReceivedOrders2 where ID in ('+DelimitedIDs(ARowsList)+') group by Parent_ID';
  AOLE.SQLSelect(mSQL, AHeaders);
end;

procedure CopyList(ASource:TStrings; var ATarget:Variant);
var i:Integer;
begin
  ATarget.Clear;
  for i:= 0 to ASource.Count-1 do begin
    ATarget.Append(ASource[i]);
  end;
end;


function DelimitedIDs(AList: TStrings): string;
var i: Integer;
begin
  result := '';
  for i := 0 to AList.Count - 1 do begin
    result := result + QuotedStr(AList.Strings[i]) + ',';
  end;
  result := result + QuotedStr('');
end;


function FirstSQLSelectAsRowset(AOS: TNxCUstomObjectSpace; ASQL: string; ADefault: Variant): Variant;
var
  mSQLDataset: TDataset;
begin
  try
    mSQLDataset := TMemoryDataset.Create(nil);
    AOS.SQLSelect2(ASQL, mSQLDataset);
    if mSQLDataset.RecordCount > 0 then begin
      mSQLDataset.First;
      Result := mSQLDataset.FieldValues['Hodnota'];
    end
    else
      Result := ADefault;
  finally
    mSQLDataset.free;
  end;
end;


begin
end.
