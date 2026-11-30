var
  fDataSet: TMemoryDataset;
  fBusOrderID : string;
  fRefresh : boolean;
  fConvertNumPadReturnToTab :boolean;


const cSQLUsedSum = 'select sum(x_totalprice) from crmactivities where busorder_id = %s and activityarea_id = ''1100000101'' ';
      cSQLUsedQuantitySum = 'select sum(x_quantity) from crmactivities where busorder_id = %s and activityarea_id = ''1100000101'' ';
      cSQLDeliveredQuantitySum = 'select sum( a.x_quantity) from documents a JOIN DOCUMENTContents DC on a.id = dc.parent_id where a.busorder_id = %s ';
      cSQLUsedPlanSum = 'select sum(a.x_quantity * io2.costprice ) from crmactivities a left join issuedoffers2 io2 on io2.id = a.x_issuedofferRow_ID where a.busorder_id = %s and a.activityarea_id = ''1100000101'' ';
      cSQLActItems = 'Select  a.id ,  ''CR-''||a.ordnumber||''/''||p.code as fldActnum,  BLD.Code as fldBuildingName, ' +
      ' CAT.Code||'+QuotedStr(' - ')+'||CAT.name as fldKrosCategoryName, ' +
      ' a.x_IssuedOfferRowCode as fldItemCode, trim(a.Subject) as fldText, a.x_Quantity  as fldQuantity , a.x_qunit as fldQUnit , '+
      ' a.x_UnitPrice as fldUnitPrice, a.x_totalprice as fldTotalPrice, io2.costprice as fldPlanPrice,io2.costPrice * a.x_Quantity as fldTotalPlanPrice,   a.id as fldIndex ' +
'from crmactivities a  '+
'join DefRollData BLD on BLD.ID=a.X_Building_ID  '+
'join DefRollData CAT on CAT.ID=a.X_KrosCategory_ID    join periods p on p.id = a.period_id '+
'left join issuedoffers2 io2 on io2.id = a.x_issuedofferRow_ID ' +
'Where a.BusOrder_ID=%s ' ;
//vytvori multigrid
//!!!!!OnHeaderClick na sloupci NENI IMPLEMENTOVAN v NEXUSu!!!!!!
function CreateMainMultiGrid(AOwner: TForm; aParent: TWinControl ): TMultiGrid;
var
  c00: TNxMultiGridColumn;
  c01: TNxMultiGridColumn;
  c02: TNxMultiGridColumn;
  c03: TNxMultiGridColumn;
  c04: TNxMultiGridColumn;
  c05: TNxMultiGridColumn;
  c06: TNxMultiGridColumn;
  c07: TNxMultiGridColumn;
  c08: TNxMultiGridColumn;
  c09: TNxMultiGridColumn;
  c10: TNxMultiGridColumn;
begin
  try
    Result := TMultiGrid.Create(AOwner);
    Result.Parent := AParent;
    Result.Align := alClient;
