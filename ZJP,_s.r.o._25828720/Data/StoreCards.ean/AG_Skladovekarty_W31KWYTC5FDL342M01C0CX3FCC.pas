
function GenIntEAN(ABO : TNxCustomBusinessObject; APrefix : String) : string;
var
  mContext: TNxContext;
  mList: TStrings;
  mSQLSelect : string;
  mEAN : string;
  mEANPrefix : string;
  mNumEAN : Longint;
  mEANLen : integer;
const
  cSQL =  'select max(cast(ib_string_left(ean, 12) as varchar(12)) ) from StoreUnits where ean like ''%s_______'' ';
begin
  Result := '';
    mSQLSelect := Format(cSQL, [APrefix]);
    mList := TStringList.Create;
    try
      mContext := NxCreateContext_1(ABO);
      try
        mContext.SQLSelect(mSQLSelect, mList);
      finally
        mContext.Free;
      end;
      if (mList.Count > 0) then begin
        mEAN := mList.Strings[0];
        mEAN := Trim(mEAN);
        mEANPrefix := NxLeft(mEAN, 6);
        mEANLen := Length(mEAN);
        mEAN := NxRight(mEAN, mEANLen - 6);
        mNumEAN := StrToInt(mEAN);
        mNumEAN := mNumEAN + 1;
        mEAN := IntToStr(mNumEAN);
        mEAN := NxPadL(mEAN, mEANLen - 6, '0');
        mEAN := mEANPrefix + mEAN;
        NxCorrectEAN13(mEAN);
        Result := mEAN;
      end;
    finally
      mList.Free;
    end;
end;

function GenPLU(ABO : TNxCustomBusinessObject; aConst : Integer) : Integer;
var
  mContext: TNxContext;
  mList: TStrings;
  mSQLSelect : string;
  mPLU:integer;
  mEANLen : integer;
const
  cSQL =  'select max(plu) from StoreUnits  ';
begin
    Result := 1000;
    mList := TStringList.Create;
    abo.ObjectSpace.SQLSelect(cSQL, mList);
    if StrToInt(mlist.strings[0])<aConst then Result:=aConst else Result:=StrToInt(mlist.strings[0])+1;
end;








procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Generuj EAN';
  mAction.Hint := 'Vygeneruje EAN';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportOnExecute;
  mAction.OnUpdate := @ImportOnUpdate;

   mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Generuj PLU';
  mAction.Hint := 'Vygeneruje PLU';
  mAction.Category := 'tabList';
  mAction.OnExecute := @GeneratePLU;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Doplní EAN';
  mAction.Hint := 'Vygeneruje EAN';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @FillEAN;
end;


Procedure FillEan(sender:TObject);
var
 mSite:TSiteForm;
 mBO,mUnitBO:TNxCustomBusinessObject;
 mGRRows:TMultiGrid;
 mDataset: TNxCustomObjectDataSet;
 mEAN:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(msite).CurrentObject;
 mGRRows:=TMultiGrid(NxFindChildControl(NxGetSiteAppForm(msite),'grdUnits'));
 mDataset:=TNxCustomObjectDataSet(mGRRows.DataSource.DataSet);
 if not(NxIsBlank(mDataset.CurrentObject.GetFieldValueAsString('EAN'))) then NxShowSimpleMessage('Skladová jednotka s kódem '+mDataset.CurrentObject.GetFieldValueAsString('Code')+' již má přiřazený EAN. Ukončuji.',msite);
 if NxIsBlank(mDataset.CurrentObject.GetFieldValueAsString('EAN')) then begin
    if BarCodeDialog(mEAN,mDataset.CurrentObject.GetFieldValueAsString('Code'),msite) then begin
     mDataset.CurrentObject.SetFieldValueAsString('EAN',mEAN);
     mdataset.CurrentObject.save;
     mDataset.RefreshCurrentItem;
    end;
 end;
end;

procedure ImportOnUpdate(Sender: TObject);
begin
  TBasicAction(Sender).Enabled := True;
end;


procedure ImportOnExecute(Sender: TObject);
var
  mSite: TSiteForm;
  mBO : TNxCustomBusinessObject;
  mMainUnitCode : string;
  mUnits : TNxCustomBusinessMonikerCollection;
  i,j : integer;
  mUnit : TNxCustomBusinessObject;
  mEAN : string;
  mList:TStringList;
begin
  if Sender is TComponent then begin
    mSite := TComponent(Sender).BusRollSite;
    if not (mSite is TRollSiteForm) then begin
      ShowMessage('nejsem dynsite');
      exit;
    end;
    
    if not Assigned(TBusRollSiteForm(mSite).CurrentObject) then begin
      ShowMessage('nemam aktualni object.');
      exit;
    end;
    mList:=TStringList.create;
    TBusRollSiteForm(mSite).List.GetSelectedId(mList);
    for j:=0 to mList.Count-1 do begin
