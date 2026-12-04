procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportOV';
  mAction.Caption := 'Import OV CSV';
  mAction.Hint := 'Naimportuje OV z CSV';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportCSV;
end;

Procedure ImportCSV(sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mRowBO:TNxCustomBusinessObject;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mSCBO:TNxCustomBusinessObject;
 mList:TStringList;
 i:integer;
 mOS:TNxCustomObjectSpace;
 mQuantity:Extended;
 mStore_ID, mDivision_ID, mCode, mQunit, mBusOrderCode,mStoreCardCategory, mTempStr, mName:string;
 mStoreCard_ID, mBusOrder_ID:string;
 mResult:integer;
 mOpenDlg:TOpenDialog;
 mSToreCardCategory_ID:string;
 mUnits:TNxCustomBusinessMonikerCollection;
 mPrice:Extended;
begin
 mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 mResult:=0;
 mStore_ID:='';
 mDivision_ID:='';
 if Assigned(mBO) then begin
    mOS:=mBO.ObjectSpace;
    if not(TDynSiteForm(mSite).Edit) then begin
        NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde vložit.',mSite);
        exit;
    end;
    GetDataForImport(mSite,mStore_ID,mDivision_ID,mResult);
    if mResult=1 then begin
        mList:=tstringlist.Create;
        mOpenDlg := TOpenDialog.Create(Sender);
        mOpenDlg.Title := 'Import z csv';
        mOpenDlg.Filter := 'Soubory CSV (*.csv)| *.csv';
        if mOpenDlg.Execute then begin
            mList.LoadFromFile(mOpenDlg.FileName);
            mControl:= mSite.FindChildControl('tabRows.grdRows');
            mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
                if Assigned(mDataset) then begin
                  mDataSet.DisableControls;
                  for i:=0 to mlist.count-1 do begin
                    mTempStr:=mList.strings[i];
                    mCode:=NxTrapStrTrim(mTempStr,';');
                    mQuantity:=NxIBStrToFloat(NxTrapStrTrim(mTempStr,';'));
                    mQunit:=NxTrapStrTrim(mTempStr,';');
                    mBusOrderCode:=NxTrapStrTrim(mTempStr,';');
                    mStoreCardCategory:=NxTrapStrTrim(mTempStr,';');
                    mName:=NxTrapStrTrim(mTempStr,';');
                    mPrice:=NxIBStrToFloat(NxTrapStrTrim(mTempStr,';'));
                    mSToreCardCategory_ID:=GetStoreCardCategory_ID(mos,mStoreCardCategory);
                    mBusOrder_ID:=GetBusOrder_ID(mos,mBusOrderCode);
                    mStoreCard_ID:='';
                    if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(mOS, 'Code', mCode);
                    if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(mOS, 'X_Klaes', mCode);
                    if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(mOS, 'X_Klaes2', mcode);
                    if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(mOS, 'X_Klaes3', mCode);
                    if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(mOS, 'X_Klaes4', mcode);
                    if NxIsEmptyOID(mstoreCard_ID) then begin
                      mSCBO:=mOS.CreateObject(Class_StoreCard);
                      mSCBO.New;
                      mSCBO.prefill;
                      mSCBO.SetFieldValueAsString('Code',mCode);
                      mSCBO.SetFieldValueAsString('Name',mName);
                      mSCBO.SetFieldValueAsString('Specification','IMPORT_ALN');
                      mSCBO.SetFieldValueAsString('StoreCardCategory_ID',mSToreCardCategory_ID);
                      mSCBO.SetFieldValueAsString('VatRate_ID','02100X0000');
                       mUnits:=mscbo.GetLoadedCollectionMonikerForFieldCode(mSCBO.GetFieldCode('StoreUnits'));
                       munits.BusinessObject[0].SetFieldValueAsString('Code',mQunit);
                      mSCBO.SetFieldValueAsString('MainUnitCode',mQunit);
                      mscbo.save;
                      mStoreCard_ID:=mscbo.OID;
                    end;

                    mRowBO:=mDataset.CreateBusinessObject;
                    mRowBO.Prefill;
                    mRowBO.SetFieldValueAsInteger('RowType',3);
                    mRowBo.SetFieldValueAsString('Store_ID',mStore_ID);
                    mRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                    mRowBo.SetFieldValueAsFloat('Quantity',mQuantity);
                    mrowbo.SetFieldValueAsFloat('UnitPrice', mPrice);
                    mRowBo.SetFieldValueAsString('Division_ID',mDivision_ID);
                    mRowBo.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
                  end;
                end;
        end;
    end;
    TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
    mDataset.RefreshAndRestoreLastSelectedItem;
    mDataSet.EnableControls;
 end;
end;

Function GetDataForImport(var ASite : TSiteform; var aStore_ID, aDivision_ID: string;var aResult:integer;):Boolean;
var
    mLabel1,mCbCCMaterialComposition, mCbCCDivision, mCBBOD, mCBVR: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mDed:TDateEdit;
    mCbMaterialComposition, mCbDivision, mBODDQ, mVRDQ: TRollComboEdit;
    mAllowedBOD, mAllowedVR:TStringList;
    mParBOD, mParVR:String;
    {mAllowed:=TStringList.create;
    mSQL3 := 'select id from StoreCards where hidden=''N'' ';
    dSite.BaseObjectSpace.SQLSelect(mSQL3,mAllowed);
    mParam3:=mAllowed.DelimitedText;
    mCbMaterial.Parameters.Clear;
    mCbMaterial.Parameters.Add('_Allowed='+mParam3);}
begin
 if ASite <> nil then begin
    Result:=False;
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 170;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro import:';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Sklad:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterialComposition:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterialComposition.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCMaterialComposition.Left:= 236;
    mCbCCMaterialComposition.Top:= 10;
    mCbCCMaterialComposition.Width:= 255;

    mCbMaterialComposition:= TRollComboEdit.Create(mForm);
    mCbMaterialComposition.Parent:= mForm;

    mCbMaterialComposition.ClassID:= 'O3ZO2K155FDL3CL100C4RHECN0';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 110;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:=aStore_ID;
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Středisko:';
    mLabel1.Top := 30;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCDivision:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCDivision.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCDivision.Left:= 236;
    mCbCCDivision.Top:= 31;
    mCbCCDivision.Width:= 255;

    mCbDivision:= TRollComboEdit.Create(mForm);
    mCbDivision.Parent:= mForm;

    mCbDivision.ClassID:= 'OA5JMX4J2FD135CH000ILPWJF4';
    mCbDivision.Complete:= True;
    mCbDivision.Prefilling:= pmNone;
    mCbDivision.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbDivision.Top:= 31;
    mCbDivision.Left:= 110;
    mCbDivision.Width:= 108;
    mCbDivision.DataText:=aDivision_ID;
    mCbDivision.ConnectedControl:= mCbCCDivision;
    mCbDivision.ConnectedControlField:= 'Name';



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 75;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 75;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then
         aResult:=1;
         aStore_ID:=mCbMaterialComposition.DataText;
         aDivision_ID:=mCbDivision.DataText;
         Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

function scrGetStoreCard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetStoreCardCategory_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCardCategories WHERE code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetBusOrder_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

begin
end.