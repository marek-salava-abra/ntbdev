

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  mUser.Load(Self.CompanyCache.GetUserID, nil);
  if (mUser.GetFieldCode('U_prevod154')>0) and mUser.GetFieldValueAsBoolean('U_prevod154') then begin
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Převod 154=>381';
mBut.Category := 'tabList';
mBut.OnExecute := @GenPOZ;
end;
end;

procedure GenPOZ(Sender: TObject);




var mSite : TSiteForm;
    mGrid : TDBGrid;
    mList : TStringList;
    mBO, mBOOutgoingTransfer, mBOOutgoingTransferRow : TNxCustomBusinessObject;
    mManager: Variant;
    mOLEApp:Variant;
    mRows: TNxCustomBusinessMonikerCollection;
    mOutgoingTransfer_ID : String;
    mOTDisplayName: String;
    i : integer;

begin
mList := TStringList.Create;
try
 mSite := NxFindSiteForm(TComponent(Sender));
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TDynSiteForm(mSite).FillListWithSelectedRows(mList);
   if (mList.count) > 0 then begin
       if NxMessageBox('Dotaz', 'Přejete si automaticky vytvořit PRV a PRP?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin

         mBO := mSite.BaseObjectSpace.CreateObject('05CPMINJW3DL342X01C0CX3FCC');
         mBOOutgoingTransfer:=mSite.BaseObjectSpace.CreateObject('0P0I5SAOS3DL3ACU03KIU0CLP4');
         mBOOutgoingTransfer.New;
         mBOOutgoingTransfer.Prefill;
         mBOOutgoingTransfer.SetFieldValueAsString('DocQueue_ID','L100000101');
         try
         for i := 0 to (mList.Count - 1) do begin
          mRows:=mBOOutgoingTransfer.GetCollectionMonikerForFieldCode(mBOOutgoingTransfer.GetFieldCode('Rows'));
          mBOOutgoingTransferRow:=mrows.AddNewObject;
          mBO.Load(mList.strings[i], nil);
          mBOOutgoingTransferRow.SetFieldValueAsInteger('RowType',3);
          mBOOutgoingTransferRow.SetFieldValueAsString('StoreCard_ID',mbo.GetFieldValueAsString('StoreCard_ID'));
          mBOOutgoingTransferRow.SetFieldValueAsString('Division_id','V000000101');
          mBOOutgoingTransferRow.SetFieldValueAsString('BusOrder_ID',mbo.GetFieldValueAsString('BusOrder_ID'));
          mBOOutgoingTransferRow.SetFieldValueAsString('Qunit',mbo.GetFieldValueAsString('Qunit'));
          mBOOutgoingTransferRow.SetFieldValueAsString('Store_ID','1000000101');
          mBOOutgoingTransferRow.SetFieldValueAsFloat('Quantity',mbo.GetFieldValueAsFloat('Quantity'));
          mBOOutgoingTransferRow.SetFieldValueAsInteger('RowType',3);

         end;
         mBOOutgoingTransfer.Save;
         mOutgoingTransfer_ID:=mBOOutgoingTransfer.OID;
         mOTDisplayName:=mBOOutgoingTransfer.DisplayName;
         mOLEApp:=GetAbraOLEApplication;
         mManager := mOLEApp.CreateDocumentImportManager('@OutgoingTransfer', '@IncomingTransfer');
          mManager.clear;
        mManager.AddInputDocument(mOutgoingTransfer_ID);
        mManager.SetParam('DocQueue_ID', '3710000101');
        mManager.SetParam('Store_ID', '2100000101');
        mManager.Execute;
        mManager.SaveOutputDocument;
          RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList')));
         except showmessage('Chyba při vytváření PRV!');
         end;
        if NxMessageBox('Dotaz', 'Přejete si zobrazit '+mOTDisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
        mSite.ShowSite('BD0I5SAOS3DL3ACU03KIU0CLP4', False, 'QueryByUserDynSQLCondition;A.ID='+QuotedStr(mOutgoingTransfer_ID));
        end;
     end;
    End
   else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);
 end;

finally mList.free;
end;
end;

procedure RefreshDataset(AGrid : TDBGrid);
begin
NxRefreshDataSetWithoutValidate(TNxDataDataSet(AGrid.DataSource.DataSet), true);
end;



begin
end.