//    mBO := TBusRollSiteForm(mSite).CurrentObject.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
//    mBO.Load(TBusRollSiteForm(mSite).CurrentObject.OID, nil);
     mBO := msite.BaseObjectSpace.CreateObject(Class_StoreCard);
     mBO.load(mlist.strings[j],nil);
//    mBO := TBusRollSiteForm(mSite).CurrentObject.Clone;

  //if NxIsBlank(mBO.GetFieldValueAsString('EAN')) then begin
    mMainUnitCode := mBO.GetFieldValueAsString('MainUnitCode');
    mUnits := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
    //NxShowSimpleMessage(IntToStr(mUnits.Count),msite);
    for i := 0 to mUnits.count - 1 do begin
      mUnit := mUnits.BusinessObject[i];
      //NxShowSimpleMessage(mUnit.GetFieldValueAsString('Code'),msite);
      if NxIsBlank(mUnit.GetFieldValueAsString('ean')) then begin
        mEAN := GenIntEAN(mBO, '222000');
        mUnit.SetFieldValueAsString('EAN', mEAN);
        //NxShowSimpleMessage(mEAN,mSite);
        munit.save;
      end;
   end;
    mBO.Save;
    mbo.free;
    end;
    TBusRollSiteForm(mSite).RefreshData;


    
  end;
end;

procedure GeneratePLU(Sender: TObject);
var
  mSite: TSiteForm;
  mBO : TNxCustomBusinessObject;
  mMainUnitCode : string;
  mUnits : TNxCustomBusinessMonikerCollection;
  i,j : integer;
  mUnit : TNxCustomBusinessObject;
  mPLU : Integer;
  mList:TStringList;
begin
  if Sender is TComponent then begin
    mSite := TComponent(Sender).BusRollSite;
    if not (mSite is TRollSiteForm) then begin
      ShowMessage('nejsem dynsite');
      exit;
    end;

    if not Assigned(TBusRollSiteForm(mSite).CurrentObject) then begin
      ShowMessage('nemam aktualni object.');
      exit;
    end;
    mList:=TStringList.create;
    TBusRollSiteForm(mSite).List.GetSelectedId(mList);
    for j:=0 to mList.Count-1 do begin
     mBO := msite.BaseObjectSpace.CreateObject(Class_StoreCard);
     mBO.load(mlist.strings[j],nil);
     mMainUnitCode := mBO.GetFieldValueAsString('MainUnitCode');
     mUnits := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
    //NxShowSimpleMessage(IntToStr(mUnits.Count),msite);
    for i := 0 to mUnits.count - 1 do begin
      mUnit := mUnits.BusinessObject[i];
      //NxShowSimpleMessage(mUnit.GetFieldValueAsString('Code'),msite);
      if (mUnit.GetFieldValueAsInteger('PLU')=0) {and ((munit.GetFieldValueAsString('Code')='ks') or (munit.GetFieldValueAsString('Code')='kg'))} then begin
        mPLU := GenPLU(mBO, 1000);
        mUnit.SetFieldValueAsInteger('PLU', mPLU);
        //NxShowSimpleMessage(mEAN,mSite);
        munit.save;
      end;
   end;
    mBO.Save;
    mbo.free;
    end;
    TBusRollSiteForm(mSite).RefreshData;



  end;
end;

function BarCodeDialog(var ABarCode, bUnitCode : string; aSite:TSiteForm) : boolean;
var
  mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mBarCodeEdt : TEdit;
begin
  Result := False;
  ABarCode := '';
  mForm := TForm.Create(Application.MainForm);
  mForm.BorderIcons := [biSystemMenu];
  mForm.Left := 30;
  mForm.Top := 50;
  mForm.Width := 290;  // sirka
  mForm.Height := 100; // vyska
  mForm.Caption := 'Výběr jednotky '+bunitCode;

  mLbl := TLabel.Create(mForm);
  mLbl.Caption := 'EAN:';
  mLbl.Left := 10;
  mLbl.Top := 10;
  mLbl.Name := 'lblSerialNumber';
  mForm.InsertControl(mLbl);

  mBarCodeEdt := TEdit.Create(mForm);
  mBarCodeEdt.Left := 90;
  mBarCodeEdt.Top := 8;
  mBarCodeEdt.Width := mForm.Width - mBarCodeEdt.Left - 22; //140;
  mBarCodeEdt.Name := 'edtSerialNumber';
  mBarCodeEdt.Text := '';
  mForm.InsertControl(mBarCodeEdt);

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'OK';
  mBtn.ModalResult := mrOk;
  mBtn.Cancel := False;
  mBtn.Default := True;
  mBtn.Left :=  mForm.Width - 2*(mBtn.Width+2) - 20;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnOK';
  mForm.InsertControl(mBtn);

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'Storno';
  mBtn.ModalResult := mrCancel;
  mBtn.Cancel := True;
  mBtn.Left := mForm.Width - (mBtn.Width+2) - 20;;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnCancel';
  mForm.InsertControl(mBtn);

  Result := mForm.ShowModal(Asite)= mrOK;
  if Result then
    ABarCode := mBarCodeEdt.Text;
end;


begin
end.