procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  mUser.Load(Self.CompanyCache.GetUserID, nil);
  if (mUser.GetFieldCode('U_ChangeQuantity')>0) and mUser.GetFieldValueAsBoolean('U_ChangeQuantity') then begin
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Založ šarži';
mBut.Category := 'tabList';
mBut.OnExecute := @CreateStoreSubBatch;
mBut2:= Self.GetNewAction;
mBut2.ShowControl := True;
mBut2.ShowMenuItem := True;
mBut2.Caption := 'Smaž šarži';
mBut2.Category := 'tabList';
mBut2.OnExecute := @DeleteStoreSubBatch;
end;
end;


procedure CreateStoreSubBatch(Sender: TObject);
var
  mSite : TSiteForm;
  mStoreBatch_ID, mStore_ID: string;
  mQuantity:extended;
  mStoreSubBatch: TNxCustomBusinessObject;

begin
   mSite := NxFindSiteForm(TComponent(Sender));
   GetStoreBatch(msite, mStoreBatch_ID,mstore_ID,mQuantity);
    if not(NxIsEmptyOID(mStoreBatch_ID)) and not(NxIsEmptyOID(mStore_ID)) and (mQuantity>0) then begin
        mStoreSubBatch:=msite.BaseObjectSpace.CreateObject('42QPPHD3TZDL342W01C0CX3FCC');
        mStoreSubBatch.New;
        mStoreSubBatch.Prefill;
        mStoreSubBatch.SetFieldValueAsString('Store_id',mStore_ID);
        mStoreSubBatch.SetFieldValueAsString('StoreBatch_id',mStoreBatch_ID);
        mStoreSubBatch.SetFieldValueAsFloat('Quantity',mQuantity);
        
        mStoreSubBatch.Save;
        mStoreSubBatch.Free;
        RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList')));
    end;
end;

Procedure deletestoresubbatch(sender:Tobject);
Var
    mSite : TSiteForm;
    mStoreSubBatch: TNxCustomBusinessObject;
begin
     mSite := NxFindSiteForm(TComponent(Sender));
      if NxMessageBox('Dotaz', 'Chcete smazat šarži?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
         mStoreSubBatch:=TDynSiteForm(msite).CurrentObject;
          mStoreSubBatch.SetFieldValueAsFloat('Quantity',0);

        mStoreSubBatch.Save;
         mStoreSubBatch.Delete;
        RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList')));
      
      end
end;


procedure RefreshDataset(AGrid : TDBGrid);
begin
NxRefreshDataSetWithoutValidate(TNxDataDataSet(AGrid.DataSource.DataSet), true);
end;


function GetStoreBatch(var ASite : TSiteform;var aStoreBatch_ID: string;var aStore_ID:string;var aQuantity:double) : Boolean;
var mForm : TForm;
    mCb, mCb1: TRollComboEdit;
    mCbCc, mCbCc1: TLabel;
    mLabel1, mLabel2, mLabel3 : TLabel;
    mButOk, mButCancel : TButton;
    mEd1: TNumEdit;
    mResult : integer;
begin
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 409;
    mForm.Height:= 248;
    mForm.Caption := 'Výběr šarže a skladu';
    mform.Position := poScreenCenter;


    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Výběr šarže:';
    mLabel3.Top := 29;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 200;
    mLabel3.Font.Size := 10;
    mLabel3.Font.Style := [fsUnderline];
    
    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Výběr skladu';
    mLabel1.Top := 79;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 200;
    mLabel1.Font.Size := 10;
    mLabel1.Font.Style := [fsUnderline];
    
    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Množství';
    mLabel1.Top := 129;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 105;
    mLabel1.Font.Size := 10;

    mEd1 := TNumEdit.Create(mForm);
    mEd1.Left := 17;
    mEd1.Top := 150;
    mEd1.Width := 105;
    mEd1.Value:= aQuantity;
    mEd1.Parent := mForm;

    mCbCc:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;
    mCbCc.Left:= 128;
    mCbCc.Top:= 52;
    mCbCc.Width:= 255;

    mCb:= TRollComboEdit.Create(mForm);
    mCb.Parent:= mForm;

    mCb.ClassID:= 'C2BQY04KTVDL342W01C0CX3FCC';
    mCb.Complete:= True;
    mCb.ForcedField:= True;
    mCb.Prefilling:= pmNone;
    mCb.TextField:= 'Name';  // položka podle které se bude vyhledávat
    mCb.Top:= 52;
    mCb.Left:= 17;
    mCb.Width:= 108;
    mCb.ConnectedControl:= mCbCc;
    mCb.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru
    
    mCbCc1:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc1.Parent:= mForm;
    //mCbCc1.BevelOuter:= bvLowered;
    mCbCc1.Left:= 128;
    mCbCc1.Top:= 105;
    mCbCc1.Width:= 255;

    mCb1:= TRollComboEdit.Create(mForm);
    mCb1.Parent:= mForm;

    mCb1.ClassID:= 'O3ZO2K155FDL3CL100C4RHECN0';
    mCb1.Complete:= True;
    mCb1.ForcedField:= True;
    mCb1.Prefilling:= pmNone;
    mCb1.TextField:= 'Code';  // položka podle které se bude vyhledávat
    mCb1.Top:= 105;
    mCb1.Left:= 17;
    mCb1.Width:= 108;
    mCb1.ConnectedControl:= mCbCc1;
    mCb1.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 179;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 179;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
   // if mButCancel.OnC
    if mResult = 1 then begin
        astorebatch_ID := mCb.DataText;
        astore_id:=mcb1.datatext;
        aQuantity:=mEd1.Value;
        Result:=True;
        end
    else Result := false;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

begin
end.