//    Result.Height := 350;
    Result.ReadOnly := false;
    Result.Enabled := true;
    Result.Name:= 'grdItems';
    Result.DefaultLayout := 0;
    Result.Options := [goGap, goHeaders, goRowLines, goColLines, goFixRowLines, goFixColLines, goAllowEdit, goMultiSelect, goAlwaysShowEditor_1];

    c01 := TNxMultiGridColumn.Create(AOwner);
    c02 := TNxMultiGridColumn.Create(AOwner);
    c03 := TNxMultiGridColumn.Create(AOwner);
    c04 := TNxMultiGridColumn.Create(AOwner);
    c05 := TNxMultiGridColumn.Create(AOwner);
    c06 := TNxMultiGridColumn.Create(AOwner);
    c07 := TNxMultiGridColumn.Create(AOwner);
    c08 := TNxMultiGridColumn.Create(AOwner);
    c09 := TNxMultiGridColumn.Create(AOwner);
    c10 := TNxMultiGridColumn.Create(AOwner);

    with c01 do
    begin
      Name := 'c01';
      Caption := 'Objekt';
      FieldName := 'fldBuildingName';
      Width := 80;
      Layout := 0;
      Line := 0;
      Order := 0;
      Elastic := False;
      ReadOnly := True;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c01);
    with c02 do
    begin
      Name := 'c02';
      Caption := 'Kros kategorie';
      FieldName := 'fldKrosCategoryName';
      Width := 250;
      Layout := 0;
      Line := 0;
      Order := 1;
      Elastic := False;
      ReadOnly := True;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c02);
    with c03 do
    begin
      Name := 'c03';
      Caption := 'Položka';
      FieldName := 'fldItemCode';
      Width := 150;
      Layout := 0;
      Line := 0;
      Order := 2;
      Elastic := False;
      ReadOnly := True;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c03);

    with c04 do
    begin
      Name := 'c04';
      Caption := 'Text';
      FieldName := 'fldText';
      Width := 500;
      Layout := 0;
      Line := 0;
      Order := 3;
      Elastic := False;
      ReadOnly := False;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c04);
    with c05 do
    begin
      Name := 'c05';
      Caption := 'Vazba';
      FieldName := 'fldActNum';
      Width := 80;
      Layout := 0;
      Line := 0;
      Order := 4;
      Elastic := False;
      ReadOnly := True;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c05);
    with c06 do
    begin
      Name := 'c06';
      Caption := 'Množství';
      FieldName := 'fldQuantity';
      Width := 80;
      Layout := 0;
      Line := 0;
      Order := 5;
      Elastic := False;
      ReadOnly := False;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c06);
    with c07 do
    begin
      Name := 'c07';
      Caption := 'MJ';
      FieldName := 'fldQUnit';
      Width := 60;
      Layout := 0;
      Line := 0;
      Order := 6;
      Elastic := False;
      ReadOnly := True;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c07);
    with c08 do
    begin
      Name := 'c08';
      Caption := 'Cena / MJ';
      FieldName := 'fldUnitPrice';
      Width := 80;
      Layout := 0;
      Line := 0;
      Order := 7;
      Elastic := False;
      ReadOnly := False;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c08);
    with c09 do
    begin
      Name := 'c09';
      Caption := 'Čerpáno v CZK';
      FieldName := 'fldTotalPrice';
      Width := 100;
      Layout := 0;
      Line := 0;
      Order := 8;
      Elastic := False;
      ReadOnly := False;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c09);
    with c10 do
    begin
      Name := 'c10';
      Caption := 'Plánovaný náklad';
      FieldName := 'fldTotalPlanPrice';
      Width := 100;
      Layout := 0;
      Line := 0;
      Order := 9;
      Elastic := False;
      ReadOnly := False;
      Complete := False;
      CompleteMinLength := 0;
    end;
    Result.AddColumn(c10);


    Result.OnKeyDown := @MGBackupColumn;
    Result.OnGetColumnReadOnly:= @MGColumnReadOnly;

  except
    OutputDebugString(ExceptionMessage);
  end;
end;



