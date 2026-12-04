const cPrislusenstviTab = 'Příslušenství';
      cPrislusenstviAdd = 'Přidat';
      cPrislusenstviDelete = 'Vymazat';
      cMOPRBusinessObject = 'PQQWVZ0ZBST455PE3KQYYZRDCG';

procedure setPrislusenstviEnabled(AWinControl: TWinControl; AEnabled: Boolean);
var i: Integer;
begin
  for i := 0 to AWinControl.ControlCount - 1 do
  begin
    AWinControl.Controls[i].Enabled:= AEnabled;
    if AWinControl.Controls[i] is TWinControl then
      setPrislusenstviEnabled(TWinControl(AWinControl.Controls[i]), AEnabled);
  end;
end;

procedure btnPrislusenstviCFirst(Sender: TSpeedButton);
begin
  TMemoryDataset(IntToObj(Sender.Tag)).First;
end;

procedure btnPrislusenstviCPrior(Sender: TSpeedButton);
begin
  TMemoryDataset(IntToObj(Sender.Tag)).Prior;
end;

procedure btnPrislusenstviCNext(Sender: TSpeedButton);
begin
  TMemoryDataset(IntToObj(Sender.Tag)).Next;
end;

procedure btnPrislusenstviCLast(Sender: TSpeedButton);
begin
  TMemoryDataset(IntToObj(Sender.Tag)).Last;
end;

{
  Přidat
}
procedure addPrislusenstviClick(Sender: TSpeedButton);
var mDataSet: TMemoryDataset;
    mAllowedIDs, mOLE, mOLEStrings, mRoll: Variant;
    mExistStoreCard: TStringList;
    i: Integer;
    mSite:TSiteForm;

    mPrefTyp : Integer;
    mPrefUziti : Integer;
    mPrefUvedeni : Integer;
    mPrefZpoplatneny : Integer;
    mPrefOpakovan : Integer;
    mMOPR:TNxCustomBusinessObject;
begin
  mDataSet:= TMemoryDataset(IntToObj(Sender.Tag));
  mOLE:= GetAbraOLEApplication;
  mOLEStrings:= GetAbraOLEStrings;
  mAllowedIDs:= GetAbraOLEStrings;
  mSite:=NxFindSiteForm(sender);
  mOLE.SQLSelect(
    'SELECT ID FROM defrolldata WHERE CLSID=''QFVCIXECTYYOZD50NCRCWB5XH4'' and hidden=''N'' ', mAllowedIDs);

  mRoll:= mOLE.GetRoll('Y3NKY2RRZIR435YOCP2NZAIDH4', 2);
  mRoll.Params.add('_Allowed=' + mAllowedIDs.CommaText);

  if mRoll.MultiSelectDialog(False, mOLEStrings) then
  begin
    mExistStoreCard:= TStringList.Create();
    try
      for i:= 0 to mOLEStrings.Count - 1 do
      begin
        //mPrefTyp := mDataSet.FieldByName('TypObchodu').AsInteger;
        //mPrefUziti := mDataSet.FieldByName('ZpusobUziti').AsInteger;
        //mPrefUvedeni := mDataSet.FieldByName('ZpusobUvedeni').AsInteger;
        //mPrefZpoplatneny := mDataSet.FieldByName('ZpoplatneniObalu').AsInteger;
        //mPrefOpakovan := mDataSet.FieldByName('OpakovanePouzivany').AsInteger;

        mDataSet.Append;
        mDataSet.FieldByName('ID').AsString:= '0000000000';
        mDataSet.FieldByName('MOPR_ID').AsString:= mOLEStrings.Strings[i];
        mMOPR:= TDynSiteForm(mSite).CurrentObject.ObjectSpace.CreateObject('QFVCIXECTYYOZD50NCRCWB5XH4');
        mMOPR.Load(mOLEStrings.strings[i],nil);
        //mDataSet.FieldByName('Jistina').AsFloat:=mMOPR.GetFieldValueAsFloat('U_RecommendDeposit');
        //mDataSet.FieldByName('Půjčovné').AsFloat:=mMOPR.GetFieldValueAsFloat('U_rentalamount');
        //mDataSet.FieldByName('Půjčovné').AsFloat:=Trunc(Nxround(mMOPR.GetFieldValueAsFloat('U_rentalamount')*NxRound(TDynSiteForm(msite).CurrentObject.GetFieldValueAsDateTime('RealDuration$DATE'),ctArithmetic), ctArithmetic));
        //mDataSet.FieldByName('Motohodiny').AsFloat:=0.0;
        mMOPR.free;
        // Předvyplnění podle posledního
        //mDataSet.FieldByName('TypObchodu').AsInteger := mPrefTyp;
        //mDataSet.FieldByName('ZpusobUziti').AsInteger := mPrefUziti;
        //mDataSet.FieldByName('ZpusobUvedeni').AsInteger := mPrefUvedeni;
        //mDataSet.FieldByName('ZpoplatneniObalu').AsInteger := mPrefZpoplatneny;
        //mDataSet.FieldByName('OpakovanePouzivany').AsInteger := mPrefOpakovan;

        mDataSet.Post;
      end;
      mDataSet.Refresh;
    finally
      mExistStoreCard.Free;
    end;
  end;
