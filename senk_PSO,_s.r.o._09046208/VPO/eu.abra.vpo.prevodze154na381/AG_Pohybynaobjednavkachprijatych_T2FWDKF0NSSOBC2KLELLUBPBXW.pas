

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

    mBut:= Self.GetNewAction;
    mBut.ShowControl := True;
    mBut.ShowMenuItem := True;
    mBut.Caption := '+ Vygeneruje POZ OV';
    mBut.Category := 'tabList';
    mBut.OnExecute := @GenPOZnaOV;
   end;
end;


procedure GenPOZnaOV(Sender: TObject);
var
 mSite : TSiteForm;
 mList, mShowList:TStringList;
 i:integer;
 mBO, mOrderRow:TNxCustomBusinessObject;
 mStore_ID:string;
 mOS:TNxCustomObjectSpace;
begin
 mList:=TStringList.Create;
 mShowList:=TStringList.Create;
 mSite:=TComponent(sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 TDynSiteForm(mSite).List.GetSelectedId(mList);
 if mlist.Count>0 then begin
   mStore_ID:='1000000101';
   if GetStore_ID(mSite, mStore_ID) then begin
     mOrderRow:=mOS.CreateObject(Class_ReceivedOrderRow);
     mBO:=mOS.CreateObject(Class_OrdersGeneration);
     for i:=0 to mList.count-1 do begin
       mOrderRow.Load(mlist.Strings[i],nil);
       if not(mOrderRow.GetFieldValueAsBoolean('BusOrder_ID.closed')) then begin
        mBO.new;
        mBO.Prefill;
        mBO.SetFieldValueAsString('Store_ID',mStore_ID);
        mBO.SetFieldValueAsString('StoreCard_ID', mOrderRow.GetFieldValueAsString('StoreCard_ID'));
        mBO.SetFieldValueAsString('BusOrder_ID', mOrderRow.GetFieldValueAsString('BusOrder_ID'));
        mBO.SetFieldValueAsFloat('Quantity', mOrderRow.GetFieldValueAsFloat('Quantity'));
        mBO.save;
        mShowList.add(QuotedStr(mBO.OID));
       end;
     end;
     mOrderRow.free;
     if mShowList.count>0 then
      mSite.ShowSite(Site_OrdersRequests,true,'QueryByUserDynSQLCondition;a.id in ('+mShowList.DelimitedText+');Nové požadavky');
   end;
 end;
end;


Function GetStore_ID(var ASite : TSiteform; var aStore_ID:String):Boolean;
var
    mLabel, mCbCCStore: TLabel;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCBStore:TRollComboEdit;
 begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Sklad:';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Sklad:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCStore:= TLabel.Create(mForm);
    mCbCCStore.Parent:= mForm;
    mCbCCStore.Left:= 236;
    mCbCCStore.Top:= (mCount*25)+12;
    mCbCCStore.Width:= 255;

    mCBStore:= TRollComboEdit.Create(mForm);
    mCBStore.Parent:= mForm;
    mCBStore.ClassID:= Roll_Stores;
    mCBStore.Complete:= True;
    mCBStore.Prefilling:= pmNone;
    mCBStore.TextField:= 'Code';  // položka podle které se bude vyhledávat
    mCBStore.Top:= (mCount*25)+10;
    mCBStore.Left:= 140;
    mCBStore.Width:= 80;
    mCBStore.ConnectedControl:= mCbCCStore;
    mCBStore.ConnectedControlField:= 'Name';
    if not(NxIsEmptyOID(aStore_ID)) then begin
     mCBStore.DataText:=aStore_ID;
     mCBStore.Refresh;
    end;




    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Default:= true;
    mButOk.Caption := 'OK';
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aStore_ID:=mCBStore.DataText;
         Result:=True;
     end;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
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