procedure MGBackupColumn(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  mSite: TSiteForm;
  mControl: TControl;
begin
  if (Key = VK_RETURN) then
    Key := VK_DOWN;

end;

procedure MGColumnReadOnly(Sender: TNxMultiGridCustomColumn; var AReadOnly: Boolean);
begin
  AReadOnly:= True;
  if Sender.Name in ['c04','c06'] then  AReadOnly:= False;
end;

procedure MGRestoreColumn(Sender: TDataSet);
var
  mSite : TSiteForm;
  mDataSet : TMemoryDataSet;
  mControl: TControl;
  mCName : string;
begin

  if Sender is TDataSet then
    mDataset := TMemoryDataSet(Sender);
  if not (mDataSet.State = dsEdit) then
    exit;
  mSite :=  mDataset.Owner.Site;
  if mSite = nil then exit;

  mControl := TForm(mDataSet.Owner).FindChildControl('grdItems');
  if (mControl = nil) and (not (mControl is TMultiGrid)) then exit;
  mCName := GlobParams.ParamAsString('KP'+mSite.Name+mControl.ClassName, '');
  if (mCName <> '') then
    TMultiGrid(mControl).ActualColumn := TMultiGrid(mControl).ColumnByName(mCName);

end;


procedure CommDSSetDisplayFormats(var ADataset: TDataSet);
var
  mField: TField;
begin
  mField := ADataSet.FieldByName('fldQuantity');
  RTTI.SetStrProp(mField, 'DisplayFormat', '0.000,');
  mField.EditMask :='';

  mField := ADataSet.FieldByName('fldUnitPrice');
  RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
  mField.EditMask :='';

  mField := ADataSet.FieldByName('fldTotalPrice');
  RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
  mField.EditMask :='';

  mField := ADataSet.FieldByName('fldTotalPlanPrice');
  RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
  mField.EditMask :='';

end;

procedure CommDSSetEvents(var ADataset: TDataSet; const AEnableEvent: Boolean);
var
  i: integer;
begin
  if AEnableEvent then begin
    OutputDebugString('Events active');
    ADataset.AfterPost := @CommUpdateRowData;
    ADataset.BeforeDelete := @CommDeleteRowData;
    ADataset.BEforeScroll := @CommUpdateRowData;
    ADataset.AfterScroll := @CommUpdateRowData;
    for i := 0 to ADataset.FieldList.Count - 1 do begin
      ADataset.Fields[i].OnChange := @CommUpdateChange;
    end;
    ADataset.EnableControls;
  end else begin
    OutputDebugString('Events deactive');
    ADataset.AfterPost := nil;
    ADataset.BeforeDelete := nil;
    ADataset.AfterScroll := nil;
    ADataset.BEforeScroll := nil;
    for i := 0 to ADataset.FieldList.Count - 1 do begin
      ADataset.Fields[i].OnChange := nil;
    end;
    ADataset.DisableControls;
  end;
end;

procedure CommScroll(Sender: TObject);
begin
  CommUpdateRowData(Sender);
end;

procedure CommUpdateChange(Sender: TField);
var mDataSet : TDataSet;
    mField : TField;
begin
  mDataSet := Sender.DataSet;
  if (uppercase(Sender.FieldName) = 'FLDQUANTITY') then
  begin
    mField := mDataSet.FieldByName('FLDTOTALPRICE');
    mField.OnChange := nil;
    mDataSet.FieldByName('FLDTOTALPRICE').AsFloat := mDataSet.FieldByName('FLDQUANTITY').AsFloat * mDataSet.FieldByName('FLDUNITPRICE').AsFloat;
    mField.OnChange:= @CommUpdateChange;
    mField := mDataSet.FieldByName('FLDTOTALPLANPRICE');
    mField.OnChange := nil;
    mDataSet.FieldByName('FLDTOTALPLANPRICE').AsFloat := mDataSet.FieldByName('FLDQUANTITY').AsFloat * mDataSet.FieldByName('FLDPLANPRICE').AsFloat;
    mField.OnChange:= @CommUpdateChange;


  end;

  CommUpdateRowData(Sender.DataSet);
end;

procedure CommUpdateRowData(Sender: TObject);
var
  mSite : TSiteForm;
  mDataSet : TDataSet;
  mControl: TControl;
  mCName : string;
  mNote: string;
  mCol : TNxMultiGridColumn;
  mRefresh : boolean;
  mBOAct : TNxCustomBusinessObject;
begin
  if fRefresh then begin fRefresh := false; mRefresh := true; end;
  if Sender is TDataSet then
    mDataset := TDataset(Sender);
  if Sender is TField then
    mDataset := TField(Sender).DataSet;
  if Sender is TMultiGrid then begin
    mDataset := TMultiGrid(Sender).DataSource.DataSet;
    if mDataset.State = dsEdit then
      mDataSet.Post;
  end;

  mSite := mDataSet.Owner.Site;
  if mSite = nil then exit;
  if mDataSet = nil then
  begin
    mControl := TForm(mDataSet.Owner).FindChildControl('grdItems');
    if (mControl = nil) and (not (mControl is TMultiGrid)) then exit;
    mDataset := TMultiGrid(mControl).DataSource.DataSet;
  end;


  if (mDataSet.FieldByName('ID').AsString <> '') then
  try


  try
    mSite.BaseObjectSpace.StartTransaction(taReadCommited);
    mBOAct := mSite.BaseObjectSpace.Createobject(Class_CRMActivity);
    if mBOAct.Test(mDataSet.FieldByName('ID').AsString) then
    begin
      mBOAct.Load(mDataSet.FieldByName('ID').AsString,nil);
      mBOAct.SetFieldValueAsFloat('X_Quantity', mDataSet.FieldByName('fldQuantity').AsFloat);
      mBOAct.SetFieldValueAsString('Subject', mDataSet.FieldByName('fldText').AsString);
      if (mBOAct.DifferentFromOriginal_1('X_Quantity') or mBOAct.DifferentFromOriginal_1('Subject') ) then
        mBOAct.Save;
    end;
  finally
    mBOAct.Free;
    if mSite.BaseObjectSpace.InTransaction then
      mSite.BaseObjectSpace.Commit;
  end;
  except
    ShowMessage(ExceptionMessage, mSite);
  end;

  CommUpdateInfo(mDataSet);

  //nastavim zpet sloupec ktery jsem mel vybrany na predchozim radku
  mControl := TForm(mDataSet.Owner).FindChildControl('grdItems');
  if (mControl = nil) and (not (mControl is TMultiGrid)) then exit;
  mCName := GlobParams.ParamAsString('KP'+mSite.Name+mControl.ClassName, '');
  if (mCName <> '') then
    TMultiGrid(mControl).ActualColumn := TMultiGrid(mControl).ColumnByName(mCName);
  fRefresh := mRefresh;
end;

procedure CommDeleteRowData(Sender: TObject);
var
  mSite : TSiteForm;
  mDataSet : TDataSet;
  mControl: TControl;
  mCName : string;
  mRefresh : boolean;
  mBOAct : TNxcustomBusinessobject;
begin
  if fRefresh then begin fRefresh := false; mRefresh := true; end;
  if Sender is TDataSet then
    mDataset := TDataset(Sender);
  if Sender is TField then
    mDataset := TField(Sender).DataSet;
  if Sender is TMultiGrid then
    mDataset := TMultiGrid(Sender).DataSource.DataSet;
  mSite := mDataSet.Owner.Site;
  if mSite = nil then exit;
  if (mDataSet.FieldByName('ID').AsString = '') then exit;

  try
  try
    mSite.BaseObjectSpace.StartTransaction(taReadCommited);
    mBOAct := mSite.BaseObjectSpace.Createobject(Class_CRMActivity);
    if mBOAct.Test(mDataSet.FieldByName('ID').AsString) then
    begin
      mBOAct.Load(mDataSet.FieldByName('ID').AsString,nil);
      mBOAct.Delete;
    end;
  finally
    mBOAct.Free;
    if mSite.BaseObjectSpace.InTransaction then
      mSite.BaseObjectSpace.Commit;
  end;
  except
    ShowMessage(ExceptionMessage, mSite);
  end;
  CommUpdateInfo(mDataSet, false);
  //nastavim zpet sloupec ktery jsem mel vybrany na predchozim radku
  mControl := TForm(mDataSet.Owner).FindChildControl('grdItems');
  if (mControl = nil) and (not (mControl is TMultiGrid)) then exit;
  mCName := GlobParams.ParamAsString('KP'+mSite.Name+mControl.ClassName, '');
  if (mCName <> '') then
    TMultiGrid(mControl).ActualColumn := TMultiGrid(mControl).ColumnByName(mCName);
  fRefresh := mRefresh;
end;

procedure CommUpdateInfo(Sender: TObject; const AFull: boolean = true);
var
  mSite : TSiteForm;
  mDataSet : TDataSet;
  mControl: TControl;
  mSumMC : Extended;
  mRefresh : boolean;
begin
  if fRefresh then
  begin
    fRefresh := false;
    mRefresh := true;
  end;
  if Sender is TDataSet then
    mDataset := TDataset(Sender);
  if Sender is TField then
    mDataset := TField(Sender).DataSet;
  if Sender is TMultiGrid then
    mDataset := TMultiGrid(Sender).DataSource.DataSet;
  CommDSSetEvents(mDataSet, false);

  try
    mSite := mDataSet.Owner.Site;
    TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtUsedValue')).Value := NxDefaultRound(UsedSummary(mSite,cSQLUsedSum));
    TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtPlanValue')).Value := NxDefaultRound(UsedSummary(mSite,cSQLUsedPlanSum));
    TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtUsedQuantityValue')).Value := NxDefaultRound(UsedSummary(mSite,cSQLUsedQuantitySum));

    if  TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtOrderValue')).Value > 0 then
      TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtRevenueValue')).Value := TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtUsedValue')).Value -
                                                                                   TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtOrderValue')).Value
    else
      TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtRevenueValue')).Value := TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtUsedValue')).Value -
                                                                                   TNumEdit(TForm(mDataSet.Owner).FindChildControl('edtPlanValue')).Value




  finally
    CommDSSetEvents(mDataSet, true);
  end;
  frefresh := mRefresh;