end;

procedure delPrislusenstviClick(Sender: TSpeedButton);
var mDataSet: TMemoryDataset;
begin
  mDataSet:= TMemoryDataset(IntToObj(Sender.Tag));
  mDataSet.Delete;
end;

{
  Počítané fieldy
}
procedure dsPrislusenstviCalc(DataSet: TDataSet);
var mObjSpace: TNxCustomObjectSpace;
    mBO: TNxCustomBusinessObject;
begin
  try
  OutputDebugString(IntToStr(DataSet.Tag));
  mObjSpace:= TNxCustomObjectSpace(DataSet.Tag);
  mBO:= mObjSpace.CreateObject('QFVCIXECTYYOZD50NCRCWB5XH4');
  try
    if not NxIsEmptyOID(DataSet.FieldByName('MOPR_ID').AsString) then
    begin
      OutputDebugString(DataSet.FieldByName('MOPR_ID').AsString);
      mBO.Load(DataSet.FieldByName('MOPR_ID').AsString, nil);
      DataSet.FieldByName('MOPR_ID_Name').AsString:= mBO.GetFieldValueAsString('Name');
      DataSet.FieldByName('MOPR_ID_Code').AsString:= mBO.GetFieldValueAsString('X_kodklaes');
    end;
  finally
    mBO.Free;
  end;
  except
    OutputDebugString(ExceptionMessage);
  end;
end;

{
  Refresh
}
procedure RefreshContainers(ASite: TSiteForm);
var mListBox: TListBox;
    i: Integer;
    j: Integer;
    str : string;
    mDataSet: TMemoryDataset;
    mSQL: string;
    mResult: TStringList;
    mBO,  mBOMOPR: TNxCustomBusinessObject;
    mGridLookupColumn : TNxMultiGridLookupColumn;
    mMon : TNxCustomBusinessMonikerCollection;
    mCurrentActivity : TNxCustomBusinessObject;
    mGrd : TMultiGrid;
    mComponent: TComponent;
begin
  mComponent:= ASite.FindComponent('lbxComponents');
  if mComponent = nil then exit;
  mListBox:= TListBox(mComponent);

  mCurrentActivity := TDynSiteForm(ASite).CurrentObject;

  if mCurrentActivity <> nil then


  i:= mListBox.Items.IndexOf('dsPrislusenstvi');
  mDataSet:= TMemoryDataset(mListBox.Items.Objects(i));
  mDataSet.DisableControls;
  try
    if not mDataSet.Active then
      mDataSet.Open;

    if (mDataSet.RecordCount > 0) then
      mDataSet.EmptyTable;

//TODO nacteni predelat pomoci SQL dotazu viz nize
{    mSQL:= Format(
      'SELECT A.ID as ID, '+
      ' A.X_EKO_StoreCardUnit as StoreCardUnit, '+
      ' A.X_EKO_ContainerStoreCard_ID as ContainerStoreCard_ID, '+
      ' SC.Name as ContainerStoreCard_ID_Name, '+
      ' A.X_EKO_TypObchodu as TypObchodu, '+
      ' A.X_EKO_ZpusobUziti as ZpusobUziti, '+
      ' A.X_EKO_ZpusobUvedeni as ZpusobUvedeni, '+
      ' A.X_EKO_ZpoplatneniObalu as ZpoplatneniObalu, '+
      ' A.X_EKO_OpakovanePouzivany as OpakovanePouzivany, '+
      ' A.X_EKO_UnitQuantity as UnitQuantity, '+
      ' A.X_EKO_Hmotnost as Hmotnost, '+
      ' A.X_EKO_Quantity as Quantity, '+
      ' A.X_EKO_UnitRate as UnitRate '+
      ' FROM DefRollData A ' +
      ' LEFT JOIN STORECARDS SC ON SC.ID = A.X_EKO_ContainerStoreCard_ID ' +
      ' WHERE A.CLSID=''%s'' AND A.X_EKO_StoreCard_ID=''%s''',
      [cMOPRBusinessObject, mCurrentActivity.OID]);}

    mSQL:= Format(
      'SELECT A.ID as ID '+
      ' FROM DefRollData A ' +
      ' WHERE A.CLSID=''%s'' AND A.X_Activity_ID=''%s'' order by a.X_Posindex',
      [cMOPRBusinessObject, mCurrentActivity.OID]);

{    if (mDataSet.Active) then begin
      mDataSet.Edit;
      mDataSet.Fields.Clear;
    end;
    ASite.BaseObjectSpace.SQLSelect2(mSQL, mDataSet);
    if (not mDataSet.Active) and (mDataSet.RecordCount > 0) then
      mDataSet.Open;}

    mResult:= TStringList.Create;

    try
      ASite.BaseObjectSpace.SQLSelect(mSQL, mResult);
      mBO:= ASite.BaseObjectSpace.CreateObject(cMOPRBusinessObject);

      try
         mBOMOPR:= ASite.BaseObjectSpace.CreateObject('QFVCIXECTYYOZD50NCRCWB5XH4');
        try
          for i:= 0 to mResult.Count - 1 do
          begin
            mBO.Load(mResult[i], nil);

            mDataSet.Append;
            mDataSet.FieldByName('ID').AsString:= mResult[i];


            if not NxIsEmptyOID(mBO.GetFieldValueAsString('X_MOPR_ID')) then
            begin
               mBOMOPR.Load(mBO.GetFieldValueAsString('X_MOPR_ID'), nil);
              mDataSet.FieldByName('MOPR_ID').AsString:=  mBOMOPR.OID;
              mDataSet.FieldByName('MOPR_ID_Name').AsString:=  mBOMOPR.GetFieldValueAsString('Name');
              mDataSet.FieldByName('MOPR_ID_Code').AsString:= mBOMOPR.GetFieldValueAsString('X_kodklaes');
            end;
            mDataSet.FieldByName('Popis').AsString:= mBO.GetFieldValueAsString('U_Popis');
            mDataSet.FieldByName('Jednotka').AsString:= mBO.GetFieldValueAsString('U_qunit');
            mDataSet.FieldByName('Pozice').AsString:= mBO.GetFieldValueAsString('U_Position');
            mDataSet.FieldByName('Množství').AsFloat:= mBO.GetFieldValueAsFloat('U_Quantity');
            mDataSet.FieldByName('Cena').AsFloat:= mBO.GetFieldValueAsFloat('U_Price');
            mDataSet.FieldByName('CorrPrice').AsFloat:= mBO.GetFieldValueAsFloat('U_CorrPrice');
            mDataSet.FieldByName('FACena').AsFloat:= mBO.GetFieldValueAsFloat('U_FAPrice');
            mDataSet.FieldByName('FACorrPrice').AsFloat:= mBO.GetFieldValueAsFloat('U_FACorrPrice');

            {mDataSet.FieldByName('Půjčovné').AsFloat := mBO.GetFieldValueAsFloat('U_RentalAmount');
            mDataSet.FieldByName('Motohodiny').AsFloat := mBO.GetFieldValueAsFloat('U_motohodiny');  }
            //mDataSet.FieldByName('UnitRate').AsFloat := mBO.GetFieldValueAsFloat('X_EKO_UnitRate');
            mDataSet.Post;
          end;
        finally
           mBOMOPR.Free();
        end;
      finally
        mBO.Free;
      end;
    finally
      mResult.Free;
    end;
  finally
    mDataSet.EnableControls;
    if mDataSet.RecordCount > 0 then begin
      mDataSet.First;
      i:= mListBox.Items.IndexOf('grdPrislusenstvi');

      if i >= 0 then begin
        mGrd :=  TMultiGrid(mListBox.Items.Objects(i));
        mGrd.RepaintGrid;
      end;

    end;
  end;