end;


procedure CommUpdateDatasets(AOS: TNxCustomObjectSpace);
var
  mControl : TControl ;
  mCol : TNxMultiGridColumn;
  mRefresh : boolean;
  mSort : string;
begin
  if fRefresh then begin fRefresh := false; mRefresh := true; end;
  if fDataSet.Active then   fDataSet.Close;
  //zrusim prirazeni eventu
  CommDSSetEvents(fDataSet, false);
  fDataSet.Fields.Clear;
  mSort := '';

//  mSite := NxFindSiteForm(TComponent(fDataset));
    AOS.SQLSelect2(Format(cSQLActItems,[QuotedStr(fBusOrderID)]), fDataSet);

  if not fDataSet.Active then
  with fDataSet.FieldDefs do
    begin
     Add('ID', ftString, 10);
     Add('fldActNum', ftString, 20);
     Add('fldBuildingName', ftString, 100);
     Add('fldKrosCategoryName', ftString, 100);
     Add('fldItemCode', ftString, 50);
     Add('fldText', ftString, 50);
     Add('fldQuantity', ftFloat);
     Add('fldQUnit', ftString, 10);
     Add('fldUnitPrice', ftFloat);
     Add('fldTotalPrice', ftFloat);
     Add('fldPlanPrice', ftFloat);
     Add('fldTotalPlanPrice', ftFloat);
     Add('fldIndex',ftString,50);
     fDataSet.Active := true;
    end;



  CommDSSetDisplayFormats(fDataSet);
  //nastavim prirazeni eventu
  CommDSSetEvents(fDataSet, true);
  if fDataSet.Active then  fDataSet.First;
  CommUpdateInfo(fDataSet);

  frefresh := mRefresh;
end;


function UsedSummary(aSite :TSiteForm;aSQL : string): real;
var mList : TStringList;
begin
  mList := TStringList.Create();
  try
    aSite.BaseObjectSpace.SQLSelect(Format(aSQL,[QuotedStr(fBusOrderID)]), mList);
    if mList.Count > 0 then
      result := NxIBStrToFloat(mList[0])
    else
      result := 0;
  finally
    mList.free;
  end;
end;



procedure MGSetEvents(var AMG: TMultiGrid);
begin

  AMG.OnExit := @CommUpdateRowData;
//  AMG.OnKeyDown := @MultiGridOnKeyDown;
end;

procedure MultiGridOnKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin

  if (Key = 13) or (Key = 9) then
  begin
    CommUpdateRowData(Sender);
  end;

end;



function CreateMainDataSet(AOwner: TComponent): TMemoryDataset;
begin
  Result := TMemoryDataset.Create(AOwner);
  Result.Active := True;
  with Result.FieldDefs do
    begin
     Add('ID', ftString, 10);
     Add('fldActNum', ftString, 20);
     Add('fldBuildingName', ftString, 100);
     Add('fldKrosCategoryName', ftString, 100);
     Add('fldItemCode', ftString, 50);
     Add('fldText', ftString, 50);
     Add('fldQuantity', ftFloat);
     Add('fldQUnit', ftString, 10);
     Add('fldUnitPrice', ftFloat);
     Add('fldTotalPrice', ftFloat);
     Add('fldPlanPrice', ftFloat);
     Add('fldTotalPlanPrice', ftFloat);
     Add('fldBusOrder_ID', ftString, 10);
     Add('fldBusOrderName', ftString, 50);
     Add('fldBuilding_ID', ftString, 10);
     Add('fldKrosCategory_ID', ftString, 10);
     Add('fldIndex',ftString,60);
     Result.Active := true;
    end;

  Result.Name := 'dtItems';
  Result.Close;
end;

begin
end.