end;

{
  Uložení datasetu
}
procedure SavePrislusenstviRelations(ASite: TSiteForm; AOID: String; aBO: TNxCustomBusinessObject);
var
  mListBox: TListBox;
  i: Integer;
  mDataSet: TMemoryDataset;
  mSQL, mID: string;
  mBO, mA, mSCBO: TNxCustomBusinessObject;
  mOldIDs, mNewIDs: TStringList;
  mComponent: TComponent;
  mPrice:Extended;
  mStoreCard_ID:string;
begin
  mComponent:= ASite.FindComponent('lbxComponents');
  if mComponent = nil then exit;

  mListBox:= TListBox(mComponent);

  i:= mListBox.Items.IndexOf('dsPrislusenstvi');

  mDataSet:= TMemoryDataset(mListBox.Items.Objects(i));

  if mDataSet.State <> dsBrowse then
  begin
    if mDataSet.FieldByName('MOPR_ID').AsString <> '' then
      mDataSet.Post;
  end;

  mDataSet.DisableControls;

  try
    // Nejdrive z databazi co se vymazalo....
    mOldIDs:= TStringList.Create;
    mNewIDs:= TStringList.Create;

    try
      // Načtení uložených obalů
      mSQL:= Format(
        'SELECT A.ID FROM DefRollData A ' +
        'WHERE A.CLSID=''%s'' AND A.X_Activity_ID=''%s'' order by a.X_Posindex',
        [cMOPRBusinessObject, AOID]);

      ASite.BaseObjectSpace.SQLSelect(mSQL, mOldIDs); // Tady jsou v+sechny ID které jsou v databaze
      mDataSet.First;

      // Načtení nových obalů
      while not mDataSet.Eof do
      begin
        mID:= mDataSet.FieldByName('ID').AsString;
        if not(nxisemptyoid(mID)) {<> '0000000000'} then
          mNewIDs.Add(mID);
          mDataSet.Next;
      end;
      mNewIDs.Sort;

      // Smazání obalů, které nejsou v datasetu
      for i:= 0 to mOldIDs.Count - 1 do
      begin
        if mNewIDs.IndexOf(mOldIDs[i]) = -1 then
        begin
          mBO:= ASite.BaseObjectSpace.CreateObject(cMOPRBusinessObject);
          try
            mBO.Load(mOldIDs[i], nil);
            mBO.Delete;
          finally
            mBO.Free;
          end;
        end;
      end;
    finally
      mOldIDs.Free;
      mNewIDs.Free;
    end;

    // Uložení obalů z datasetu
    mDataSet.First;

    while not mDataSet.Eof do
    begin
      mBO:= ASite.BaseObjectSpace.CreateObject(cMOPRBusinessObject);
      try
        mID:= mDataSet.FieldByName('ID').AsString;
        if nxisemptyoid(mID){ = '0000000000' }then
        begin
          mBO.New;
          mBO.Prefill;
        end
        else
          mBO.Load(mID, nil);

        mBO.SetFieldValueAsString('X_Activity_ID', AOID);
        mBO.SetFieldValueAsString('X_MOPR_ID', mDataSet.FieldByName('MOPR_ID').AsString);
        mBO.SetFieldValueAsString('U_popis',mDataSet.FieldByName('Popis').AsString);
        mBO.SetFieldValueAsString('U_Qunit',mDataSet.FieldByName('Jednotka').AsString);
        mBO.SetFieldValueAsString('U_position',mDataSet.FieldByName('Pozice').AsString);
        //mPrice:=0;
        //mBo.SetFieldValueAsFloat('U_FAPrice',0);
        if NxIsBlank(mbo.GetFieldValueAsString('X_Posindex')) then mbo.SetFieldValueAsString('X_Posindex',AnsiRightStr('000'+mDataSet.FieldByName('Pozice').AsString,4));
        mStoreCard_ID:=GetStoreCard_ID(mbo.ObjectSpace,mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes'));
       { if not(NxIsEmptyOID(mStoreCard_ID)) then begin
            mSCBO:=mbo.ObjectSpace.CreateObject(Class_StoreCard);
            mSCBO.load(mStoreCard_ID,nil);
            mPrice:=NxEvalObjectExprAsFloatDef(mBO,'NxGetStoreCardUnitPriceDef('+Quotedstr(aBO.GetFieldValueAsString('X_PriceFirm_ID'))+', '+Quotedstr('')+', ' + QuotedStr(mStoreCard_ID) + ','+Quotedstr('1100000101')+', '+Quotedstr(mSCBO.Getfieldvalueasstring('MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
            mBo.SetFieldValueAsFloat('U_FAPrice',NxRoundByValue(mDataSet.FieldByName('Množství').AsFloat*mPrice,ctArithmetic,1));
            //NxShowSimpleMessage(FloatToStr(mPrice)+' '+mSCBO.DisplayName+' '+mscbo.OID+' '+FloatToStr(mbo.GetFieldValueAsFloat('U_FAPrice')),nil);

            mscbo.Free;
        end; }
        mBo.SetFieldValueAsFloat('U_Quantity',mDataSet.FieldByName('Množství').AsFloat);
        //NxShowSimpleMessage(mbo.getfieldvalueasstring('X_MOPR_ID')+' '+FloatToStr(mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'))+chr(13)+chr(10)+FloatToStr(mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena2'))+chr(13)+chr(10)+FloatToStr(mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena3')),nil);
        //if osNew in mBO.State then begin
         //NxShowSimpleMessage('ukladám'+FloatToStr(mBO.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1')),ASite);
         {mBo.SetFieldValueAsFloat('U_Price',NxRoundByValue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));

         if IntToStr(aBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='1' then mBo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mDataSet.FieldByName('Množství').AsFloat*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(aBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='2' then mBo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mDataSet.FieldByName('Množství').AsFloat*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena2'),ctArithmetic,1));
         if IntToStr(aBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='3' then mBo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mDataSet.FieldByName('Množství').AsFloat*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena3'),ctArithmetic,1));
        //end;  }
        //if not(osNew in mbo.state) then mBo.SetFieldValueAsFloat('U_price',mDataSet.FieldByName('Cena').AsFloat);
        mbo.SetFieldValueAsString('Code',aBO.GetFieldValueAsString('BusOrder_ID.Code'));
        mbo.SetFieldValueAsString('Name',abo.DisplayName);
        mbo.SetFieldValueAsString('U_SolverName',aBO.GetFieldValueAsString('SolverRole_ID.Name'));
        mbo.SetFieldValueAsDateTime('U_date',abo.GetFieldValueAsDateTime('RealEnd$DATE'));
        mbo.SetFieldValueAsString('X_BusOrder_ID',abo.GetFieldValueAsString('BusOrder_ID'));
        mbo.SetFieldValueAsInteger('U_status',abo.GetFieldValueAsInteger('Status'));
        //mbo.SetFieldValueAsFloat('U_Price',Round(mbo.GetFieldValueAsFloat('U_Price')));
        mBO.SetFieldValueAsFloat('U_CorrPrice',mDataSet.FieldByName('CorrPrice').AsFloat);
        //mbo.SetFieldValueAsFloat('U_FAPrice',Round(mbo.GetFieldValueAsFloat('U_FAPrice')));
        mBO.SetFieldValueAsFloat('U_FACorrPrice',mDataSet.FieldByName('FACorrPrice').AsFloat);
        {mBo.SetFieldValueAsFloat('U_RecommendDeposit',mDataSet.FieldByName('Jistina').AsFloat);
        mBo.SetFieldValueAsFloat('U_motohodiny',mDataSet.FieldByName('Motohodiny').AsFloat);
        mbo.SetFieldValueAsString('U_Firm_ID',Abo.GetFieldValueAsString('Firm_ID'));
        mbo.SetFieldValueAsString('U_Person_ID',Abo.GetFieldValueAsString('Person_ID'));
        mbo.SetFieldValueAsDateTime('U_enddate', aBO.GetFieldValueAsDateTime('RealEnd$DATE'));}



        mBO.Save;
      finally
        mBO.Free;
      end;
      mDataSet.Next;
    end;
  finally
    mDataSet.EnableControls;
  end;
end;

procedure grdDlbLClik(Sender: TMultiGrid);
var mDataSet: TMemoryDataset;
begin
  mDataSet:= TMemoryDataset(IntToObj(Sender.Tag));
  if mDataSet.State = dsBrowse then
    mDataSet.Edit else
    mDataSet.Post;
end;

{
  Vytvoření záložky s datasetem
}
function AddPrislusenstviTabSheet(APageControl: TPageControl): TTabSheet;
var mBottomPnl: TPanel;
    mGrd: TMultiGrid;
    mGridColumn: TNxMultiGridColumn;
    mGridDateColumn: TNxMultiGridDateColumn;
    mGridLookupColumn: TNxMultiGridLookupColumn;
    mBtn: array [0..6] of TSpeedButton;
    i, x: Integer;
    h: Integer;
    mDataSet: TMemoryDataset;
    mDataSource: TDataSource;
    mListBox: TListBox;
    mFieldDef: TFieldDef;
begin
  try
    mListBox:= TListBox.Create(APageControl.Site);
    mListBox.Parent:= APageControl.Site;
    mListBox.Name:= 'lbxComponents';
    mListBox.Visible:= False;

    Result:= TTabSheet.Create(APageControl);
    Result.PageControl:= APageControl;
    Result.Caption:= cPrislusenstviTab;
    Result.Name:= 'tabPrislusenstvi';

    mBottomPnl:= TPanel.Create(Result);
    mBottomPnl.Parent:= Result;
    mBottomPnl.Align:= alBottom;
    mBottomPnl.Height:= 27;
    mBottomPnl.Name:= 'pnlEKOBottom';
    mBottomPnl.Caption:= '';

    mDataSet:= TMemoryDataset.Create(Result);
    mDataSet.Name:= 'dsPrislusenstvi';
    mdataset.FieldDefs.Add('Pozice', ftWideString,10);
    mDataSet.FieldDefs.Add('ID', ftWideString, 10);
    mDataSet.FieldDefs.Add('MOPR_ID_Code', ftWideString, 50);
    mDataSet.FieldDefs.Add('MOPR_ID', ftWideString, 10);
    mdataset.FieldDefs.Add('Popis', ftWideString,100);
    mDataSet.FieldDefs.add('Množství',ftFloat,0);
    mdataset.FieldDefs.Add('Jednotka', ftWideString,10);

    mdataset.FieldDefs.Add('Cena', ftFloat,0);
    mDataset.FieldDefs.Add('CorrPrice',ftFloat,0);
    mdataset.FieldDefs.Add('FACena', ftFloat,0);
    mDataset.FieldDefs.Add('FACorrPrice',ftFloat,0);
    mDataSet.Tag:= ObjToInt(APageControl.Site.CompanyObjectSpace);
    mDataSet.onCalcFields:= @dsPrislusenstviCalc;

    try

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'MOPR_ID_Name', ftWideString, 100, False, 300001);
      with mFieldDef.CreateField(mDataSet, nil, 'xMOPR_ID_Name', False) do
      begin
        Size:= 100;
        FieldKind:= fkCalculated;
        FieldName:= 'MOPR_ID_Name';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'ID', ftWideString, 10, False, 300002);
      with mFieldDef.CreateField(mDataSet, nil, 'xID', False) do
      begin
        Size:= 10;
        FieldKind:= fkData;
        FieldName:= 'ID';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'MOPR_ID_Code', ftWideString, 50, True, 300003);
      with mFieldDef.CreateField(mDataSet, nil, 'xMOPR_ID_Code', False) do
      begin
        Size:= 50;
        FieldKind:= fkData;
        FieldName:= 'MOPR_ID_Code';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'MOPR_ID', ftWideString, 10, True, 300004);
      with mFieldDef.CreateField(mDataSet, nil, 'xMOPR_ID', False) do
      begin
        Size:= 10;
        FieldKind:= fkData;
        FieldName:= 'MOPR_ID';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'Popis', ftWideString, 100, True, 300005);
      with mFieldDef.CreateField(mDataSet, nil, 'xPopis', False) do
      begin
        Size:= 100;
        FieldKind:= fkData;
        FieldName:= 'Popis';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'Množství', ftFloat, 0, True, 300006);
      with mFieldDef.CreateField(mDataSet, nil, 'xMnožství', False) do
      begin
        FieldKind:= fkData;
        FieldName:= 'Množství';
      end;
      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'Jednotka', ftWideString, 10, True, 300007);
      with mFieldDef.CreateField(mDataSet, nil, 'xJednotka', False) do
      begin
        Size:= 10;
        FieldKind:= fkData;
        FieldName:= 'Jednotka';
      end;
      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'Pozice', ftWideString, 10, True, 300008);
      with mFieldDef.CreateField(mDataSet, nil, 'xPozice', False) do
      begin
        Size:= 10;
        FieldKind:= fkData;
        FieldName:= 'Pozice';
      end;
      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'Cena', ftFloat, 0, True, 300009);
      with mFieldDef.CreateField(mDataSet, nil, 'xCena', False) do
      begin
        FieldKind:= fkData;
        FieldName:= 'Cena';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'CorrPrice', ftFloat, 0, True, 300010);
      with mFieldDef.CreateField(mDataSet, nil, 'xCorrPrice', False) do
      begin
        FieldKind:= fkData;
        FieldName:= 'CorrPrice';
      end;
      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'FACena', ftFloat, 0, True, 300011);
      with mFieldDef.CreateField(mDataSet, nil, 'xFACena', False) do
      begin
        FieldKind:= fkData;
        FieldName:= 'FACena';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'FACorrPrice', ftFloat, 0, True, 300012);
      with mFieldDef.CreateField(mDataSet, nil, 'xFACorrPrice', False) do
      begin
        FieldKind:= fkData;
        FieldName:= 'FACorrPrice';
      end;


    except
      OutputDebugString(ExceptionMessage);
    end;

    mListBox.Items.AddObject(mDataSet.Name, mDataSet);
    mListBox.Items.AddObject(Result.Name, Result);

    mDataSource:= TDataSource.Create(Result);
    mDataSource.DataSet:= mDataSet;

    mGrd:= TMultiGrid.Create(Result);
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridDateColumn:= TNxMultiGridDateColumn.Create(mGrd);
    mGridLookupColumn:= TNxMultiGridLookupColumn.Create(mGrd);

    mGrd.Parent:= Result;
    mGrd.OnDblClick:= @grdDlbLClik;
    mGrd.OnGetColumnReadOnly:= @MGColumnReadOnly;
  //  mGrd.OnKeyPress:= @grdKeyPress;
    mGrd.Align:= alClient;
    mGrd.DataSource:= mDataSource;

    mGrd.Tag:= ObjToInt(mDataSet);
    mGrd.Name := 'grdPrislusenstvi';
    mListBox.Items.AddObject(mGrd.Name, mGrd);

    // StoreCardUnit


    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 40;
    mGridColumn.FieldName:= 'Pozice';
    mGridColumn.Name:= 'Pozice';
    mGridColumn.Caption:= 'Pozice';
    mGridColumn.Order:= 0;
    mGrd.AddColumn(mGridColumn);

    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 115;
    mGridColumn.FieldName:= 'MOPR_ID_Code';
    mGridColumn.Name:= 'MOPR_ID_Code';
    mGridColumn.Caption:= 'Kód';
    mGridColumn.Order:= 1;
    mGridColumn.ReadOnly:= True;
    mGrd.AddColumn(mGridColumn);
    // Název skl. karty
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 270;
    mGridColumn.FieldName:= 'MOPR_ID_Name';
    mGridColumn.Name:= 'MOPR_ID_Name';
    mGridColumn.Caption:= 'Název v číselníku IS ABRA';
    mGridColumn.Order:= 2;
    mGridColumn.ReadOnly:= True;
    mGrd.AddColumn(mGridColumn);

    // Název skl. karty
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 330;
    mGridColumn.FieldName:= 'Popis';
    mGridColumn.Name:= 'Popis';
    mGridColumn.Caption:= 'Popis v IS KLAES';
    mGridColumn.Order:= 3;
    //mGridColumn.ReadOnly:= False;
    mGrd.AddColumn(mGridColumn);

    // Jistina
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 60;
    mGridColumn.Order:= 4;
    mGridColumn.FieldName:= 'Množství';
    mGridColumn.Caption:= 'Množství';
    mGrd.AddColumn(mGridColumn);

    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 50;
    mGridColumn.FieldName:= 'Jednotka';
    mGridColumn.Name:= 'Jednotka';
    mGridColumn.Caption:= 'Jednotka';
    mGridColumn.Order:= 5;
    //mGridColumn.ReadOnly:= False;

    //mGridColumn.ReadOnly:= False;
    mGrd.AddColumn(mGridColumn);
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 60;
    mGridColumn.Order:= 6;
    mGridColumn.FieldName:= 'Cena';
    mGridColumn.Caption:= 'Cena MS';
    mGrd.AddColumn(mGridColumn);

    mGrd.AddColumn(mGridColumn);
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 60;
    mGridColumn.Order:= 7;
    mGridColumn.FieldName:= 'CorrPrice';
    mGridColumn.Caption:= 'Cena MS korekce';
    mGrd.AddColumn(mGridColumn);

    mGrd.AddColumn(mGridColumn);
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 60;
    mGridColumn.Order:= 8;
    mGridColumn.FieldName:= 'FACena';
    mGridColumn.Caption:= 'Cena FA';
    mGrd.AddColumn(mGridColumn);

    mGrd.AddColumn(mGridColumn);
    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 60;
    mGridColumn.Order:= 9;
    mGridColumn.FieldName:= 'FACorrPrice';
    mGridColumn.Caption:= 'Cena FA korekce';
    mGrd.AddColumn(mGridColumn);

    x:= 1;
    for i:= 0 to 5 do
    begin
      mBtn[i]:= TSpeedButton.Create(mBottomPnl);
      mBtn[i].Parent:= mBottomPnl;
      mBtn[i].Left:= x;
      mBtn[i].Top:= 1;
      mBtn[i].Height:= 25;
      mBtn[i].Width:= 25;
      mBtn[i].Caption:= '';
      mBtn[i].Flat:= True;
      mBtn[i].Tag:= ObjToInt(mDataSet);
      if i = 0 then
      begin
        mBtn[i].Caption:= '|<';
        mBtn[i].onClick:= @btnPrislusenstviCFirst;
      end;
      if i = 1 then
      begin
        mBtn[i].Caption:= '<';
        mBtn[i].onClick:= @btnPrislusenstviCPrior;
      end;
      if i = 2 then
      begin
        mBtn[i].Caption:= '>';
        mBtn[i].onClick:= @btnPrislusenstviCNext;
      end;
      if i = 3 then
      begin
        mBtn[i].Caption:= '>|';
        mBtn[i].onClick:= @btnPrislusenstviCLast;
      end;
      if i = 4 then
      begin
        mBtn[i].Width:= 80;
        mBtn[i].Caption:= cPrislusenstviAdd;
        mBtn[i].onClick:= @addPrislusenstviClick;
        mBtn[i].Tag:= ObjToInt(mDataSet);
        mBtn[i].Name:= 'btnAdd';
      end;
      if i = 5 then
      begin
        mBtn[i].Width:= 80;
        mBtn[i].Caption:= cPrislusenstviDelete;
        mBtn[i].Tag:= ObjToInt(mDataSet);
        mBtn[i].onClick:= @delPrislusenstviClick;
      end;
      x:= x + mBtn[i].Width;
    end;

    mDataSet.Open;
    setPrislusenstviEnabled(Result, False);
  except
    OutputDebugString(ExceptionMessage);
  end;
end;

procedure MGColumnReadOnly(Sender: TNxMultiGridCustomColumn; var AReadOnly: Boolean);
begin
  AReadOnly:= False;
  //skladova karta nazev
  if Sender.Name = 'MOPR_ID_Name' then
    AReadOnly:= True;
end;

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE Code like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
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