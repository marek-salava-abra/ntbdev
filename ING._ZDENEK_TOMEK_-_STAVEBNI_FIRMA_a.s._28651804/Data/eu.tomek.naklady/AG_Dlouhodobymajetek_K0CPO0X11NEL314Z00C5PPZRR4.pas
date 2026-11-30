
//konstanty je potřeba zkontrolovat a upravit podle podmínek klienta

const
  //číselníky
  cRollSCTypeCLSID = 'GBN12GNTN1AOR54HSBRYWJ3LSS';
  cRollPropertyNameCLSID = 'GTBN5PZAVZP41EHWQVCF4YCHHW';
  cRollRollValueCLSID = 'JF1P4PG3DFW4HG3MPZDJ1BLSQG';
  //BO objecty
  //cBOPropertyCLSID = 'CROP15BJD5VOB5AKA0X2MBJIVW';
  cBOPropertyCLSID = '2TIIQXNXIXK4B5CZUIZ20K2W10';
  cBOSCTypeCLSID = 'JJORYPKZ4P34HB3KXDE1S5TX34';
  cBOPropertyNameCLSID = '1FITSCLXY0W45123N0VSVNVMUW';
  cBORollValueCLSID = '1NPNI4M2JIVOFBV23CHPHFPN5W';
  cRelDef = '02';
  //přepnutí jazykové verze
  mLang = 'CS';
  //mLang = 'SK';

var mCanLookup: Boolean; //příznak, kdy se smí zobrazovat názvy (kvůli rychlosti)
  mAfterInsertActive: Boolean; //příznak jestli funguje AfterInsert na datasetu
  mCacheRollValues: TStrings; //cache pro rychlejší zobrazování dat
  mCachePropertyNames: TStrings;
  mCacheStorecardTypes: TStrings;

procedure _MainDatasetBeforeScroll_Hook(Self: TDynSiteForm);
begin
  CheckParamsIsSave(Self);
end;

procedure FormCloseQuery_Hook(Self: TSiteForm; var CanClose: Boolean);
begin
  if CanClose then
    CanClose := IsPossibilityEndParams(Self);
end;

procedure _MainDatasetAfterScroll_Hook(Self: TDynSiteForm);
begin
  RefreshParams(Self);
end;

procedure InitSite_Hook(Self: TSiteForm);
var mControl: TControl;
    mListBox: TListBox;
    mAction:TBasicAction;
begin
  mCacheRollValues := TStringList.Create;
  mCachePropertyNames := TStringList.Create;
  mCacheStorecardTypes := TStringList.Create;

  mControl := NxFindChildControl(Self.GetSiteAppForm, 'pgcDynamic');
  if mControl <> nil then begin
    mListBox := TListBox.Create(Self);
    mListBox.Parent := Self;
    mListBox.Name := 'lbxComponents';
    mListBox.Visible := False;
    mListBox.Items.addObject('ObjectSpace', Self.CompanyObjectSpace);
    mListBox.Items.addObject('Site', Self);
    AddParamsTabSheet(Self, TPageControl(mControl));
  end;

end;

{
Vyvolává se po vytvoření instance formuláře.
}


procedure FormDestroy_Hook(Self: TSiteForm);
begin
  mCacheRollValues.free;
  mCacheRollValues := nil;
  mCachePropertyNames.free;
  mCachePropertyNames := nil;
  //mCacheStorecardTypes.free;
  //mCacheStorecardTypes := nil;
end;


function AddParamsTabSheet(Self: TSiteForm; APageControl: TPageControl): TTabSheet;
var mPnl: TPanel;
  mBottomPnl: TPanel;
  mGrd: TMultiGrid;
  mGridColumn: TNxMultiGridCustomColumn;
  mGridDateColumn: TNxMultiGridDateColumn;
  mGridLookupColumn: TNxMultiGridLookupColumn;
  mGridObjectRollColumn: TNxMultiGridObjectRollColumn;
  mGridTlouskaColumn, mGridTlouskamColumn:TNxMultiGridColumn;
  mGridBoolColumn:TNxMultiGridBooleanColumn;
  mBtn: array[0..6] of TButton;
  mCheckBox: TCheckBox;
  i, x: Integer;
  mDataSet: TMemoryDataSet;
  mDataSource: TDataSource;
  mListBox: TListBox;
  mFieldDef: TFieldDef;
  mField: TField;
  mAct: TAction;
  mPrvileg, mPrvileg1: TNXParameters;
  mSuper, mCanEdit, mCanDelete: Boolean;
  pnParamsTop: TPanel;
  mParamsInfoName: TLabel;
begin
  try
    mListBox := TListBox(NxFindChildControl(NxFindSiteForm(APageControl), 'lbxComponents'));

    Result := TTabSheet.Create(APageControl);
    Result.PageControl := APageControl;
    Result.Caption := '&Náklady';
    Result.Name := 'tabParams';

    try
      mPrvileg := TNXParameters.Create;
      try
        GetEffectiveFunctionSecurityRights(Self.CompanyCache, Self.BaseObjectSpace, 'XP0SF1KD0L24ND21EZBS5Q0RAO', NxGetActualUserID(Self.BaseObjectSpace), mPrvileg);
        mSuper := mPrvileg.ParamAsBoolean('G1TDNZSKTVCL33N2010DELDFKK:Supervisor', False);
        mPrvileg1 := GetRightsParam(mPrvileg, dtList, 'XP0SF1KD0L24ND21EZBS5Q0RAO').AsList;
        mPrvileg1 := GetRightsParam(mPrvileg1, dtList, 'XP0SF1KD0L24ND21EZBS5Q0RAO').AsList;
        mCanEdit := (mSuper) or (GetRightsParam(mPrvileg1, dtBoolean, 'EJ2T4X04K1R43DN20ZUNOJEEOO').AsBoolean);
        //mCanEdit := True;
        mCanDelete := (mSuper) or (GetRightsParam(mPrvileg1, dtBoolean, 'QMGZ4C2BFGEOF1ZAJDZPLH0BOK').AsBoolean);
        //mCanDelete := True;
      finally
        mPrvileg.Free;
      end;
    except
      OutputDebugString(ExceptionMessage);
    end;

    mPnl := TPanel.Create(Result);
    mPnl.Parent := Result;
    mPnl.Align := alClient;
    mPnl.Name := 'pnlParams';
    mPnl.Caption := '';
    mPnl.BevelOuter := bvNone; //bvLowered;
    mPnl.BevelInner := bvNone;
    mPnl.BorderStyle := bsNone;
    mPnl.Color := -16777194;

    mParamsInfoName := CreateInfoPanel(Self, Result, mPnl);

    mBottomPnl := TPanel.Create(Result);
    mBottomPnl.Parent := mPnl;
    mBottomPnl.Align := alBottom;
    mBottomPnl.Height := 27;
    mBottomPnl.Name := 'pnlParamsBottom';
    mBottomPnl.Caption := '';
    mBottomPnl.BevelOuter := bvLowered;
    mBottomPnl.BevelInner := bvNone;
    mBottomPnl.BorderStyle := bsNone;

    mDataSet := TMemoryDataSet.Create(Result);
    mDataSet.Name := 'dsParams';
    mDataSet.Tag := ObjToInt(mListBox);
    mDataSet.OnFilterRecord := @dsParamsFilterRecord;
    mDataSet.Filtered := True;
    mDataSet.onCalcFields := @dsParamsCalc;

    //vytvoření polí datasetu
    try
      mFieldDef := TFieldDef.Create(mDataSet.FieldDefs, 'ID', ftString, 10, False, 300001);
      with mFieldDef.CreateField(mDataSet, nil, 'xID', False) do begin
        Size := 10;
        FieldKind := fkData;
        FieldName := 'ID';
      end;

      mFieldDef := TFieldDef.Create(mDataSet.FieldDefs, 'MarkForDelete', ftBoolean, 0, False, 300009);
      with mFieldDef.CreateField(mDataSet, nil, 'xMarkForDelete', False) do begin
        FieldKind := fkData;
        FieldName := 'MarkForDelete';
      end;

      mFieldDef := TFieldDef.Create(mDataSet.FieldDefs, 'Name', ftWideString, 100, True, 300010);
      with mFieldDef.CreateField(mDataSet, nil, 'xName', False) do begin
        FieldKind := fkData;
        FieldName := 'Name';
      end;

      mFieldDef := TFieldDef.Create(mDataSet.FieldDefs, 'PosIndex', ftString, 10, False, 300011);
      with mFieldDef.CreateField(mDataSet, nil, 'xPosIndex', False) do begin
        FieldKind := fkData;
        FieldName := 'PosIndex';
      end;

      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'Cena', ftFloat, 0, True, 300012);
      with mFieldDef.CreateField(mDataSet, nil, 'xCena', False) do
      begin
        FieldKind:= fkData;
        FieldName:= 'Cena';
      end;
      mFieldDef:= TFieldDef.Create(mDataSet.FieldDefs, 'ValueDate', ftDate,0, True, 300013);
      with mFieldDef.CreateField(mDataSet, nil, 'xValueDate', False) do
    begin
      FieldKind:= fkData;
      FieldName:= 'ValueDate';
    end;
    mFieldDef := TFieldDef.Create(mDataSet.FieldDefs, 'Popis', ftWideString, 100, True, 300014);
      with mFieldDef.CreateField(mDataSet, nil, 'xPopis', False) do begin
        FieldKind := fkData;
        FieldName := 'Popis';
      end;


    except
      OutputDebugString(ExceptionMessage);
    end;

    mListBox.Items.AddObject(mDataSet.Name, mDataSet);
    mListBox.Items.AddObject(Result.Name, Result);
    mListBox.Items.AddObject(mParamsInfoName.Name, mParamsInfoName);

    mDataSource := TDataSource.Create(Result);
    mDataSource.DataSet := mDataSet;
    mDataSet.AfterInsert := @dsParamsAfterInsert;

    mGrd := TMultiGrid.Create(NxFindChildControl(NxFindSiteForm(APageControl), 'lbxComponents'));
    mGrd.Parent := mPnl;
    mGrd.Name := 'grdParams';
    TControl(mGrd).Align := alClient;
    mGrd.DataSource := mDataSource;
    mGrd.Tag := ObjToInt(mDataSet);

    mGridColumn := TNxMultiGridCustomColumn.Create(mGrd);
    mGridColumn.Layout := 0;
    mGridColumn.Line := 0;
    mGridColumn.Order := 0;
    mGridColumn.FieldName := 'PosIndex';
    mGridColumn.Caption := 'Poř.';
    mGridColumn.Width := 25;
    mGrd.AddColumn(mGridColumn);


    mGridColumn := TNxMultiGridCustomColumn.Create(mGrd);
    mGridColumn.Layout := 0;
    mGridColumn.Line := 0;
    mGridColumn.Order := 1;
    mGridColumn.FieldName := 'Name';
    mGridColumn.Caption := 'Číslo dokladu';
    mGridColumn.Width := 250;
    mGrd.AddColumn(mGridColumn);

    mGridDateColumn:= TNxMultiGridDateColumn.Create(mGrd);
    mGridDateColumn.Layout:= 0;
    mGridDateColumn.Line:= 0;
    mGridDateColumn.Order:= 2;
    mGridDateColumn.FieldName:= 'ValueDate';
    mGridDateColumn.Name:= 'ValueDate';
    mGridDateColumn.Caption:= 'Datum';
    mGridDateColumn.Width:= 100;
    mGrd.AddColumn(mGridDateColumn);

    mGridColumn:= TNxMultiGridColumn.Create(mGrd);
    mGridColumn.Layout:= 0;
    mGridColumn.Width:= 100;
    mGridColumn.Order:= 3;
    mGridColumn.FieldName:= 'Cena';
    mGridColumn.Caption:= 'Částka v CZK';
    mGrd.AddColumn(mGridColumn);

     mGridColumn := TNxMultiGridCustomColumn.Create(mGrd);
    mGridColumn.Layout := 0;
    mGridColumn.Line := 0;
    mGridColumn.Order := 4;
    mGridColumn.FieldName := 'Popis';
    mGridColumn.Caption := 'Popis';
    mGridColumn.Width := 250;
    mGrd.AddColumn(mGridColumn);



    {mGridObjectRollColumn := TNxMultiGridObjectRollColumn.Create(mGrd);
    TNxMultiGridCustomColumn(mGridObjectRollColumn).Complete := True;
    TNxMultiGridCustomColumn(mGridObjectRollColumn).Layout := 0;
    TNxMultiGridCustomColumn(mGridObjectRollColumn).Line := 0;
    TNxMultiGridCustomColumn(mGridObjectRollColumn).FieldName := 'RollValue';
    TNxMultiGridCustomColumn(mGridObjectRollColumn).Caption := 'Hodnota';
    TNxMultiGridCustomColumn(mGridObjectRollColumn).Order := 5;
    TNxMultiGridCustomColumn(mGridObjectRollColumn).Width := 70;
    mGridObjectRollColumn.SecurityMask := 2;
    mGridObjectRollColumn.TextField := 'Code';
    mGrd.AddColumn(mGridObjectRollColumn);
    mGrd.OnGetColumnReadOnly := @scNameGetColumnReadOnly;
    mGridObjectRollColumn.ClassID := cRollRollValueCLSID;

    mGridColumn := TNxMultiGridCustomColumn.Create(mGrd);
    mGridColumn.Layout := 0;
    mGridColumn.Order := 6;
    mGridColumn.Line := 0;
    mGridColumn.FieldName := 'RollValue_Name';
    mGridColumn.Caption := 'Název hodnoty';
    mGridColumn.Name := 'gcRollValue_Name';
    mGridColumn.ReadOnly := True;
    mGridColumn.Width := 100;
    mGrd.AddColumn(mGridColumn);  }

{
    mGridLookupColumn := TNxMultiGridLookupColumn.Create(mGrd);
    TNxMultiGridCustomColumn(mGridLookupColumn).Layout := 0;
    TNxMultiGridCustomColumn(mGridLookupColumn).Line := 0;
    TNxMultiGridCustomColumn(mGridLookupColumn).FieldName := 'DataType';
    TNxMultiGridCustomColumn(mGridLookupColumn).Caption := 'Datový typ';
    TNxMultiGridCustomColumn(mGridLookupColumn).Order := 7;
    TNxMultiGridCustomColumn(mGridLookupColumn).Width := 100;

    mGridLookupColumn.Values.add('Text=1');
    mGridLookupColumn.Values.add('Ano/Ne=2');
    mGridLookupColumn.Values.add('URL=3');
    mGridLookupColumn.Values.add('Číselník. hodnota=4');
    mGrd.AddColumn(mGridLookupColumn);
   }
    x := 1;
    for i := 0 to 6 do begin
      mBtn[i] := TButton.Create(mBottomPnl);
      mBtn[i].Parent := mBottomPnl;
      mBtn[i].Left := x;
      mBtn[i].Top := 1;
      mBtn[i].Height := 25;
      mBtn[i].Width := 25;
      mBtn[i].Caption := '';
      mBtn[i].Tag := ObjToInt(mDataSet);
      mBtn[i].Name := 'navBtn_' + IntToStr(i);
      if i = 0 then begin
        mBtn[i].Caption := '|<';
        mBtn[i].onClick := @btnParamsFirst;
      end;
      if i = 1 then begin
        mBtn[i].Caption := '<';
        mBtn[i].onClick := @btnParamsPrior;
      end;
      if i = 2 then begin
        mBtn[i].Caption := '>';
        mBtn[i].onClick := @btnParamsNext;
      end;
      if i = 3 then begin
        mBtn[i].Caption := '>|';
        mBtn[i].onClick := @btnParamsLast;
      end;
      if i = 4 then begin
        mBtn[i].Width := 80;
        mBtn[i].Caption := 'Přidat';
        mBtn[i].onClick := @addParamsClick;
        mBtn[i].Tag := ObjToInt(mDataSet);
        mBtn[i].Name := 'btnAdd';
      end;
      if i = 5 then begin
        mBtn[i].Width := 80;
        mBtn[i].Caption := 'Vymazat';
        mBtn[i].Tag := ObjToInt(mDataSet);
        if not mCanDelete then
          mBtn[i].Tag := mBtn[i].Tag * (-1);
        mBtn[i].onClick := @delPackagesClick;
      end;
      if i = 6 then begin
        mBtn[i].Width := 100;
        mBtn[i].Caption := 'Zobrazit doklad';
        mBtn[i].onClick := @ShowDoc2;
        mBtn[i].Tag := ObjToInt(mDataSet);
        mBtn[i].Name := 'btnAddFrom';
      end;
      x := x + mBtn[i].Width;
    end;

    mDataSet.Active := true;
    setParamsEnabled(Result, False);

    mAct := Self.GetNewAction;
    mAct.Name := 'actLSEdit';
    mAct.Caption := 'Editovat';
    mAct.Category := Result.Name;
    mAct.ShortCut := TextToShortCut('F4');
    mAct.OnExecute := @actLSEditExecute;
    if not mCanEdit then
      mAct.Tag := -1;
    mListBox.Items.AddObject('actLSEdit', mAct);

    mAct := Self.GetNewAction;
    mAct.Name := 'actLSRefresh';
    mAct.Caption := 'Občerstvit';
    mAct.Category := Result.Name;
    mAct.ShortCut := TextToShortCut('F11');
    mAct.OnExecute := @actLSRefreshExecute;
    mListBox.Items.AddObject('actLSRefresh', mAct);

    mAct := Self.GetNewAction;
    mAct.Name := 'actLSShowDoc';
    mAct.Caption := 'Zobrazit doklad';
    mAct.Category := Result.Name;
    mAct.ShortCut := TextToShortCut('F6');
    mAct.Tag := ObjToInt(mDataSet);
    mAct.OnExecute := @actLSShowdocExecute;
    mListBox.Items.AddObject('actLSShowDoc', mAct);

    mAct := Self.GetNewAction;
    mAct.Name := 'actLSSave';
    mAct.Caption := 'Uložit';
    mAct.Category := Result.Name;
    mAct.KeepApart := True;
    mAct.Visible := False;
    mAct.Default := True;
    mAct.Enabled := false;
    mAct.OnExecute := @actLSSaveExecute;
    mListBox.Items.AddObject('actLSSave', mAct);

    mAct := Self.GetNewAction;
    mAct.Name := 'actLSCancel';
    mAct.Caption := 'Zrušit';
    mAct.Category := Result.Name;
    mAct.KeepApart := True;
    mAct.Visible := False;
    mAct.Enabled := false;
    mAct.ShortCut := TextToShortCut('ESC');
    mAct.OnExecute := @actLSCancelExecute;
    mListBox.Items.AddObject('actLSCancel', mAct);

    TPageControl(Self.FindComponent('pgcDynamic')).OnChange := @pgcDataViewsChange;
    TPageControl(Self.FindComponent('pgcDynamic')).OnChanging := @pgcDataViewsChanging;
  except
    OutputDebugString(ExceptionMessage);
  end;
end;


function GetRightsParam(AParam: TNXParameters; const ADataType: TNxDataType;
  const AName: string; const AKind: TNxParamKind = pkInput): TNxParameter;
var i: Integer;
begin
  Result := nil;
  for i := 0 to AParam.Count - 1 do
    if Copy(AParam.Params[i].Name, 1, 27) = AName + ':' then begin
      Result := AParam.Params[i];
      break;
    end;
end;

function CreateInfoPanel(mSite: TSiteForm; aTabSheet: TTabSheet; aParent: TPanel): TLabel;
var pnAncestorsInfo, pnParamsTop: TPanel;
  mLbl1, mParamsInfoName: TLabel;
begin
  pnParamsTop := TPanel.Create(aTabSheet);
  pnParamsTop.Parent := aParent;
  pnParamsTop.Align := alTop;
  pnParamsTop.Height := 25;
  pnParamsTop.Name := 'pnParamsTop';
  pnParamsTop.Caption := '';
  pnParamsTop.Color := -16777204;
  pnParamsTop.BevelOuter := bvLowered;
  pnParamsTop.BevelInner := bvNone;
  pnParamsTop.BorderStyle := bsNone;

  mLbl1 := TLabel.Create(pnParamsTop);
  mLbl1.Parent := pnParamsTop;
  mLbl1.Left := 8;
  mLbl1.Top := 5;
  mLbl1.Caption := 'Ke kartě:';
  mLbl1.Name := 'lblParamsInfo';
  mLbl1.Tag := -1; //nenastavovat enabled na false

  mParamsInfoName := TLabel.Create(pnParamsTop);
  mParamsInfoName.Parent := pnParamsTop;
  mParamsInfoName.Left := 73;
  mParamsInfoName.Top := 5;
  mParamsInfoName.Name := 'lblParamsInfoName';
  mParamsInfoName.Caption := '';
  mParamsInfoName.Font.Style := [fsBold];
  mParamsInfoName.Tag := -1; //nenastavovat enabled na false

  pnAncestorsInfo := TPanel(NxFindChildControl(mSite.GetSiteAppForm, 'pnAncestorsInfo'));
  if Assigned(pnAncestorsInfo) then begin
    OutputDebugString('PnlAssign....'); //
//    pnParamsTop.Assign(pnAncestorsInfo);
  end;
  Result := mParamsInfoName;
end;

procedure setParamsEnabled(AWinControl: TWinControl; AEnabled: Boolean);
var i: Integer;
begin
  if AWinControl.Name = 'pnList' then Exit; //Aby se nezakazal seznam když je zobrazovan na jinych agendach
  if AWinControl.Name = 'pnParamsTop' then Exit; //Aby se nezakazal nadpis ve Params-u
  for i := 0 to AWinControl.ControlCount - 1 do begin
    if (AWinControl.Controls[i].Name = 'grdParams') then begin // Grid nezakazujeme ale nastavime na ReadOnly
      AWinControl.Controls[i].Enabled := True;
      TMultiGrid(AWinControl.Controls[i]).ReadOnly := not AEnabled;
      if AEnabled then
        TMultiGrid(AWinControl.Controls[i]).Color := clWhite
      else
        TMultiGrid(AWinControl.Controls[i]).Color := -16777194;

      if AEnabled then
        TMultiGrid(AWinControl.Controls[i]).DataSource.DataSet.Refresh;
    end else
      if (AWinControl.Controls[i].Tag < 0) then
        AWinControl.Controls[i].Enabled := False else
        if (not (AWinControl.Controls[i] is TPanel)) then
          AWinControl.Controls[i].Enabled := AEnabled;
    if AWinControl.Controls[i] is TWinControl then
      setParamsEnabled(TWinControl(AWinControl.Controls[i]), AEnabled);
  end;
end;

procedure btnParamsFirst(Sender: TButton);
begin
  TDataSet(IntToObj(Sender.Tag)).First;
end;

procedure btnParamsPrior(Sender: TButton);
begin
  TDataSet(IntToObj(Sender.Tag)).Prior;
end;

procedure btnParamsNext(Sender: TButton);
begin
  TDataSet(IntToObj(Sender.Tag)).Next;
end;

procedure btnParamsLast(Sender: TButton);
begin
  TDataSet(IntToObj(Sender.Tag)).Last;
end;

procedure addParamsClick(Sender: TButton);
var mDataSet: TDataSet;
begin
  mDataSet := TDataSet(IntToObj(Sender.Tag));
  mDataSet.Append;
end;

procedure ShowDoc2(Sender: TButton);
var
 mDataSet:TDataSet;
 mListBox: TListBox;
 mObjSpace: TNxCustomObjectSpace;
 mCode, mOrdNumber, mPeriodCode, mTempstr:string;
 mList:TStringList;
begin
  mDataSet := TDataSet(IntToObj(Sender.Tag));
  if not Assigned(mDataSet) then exit;
  mListBox := TListBox(mDataSet.Tag);
  mObjSpace := TNxCustomObjectSpace(mListBox.Items.Objects(mListBox.Items.IndexOf('ObjectSpace')));
  if not Assigned(mObjSpace) then exit;
  //NxShowSimpleMessage(mDataSet.FieldByName('Name').AsString,nil);
  mTempstr:=mDataSet.FieldByName('Name').AsString;
  mCode:=NxTrapStr(mTempstr,'-');
  mOrdNumber:=NxTrapStr(mTempstr,'/');
  mPeriodCode:=NxTrapStr(mTempstr,'/');
  //NxShowSimpleMessage('Řada '+mCode+' pořadí '+mOrdNumber+' období '+mPeriodCode,nil);
  if not(NxIsBlank(mCode)) and not(NxIsBlank(mOrdNumber)) and not(NxIsBlank(mPeriodCode)) then begin
    mList:=TStringList.Create;
    mObjSpace.SQLSelect(Format('Select ri.id from receivedinvoices ri left join docqueues dq on dq.id=ri.docqueue_id left join periods p on p.id=ri.period_id where dq.code=''%s'' and ri.ordnumber=%s and p.code=''%s'' ',[mCode,mOrdNumber,mPeriodCode]),mList);
    if mlist.Count=0 then NxShowSimpleMessage('Nepodařilo se dohledat doklad s číslem '+mDataSet.FieldByName('Name').AsString,nil) else
    ShowDynForm('PPC2EX0BUJD13ACP03KIU0CLP4', NxCreateContext(mObjSpace), nil, nil, False,'QueryByUserDynSQLCondition;A.ID = ' +  QuotedStr(mList.Strings[0]));
  end;
end;




procedure addFromClick(Sender: TButton);
var mDataSet: TDataSet;
  mStorecardID: string;
  mSQL: string;
  mListBox: TListBox;
  mObjSpace: TNxCustomObjectSpace;
  mTmpDts: TDataset;
begin
  mDataSet := TDataSet(IntToObj(Sender.Tag));
  if not Assigned(mDataSet) then exit;
  mListBox := TListBox(mDataSet.Tag);
  mObjSpace := TNxCustomObjectSpace(mListBox.Items.Objects(mListBox.Items.IndexOf('ObjectSpace')));
  if not Assigned(mObjSpace) then exit;
  mStorecardID := GetSCIDFromVisualRoll;
  if not NxIsEmptyOID(mStorecardID) then begin
    mTmpDts := TMemoryDataSet.Create(nil);
    try
      mSQL := 'Select PAR.ID as ID, PAR.Name as Name, PAR.Code as Posindex, PAR.X_Price as Cena, Par.X_Date as Datum, Par.X_Description as Popis' +
        ' from DefRollData PAR where PAR.CLSID=' + QuotedStr('PZJCFXRR0XS4LCF43NDLLXSB4W') + ' and X_Rel_def='+QuotedStr(cRelDef)+' order by PAR.code';
      mObjSpace.SQLSelect2(mSQL, mTmpDts);
      if mTmpDts.Active then begin
        mTmpDts.First;
        while not mTmpDts.Eof do begin
          if not ParamExists(mDataset, mTmpDts.FieldByName('Property_ID').asstring) then begin
            mDataSet.Append;
            mDataSet.FieldByName('PosIndex').AsString := mTmpDts.FieldByName('PosIndex').asString;
            //mDataSet.FieldByName('StorecardType_ID').AsString := mTmpDts.FieldByName('StorecardType_ID').asString;
            //mDataSet.FieldByName('Property_ID').AsString := mTmpDts.FieldByName('Property_ID').asString;
            //mDataSet.FieldByName('RollValue').AsString := mTmpDts.FieldByName('RollValue').asString;
            mDataSet.Post;
          end;
          mTmpDts.Next;
        end;
      end;
    finally
      mTmpDts.free;
    end;
  end;
end;

function ParamExists(ADts: TDataset; APropertyID: string): Boolean;
begin
  result := false;
  ADts.First;
  while not ADts.Eof do begin
    if ADts.FieldByName('Property_ID').AsString = APropertyID then begin
      result := true;
      exit;
    end;
    ADts.Next;
  end;
end;

function GetSCIDFromVisualRoll: string;
var
  mRoll: Variant;
  mOLE: Variant;
begin
  mOLE := GetAbraOLEApplication;
  mRoll := mOLE.GetRoll('S3WZQKDB5FDL342M01C0CX3FCC', 1);
  result := '0000000000';
  result := mRoll.SelectDialog2(True, result);
  mOLE := nil;
end;

procedure delPackagesClick(Sender: TButton);
var mDataSet: TDataSet;
begin
  mDataSet := TDataSet(IntToObj(Sender.Tag));
  try
    mDataSet.Edit;
  except end;
  mDataSet.FieldByName('MarkForDelete').AsBoolean := True;
  mDataSet.Post;
  mDataSet.Refresh;
end;

procedure actLSEditExecute(Sender: TAction);
var mSite: TSiteForm;
  mListBox: TListBox;
begin
  mSite := NxFindSiteForm(Sender);
  if Sender.Tag = -1 then begin
    NxShowMessage(Application.Title, 'Nemáte oprávnění editace', mdInformation, False, mSite.GetSiteAppForm);
    Exit;
  end;
  mListBox := TListBox(NxFindChildControl(mSite, 'lbxComponents'));
  TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSEdit'))).Enabled := False;
  TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSRefresh'))).Enabled := False;
  TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSShowDoc'))).Enabled := False;
  TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSSave'))).Visible := True;
  TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSCancel'))).Visible := True;
  TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSSave'))).Enabled := True;
  TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSCancel'))).Enabled := True;

  setParamsEnabled(TWinControl(mListBox.Items.Objects(mListBox.Items.IndexOf('tabParams'))), True);
end;

procedure dsParamsFilterRecord(DataSet: TDataSet; var Accept: Boolean);
var mListBox: TListBox;
  mDate: TDate;
begin
  Accept := not DataSet.FieldByName('MarkForDelete').AsBoolean;
end;

procedure actLSSaveExecute(Sender: TAction);
var mSite: TSiteForm;
  mListBox: TListBox;
begin
  if Sender.Enabled then begin
    mSite := NxFindSiteForm(Sender);
    mListBox := TListBox(NxFindChildControl(mSite, 'lbxComponents'));
    SaveChanges(mSite, mListBox);
  end;
end;

procedure actLSCancelExecute(Sender: TAction);
var mSite: TSiteForm;
  mListBox: TListBox;
begin
  if Sender.Enabled then begin
    mSite := NxFindSiteForm(Sender);
    mListBox := TListBox(NxFindChildControl(mSite, 'lbxComponents'));
    if NxMessageBox('Potvrzení', 'Opravdu zrušit provedené změny ?', mdConfirm, mdbYesNo, 1, nil, False, mSite.GetSiteAppForm) = mrNo then Exit;
    CancelChanges(mSite, mListBox);
  end;
end;


procedure SaveChanges(aSite: TSiteForm; aListBox: TListBox);
begin
  SaveParamsRelations(aSite);
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSEdit'))).Enabled := True;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSRefresh'))).Enabled := True;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSShowDoc'))).Enabled := True;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSSave'))).Visible := False;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSCancel'))).Visible := False;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSSave'))).Enabled := False;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSCancel'))).Enabled := False;

  setParamsEnabled(TWinControl(aListBox.Items.Objects(aListBox.Items.IndexOf('tabParams'))), False);
  GlobParams.GetOrCreateParam(dtString, 'ParProperty_ID').AsString := '';
  RefreshParams(aSite);
end;

procedure SaveParamsRelations(ASite: TSiteForm);
var mListBox: TListBox;
  mDataSet: TMemoryDataSet;
  mID: string;
  mBO: TNxCustomBusinessObject;
  mMarkForDelete: Boolean;
  mOID: string;
begin
  mOID := TDynSiteForm(ASite).CurrentObject.OID;
  mListBox := TListBox(NxFindChildControl(ASite, 'lbxComponents'));
  mDataSet := TMemoryDataSet(mListBox.Items.Objects(mListBox.Items.IndexOf('dsParams')));
  {if mDataSet.State <> dsBrowse then begin
    if mDataSet.FieldByName('StoreCardType_ID').AsString <> '' then
      mDataSet.Post else mDataSet.Cancel;
  end;}
  mDataSet.Filtered := False;
  try
    mDataSet.DisableControls;
    try
      mDataSet.First;
      while not mDataSet.Eof do begin
        mID := mDataSet.FieldByName('ID').AsString;
        mMarkForDelete := mDataSet.FieldByName('MarkForDelete').AsBoolean;
        if ((not NxIsEmptyOID(mID)) and (mMarkForDelete)) then begin // Bolo to tam a ma sa to vymazat
          mBO := ASite.BaseObjectSpace.CreateObject('PZJCFXRR0XS4LCF43NDLLXSB4W'); // můj BO na vazby
          try
            mBO.Load(mID, nil);
            mBO.Delete;
          finally
            mBO.Free;
          end;
        end;
        if not (mMarkForDelete) then begin //Bude se vytvaret nebo upravovat...
          mBO := ASite.BaseObjectSpace.CreateObject('PZJCFXRR0XS4LCF43NDLLXSB4W');
          try
            if NxIsEmptyOID(mID) then begin
              mBO.New;
              mBO.Prefill;
            end else
              mBO.Load(mID, nil);

            GlobParams.GetOrCreateParam(dtString, 'ParProperty_ID').AsString := '';
            //GlobParams.GetOrCreateParam(dtString, 'ParStorecardType_ID').AsString := '';

            mBO.SetFieldValueAsString('X_Value_ID', mOID);
            //mBO.SetFieldValueAsString('X_StorecardType_ID', mDataSet.FieldByName('StorecardType_ID').AsString);
            //mBO.SetFieldValueAsString('X_Vrstva_ID', mDataSet.FieldByName('Property_ID').AsString);
            mBO.SetFieldValueAsString('Code', mDataSet.FieldByName('PosIndex').AsString);
            mBO.SetFieldValueAsString('Name', mDataSet.FieldByName('Name').AsString);
            mBO.SetFieldValueAsString('X_Description', mDataSet.FieldByName('Popis').AsString);
            mBo.SetFieldValueAsDateTime('X_Date',mDataSet.FieldByName('ValueDate').AsDateTime);
            //mbo.SetFieldValueAsBoolean('X_Dilensky', mDataSet.FieldByName('X_dilensky').AsBoolean);
            mbo.SetFieldValueAsFloat('X_Price', mDataSet.FieldByName('Cena').AsFloat);
            //mbo.SetFieldValueAsFloat('X_tloustka_m', mDataSet.FieldByName('X_tloustka_m').AsFloat);
            mBO.SetFieldValueAsString('X_rel_def', cRelDef);
            mBO.Save;
          finally
            mBO.Free;
          end;
        end;
        mDataSet.Next;
      end;
    finally
      mDataSet.EnableControls;
    end;
  finally
    mDataSet.Filtered := True;
  end;
end;

procedure CancelChanges(aSite: TSiteForm; aListBox: TListBox);
begin
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSEdit'))).Enabled := True;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSRefresh'))).Enabled := True;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSShowDoc'))).Enabled := True;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSSave'))).Visible := False;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSCancel'))).Visible := False;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSSave'))).Enabled := False;
  TAction(aListBox.Items.Objects(aListBox.Items.IndexOf('actLSCancel'))).Enabled := False;

  setParamsEnabled(TWinControl(aListBox.Items.Objects(aListBox.Items.IndexOf('tabParams'))), False);
  GlobParams.GetOrCreateParam(dtString, 'ParProperty_ID').AsString := '';
  RefreshParams(aSite);
end;

procedure RefreshParams(ASite: TSiteForm);
var mListBox: TListBox;
  i: Integer;
  mDataSet: TMemoryDataSet;
  mSQL: string;
  mResult: TDataset;
  mOID: string;
  pgcDataViews: TPageControl;
  mSQLGetAllParams: string;
begin
  mSQLGetAllParams := 'Select PAR.ID as ID,' +
    ' PAR.Name as Name, ' +
    ' PAR.Code as PosIndex, PAR.X_Price as Cena, Par.X_Date as Datum, Par.X_Description as Popis ' +
    ' from DefRollData PAR ' +
    ' where PAR.CLSID=' + QuotedStr('PZJCFXRR0XS4LCF43NDLLXSB4W') + ' and PAR.X_Value_ID=%s order by PAR.Code';

  mListBox := TListBox(NxFindChildControl(ASite, 'lbxComponents'));
  if mListBox = nil then Exit;
  i := mListBox.Items.IndexOf('dsParams');
  if i = -1 then Exit;
  mDataSet := TMemoryDataSet(mListBox.Items.Objects(i));
  mDataSet.EmptyTable;
  if TDynSiteForm(ASite).CurrentObject = nil then Exit;

  pgcDataViews := TPageControl(ASite.FindComponent('pgcDynamic'));
  if pgcDataViews = nil then Exit;
  if pgcDataViews.ActivePage <> TTabSheet(pgcDataViews.FindChildControl('tabParams')) then Exit;

  TLabel(mListBox.Items.Objects(mListBox.Items.IndexOf('lblParamsInfoName'))).Caption :=
    TDynSiteForm(ASite).CurrentObject.GetFieldValueAsString('Name');

  mOID := TDynSiteForm(ASite).CurrentObject.OID;
  mSQL := Format(mSQLGetAllParams, [QuotedStr(mOID)]);
  mResult := TMemoryDataSet.Create(nil);
  mAfterInsertActive := false;
  try
    ASite.BaseObjectSpace.SQLSelect2(mSQL, mResult);
    mDataSet.DisableControls;
    if mResult.Active then begin
      mResult.First;
      while not mResult.eof do begin
        mCanLookup := false;
        mDataSet.Append;
        mDataSet.FieldByName('ID').AsString := mResult.FieldByName('ID').AsString;
        //mDataSet.FieldByName('StorecardType_ID').AsString := mResult.FieldByName('StorecardType_ID').AsString;
        //GetCached(mCacheStorecardTypes, mResult.FieldByName('StorecardType_ID').AsString, mResult.FieldByName('StorecardType_Name').AsString);
        mDataSet.FieldByName('Name').AsString := mResult.FieldByName('Name').AsString;
        mDataSet.FieldByName('Popis').AsString := mResult.FieldByName('Popis').AsString;
        //GetCached(mCachePropertyNames, mResult.FieldByName('Property_ID').AsString, mResult.FieldByName('Property_Name').AsString);
        //mDataSet.FieldByName('RollValue').AsString := mResult.FieldByName('RollValue').AsString;
        //GetCached(mCacheRollValues, mResult.FieldByName('RollValue').AsString, mResult.FieldByName('RollValue_Name').AsString);
        //mDataSet.FieldByName('DataType').AsInteger := mResult.FieldByName('DataType').AsInteger;
        mDataSet.FieldByName('PosIndex').AsString := mResult.FieldByName('PosIndex').AsString;
        mDataSet.FieldbyName('Cena').AsFloat := mResult.FieldByName('Cena').AsFloat;
        mDataset.FieldByName('ValueDate').AsDateTime:=mResult.FieldByName('Datum').AsFloat;
        //mDataSet.FieldbyName('X_tloustka_m').AsFloat := mResult.FieldByName('X_tloustka_m').AsFloat;
        //if mResult.FieldByName('X_dilensky').AsString='A' then  mDataSet.FieldByName('X_dilensky').AsBoolean := true;
        mCanLookup := true;
        mDataSet.Post;
        mResult.Next;
      end;
    end;
  finally
    mDataSet.EnableControls;
    mDataSet.First;
    mResult.Free;
    mCanLookup := true;
    mAfterInsertActive := true;
    GlobParams.GetOrCreateParam(dtString, 'ParProperty_ID').AsString := '';
  end;
end;

//přidá záznam do Cache, pokud je již obsažen, vrátí jeho hodnotu

function GetCached(var ACache: TStrings; AID, AName: string): string;
var mIndex: Integer;
begin
  result := '';
  if not Assigned(ACache) then exit;
  mIndex := ACache.IndexOfName(AID);
  if mIndex = -1 then begin
    if (AID <> '') and (AName <> '') then
      ACache.Add(AID + '=' + AName)
  end else
    result := ACache.ValueFromIndex[mIndex];
end;

// Vrací názvy hodnot

procedure dsParamsCalc(DataSet: TDataSet);
var mObjSpace: TNxCustomObjectSpace;
  mBO: TNxCustomBusinessObject;
  mListBox: TListBox;
  mStorecardTypeID, mPropertyID, mRollValue: string;
  mSQL: string;
  mDts: TDataset;
  mStorecardTypeName, mPropertyName, mRollValueName: string;
begin
  if mCanLookup then begin
    mListBox := TListBox(DataSet.Tag);
    mObjSpace := TNxCustomObjectSpace(mListBox.Items.Objects(mListBox.Items.IndexOf('ObjectSpace')));

   { //typ karty
    try
      mStorecardTypeID := DataSet.FieldByName('StoreCardType_ID').AsString;
      GlobParams.GetOrCreateParam(dtString, 'ParStoreCardType_ID').AsString := mStorecardTypeID;
      if not NxIsEmptyOID(mStorecardTypeID) then begin
        mStorecardTypeName := GetCached(mCacheStorecardTypes, mStorecardTypeID, '');
        if mStorecardTypeName = '' then begin
          mBO := mObjSpace.CreateObject(cBOSCTypeCLSID);
          try
            mBO.Load(mStorecardTypeID, nil);
            DataSet.FieldByName('StoreCardType_ID_Name').AsString := mBO.GetFieldValueAsString('Name');
          finally
            mBO.Free;
          end;
        end else DataSet.FieldByName('StoreCardType_ID_Name').AsString := mStorecardTypeName;
      end else
        DataSet.FieldByName('StoreCardType_ID_Name').AsString := '';
    except
      DataSet.FieldByName('StoreCardType_ID_Name').AsString := '?';
    end; }

    //vlastnost karty
    try
      mPropertyID := DataSet.FieldByName('Property_ID').AsString;
      GlobParams.GetOrCreateParam(dtString, 'ParProperty_ID').AsString := mPropertyID;
      if not NxIsEmptyOID(mPropertyID) then begin
        mPropertyName := GetCached(mCachePropertyNames, mPropertyID, '');
        if mPropertyName = '' then begin
          mBO := mObjSpace.CreateObject(cBOPropertyNameCLSID);
          try
            mBO.Load(mPropertyID, nil);
            DataSet.FieldByName('Property_ID_Name').AsString := mBO.GetFieldValueAsString('X_VALUE_' + mLang);
          finally
            mBO.Free;
          end;
        end else DataSet.FieldByName('Property_ID_Name').AsString := mPropertyName;
      end else
        DataSet.FieldByName('Property_ID_Name').AsString := '';
    except
      DataSet.FieldByName('Property_ID_Name').AsString := '?';
    end;

    //hodnota vlastnos
  end;
end;

procedure scNameGetColumnReadOnly(Sender: TNxMultiGridCustomColumn; var AReadOnly: Boolean);
var mDataSet: TDataSet;
begin
  mDataSet := Sender.Grid.DataSource.DataSet;
  AReadOnly := False;

  //if (Sender.Name = 'gcStoreCardType_ID_Name') then
  //  AReadOnly := True;

  if (Sender.Name = 'gcProperty_ID_Name') then
    AReadOnly := True;

  if (Sender.Name = 'gcRollValue_Name') then
    AReadOnly := True;
end;

procedure pgcDataViewsChange(Sender: TPageControl);
begin
  RefreshParams(NxFindSiteForm(Sender));
end;

procedure pgcDataViewsChanging(Sender: TPageControl;
  var AllowChange: Boolean);
var mSite: TSiteForm;
  i: Integer;
begin
  if (AllowChange) then begin
    mSite := NxFindSiteForm(Sender);
    AllowChange := IsPossibilityEndParams(mSite);
  end;
end;

procedure CheckParamsIsSave(ASite: TSiteForm);
var mAllowChange: Boolean;
begin
  mAllowChange := IsPossibilityEndParams(ASite);
  if not mAllowChange then Abort;
end;

function IsPossibilityEndParams(ASite: TSiteForm): Boolean;
var i: Integer;
  mListBox: TListBox;
begin
  Result := True;
  mListBox := TListBox(NxFindChildControl(aSite, 'lbxComponents'));
  if not (TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSEdit'))).Enabled) then begin
    i := NxMessageBox('Potvrzení', 'Uložit změny ?', mdConfirm, mdbYesNoCancel, 1, nil, False, aSite.GetSiteAppForm);
    try
      try
        if i = mrYes then
          Result := true;
        if Result then
          case i of
            mrYes: SaveChanges(aSite, mListBox);
            mrNo: CancelChanges(aSite, mListBox);
            mrCancel: Result := False;
          end;
      except
        Result := False;
      end;
    finally
      Result := TAction(mListBox.Items.Objects(mListBox.Items.IndexOf('actLSEdit'))).Enabled;
    end;
  end;
end;

Procedure actLSShowdocExecute(sender :TButton);
var
 mDataSet:TDataSet;
 mListBox: TListBox;
 mObjSpace: TNxCustomObjectSpace;
 mCode, mOrdNumber, mPeriodCode, mTempstr:string;
 mList:TStringList;
begin
  mDataSet := TDataSet(IntToObj(Sender.Tag));
  if not Assigned(mDataSet) then exit;
  mListBox := TListBox(mDataSet.Tag);
  mObjSpace := TNxCustomObjectSpace(mListBox.Items.Objects(mListBox.Items.IndexOf('ObjectSpace')));
  if not Assigned(mObjSpace) then exit;
  //NxShowSimpleMessage(mDataSet.FieldByName('Name').AsString,nil);
  mTempstr:=mDataSet.FieldByName('Name').AsString;
  mCode:=NxTrapStr(mTempstr,'-');
  mOrdNumber:=NxTrapStr(mTempstr,'/');
  mPeriodCode:=NxTrapStr(mTempstr,'/');
  //NxShowSimpleMessage('Řada '+mCode+' pořadí '+mOrdNumber+' období '+mPeriodCode,nil);
  if not(NxIsBlank(mCode)) and not(NxIsBlank(mOrdNumber)) and not(NxIsBlank(mPeriodCode)) then begin
    mList:=TStringList.Create;
    mObjSpace.SQLSelect(Format('Select ri.id from receivedinvoices ri left join docqueues dq on dq.id=ri.docqueue_id left join periods p on p.id=ri.period_id where dq.code=''%s'' and ri.ordnumber=%s and p.code=''%s'' ',[mCode,mOrdNumber,mPeriodCode]),mList);
    if mlist.Count=0 then NxShowSimpleMessage('Nepodařilo se dohledat doklad s číslem '+mDataSet.FieldByName('Name').AsString,nil) else
    ShowDynForm('PPC2EX0BUJD13ACP03KIU0CLP4', NxCreateContext(mObjSpace), nil, nil, False,'QueryByUserDynSQLCondition;A.ID = ' +  QuotedStr(mList.Strings[0]));
  end;
end;

procedure actLSRefreshExecute(Sender: TAction);
begin
  RefreshParams(NxFindSiteForm(Sender));
end;

procedure dsParamsAfterInsert(DataSet: TDataSet);
var mPosIndex: string;
begin
  if mAfterInsertActive then begin
    //DataSet.FieldByName('DataType').AsInteger := 4;
    DataSet.FieldByName('MarkForDelete').AsBoolean := false;
    mPosIndex := GetPosIndex(DataSet);
    DataSet.Edit;
    if DataSet.State in [dsInsert, dsEdit] then
      DataSet.FieldByName('PosIndex').AsString := mPosIndex;
  end;
end;

function GetPosIndex(ADataset: TDataset): string;
var mPosInt: Integer;
  mPosStr: string;
  mHigh: Integer;
  mPrevRecord: string;
begin
  result := '';
  mHigh := 0;
  mPrevRecord := ADataSet.GetBookmark;
  ADataSet.DisableControls;
  try
    ADataset.First;
    while not ADataset.Eof do begin
      if TryStrToInt(ADataset.FieldByName('PosIndex').asString, mPosInt) then begin
        if mPosInt > mHigh then mHigh := mPosInt;
      end;
      ADataset.Next;
    end;
  finally
    ADataset.EnableControls;
    if mPrevRecord <> '' then begin
      ADataSet.GoToBookmark(mPrevRecord);
      ADataSet.FreeBookmark(mPrevRecord);
    end;
    mPrevRecord := ''
  end;
  result := NxPadL(IntToStr(mHigh + 1), 2, '0');
end;



Procedure addfirm (Sender:TObject);
var
 mSite:TSiteForm;
 mList:TStringList;
 mFirm_ID:String;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mList);
 GetFirm(mSite,mFirm_ID);
 if not(NxIsEmptyOID(mFirm_ID)) and (mlist.Count>0) then begin
     //NxShowSimpleMessage(IntToStr(mList.count-1),mSite);
     CreateRelation(msite,mList,mFirm_ID,cRelDef,cBOPropertyCLSID);

     NxShowSimpleMessage('Hotovo',mSite);
 end;
end;

Function GetFirm(var ASite : TSiteform; var aFirm_ID : string):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
begin
if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 180;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Firma';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Firma:';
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

    mCbMaterialComposition.ClassID:= 'O3OWQQYWYJCL3J0B01K0LEIOE0';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 125;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:=aFirm_ID;
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 45;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 45;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aFirm_ID:=mCbMaterialComposition.DataText;

        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

function CreateRelation(var asite:TSiteForm;var aList:TStringList;var aFirm_ID,aRelDef,aBOPropertyNameCLSID: string):Boolean;
var
 mBO:TNxCustomBusinessObject;
 i:integer;
 mStr:string;
 mList:TStringList;
begin
 for i:=0 to aList.count-1 do begin
     mList:=TStringList.Create;
     asite.BaseObjectSpace.SQLSelect(format('select max(X_posindex) from defrolldata where X_value_id=''%s'' and clsid=''%s'' and X_Rel_def=''%s'' ',[aList.strings[i],aBOPropertyNameCLSID,aRelDef]),mList);
     if NxIBStrToFloat(mlist.Strings[0])=0 then mStr:='01';
     if NxIBStrToFloat(mlist.Strings[0])>0 then mStr:=AnsiRightStr('00'+IntToStr(StrToInt(mlist.Strings[0])+1),2);
     mlist.Free;
     mBO:=asite.BaseObjectSpace.CreateObject(aBOPropertyNameCLSID);
     mbo.New;
     mBO.SetFieldValueAsString('X_Value_ID',aList.strings[i]);
     mBO.SetFieldValueAsString('X_Firm_ID', aFirm_ID);
     mBO.SetFieldValueAsString('X_PosIndex', mStr);
     mBO.SetFieldValueAsString('X_rel_def', aRelDef);
     mbo.save;
     mbo.free;
 end;

end;

Procedure ConnectInvoice(Sender: TComponent;index:integer);
var
 mSite:TSiteForm;
 mOLEApp, mAgenda, mSelected: Variant;
 mInvoice_ID,mSelected_ID:string;
 mInvoiceBO, mBO, mNakladBO:TNxCustomBusinessObject;
 mDescription, mPosIndex:String;
 mResult:integer;
 mAmount:Extended;
 mList:TStringList;
begin
  mSite:=TComponent(Sender).DynSite;
  mBO:=TDynSiteForm(mSite).CurrentObject;
    if Assigned(mBO) then begin
    mOLEApp := GetAbraOLEApplication;
    mSelected := GetAbraOLEStrings;
    mAgenda := mOLEApp.GetAgenda('PPC2EX0BUJD13ACP03KIU0CLP4');
    mSelected_ID := mAgenda.SingleSelect2('', '');
            if mSelected_ID <> '' then begin
              mInvoice_ID :=  mSelected_ID;
            end;
              if not(NxIsEmptyOID(mInvoice_ID)) then begin
                 mInvoiceBO:=msite.BaseObjectSpace.CreateObject(Class_ReceivedInvoice);
                 mInvoiceBO.Load(mInvoice_ID,nil);
                 mAmount:=mInvoiceBO.GetFieldValueAsFloat('LocalAmountWithoutVAT');
                 GetData(msite,mInvoiceBO.DisplayName,mDescription,mAmount,mResult);
                 if mResult=1 then begin
                   mList:=TStringList.Create;
                   msite.BaseObjectSpace.SQLSelect(format('select max(Code) from defrolldata where X_value_id=''%s'' and clsid=''%s'' and X_Rel_def=''%s'' ',[mBO.OID,'PZJCFXRR0XS4LCF43NDLLXSB4W',cRelDef]),mList);
                   if NxIBStrToFloat(mlist.Strings[0])=0 then mPosIndex:='01';
                   if NxIBStrToFloat(mlist.Strings[0])>0 then mPosIndex:=AnsiRightStr('00'+IntToStr(StrToInt(mlist.Strings[0])+1),2);
                   mList.Free;
                   mNakladBO:=msite.BaseObjectSpace.CreateObject('PZJCFXRR0XS4LCF43NDLLXSB4W');
                   mNakladBO.new;
                   mNakladBO.prefill;
                   mNakladBO.SetFieldValueAsString('X_Value_ID', mBO.OID);
                   mNakladBO.SetFieldValueAsString('Code', mPosIndex);
                   mNakladBO.SetFieldValueAsString('X_PosIndex',mPosIndex);
                   mNakladBO.SetFieldValueAsString('Name', mInvoiceBO.DisplayName);
                   mNakladBO.SetFieldValueAsString('X_Description', mDescription);
                   mNakladBO.SetFieldValueAsDateTime('X_Date',mInvoiceBO.GetFieldValueAsDateTime('DocDate$Date'));
                   mNakladBO.SetFieldValueAsFloat('X_Price', mAmount);
                   mNakladBO.SetFieldValueAsString('X_rel_def', cRelDef);
                   mNakladBO.Save;
                   mNakladBO.free;
                   //NxShowSimpleMessage(mInvoiceBO.DisplayName+' '+mDescription+' '+FloatToStr(mAmount),msite);
                 end;
                 mInvoiceBO.Free;
                 TDynSiteForm(mSite).RefreshData;
                 TDynSiteForm(mSite).ActiveDataSet.SeekID(mBO.OID);

              end;

    end;
end;

function GetData(var bSite:TSiteForm; var aName, aPopis:string;var aAmount:Extended;  var  aResult:Integer):Boolean;
var
 mForm: TForm;
 mEd:TEdit;
 mNumEd1:TNumEdit;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
begin
 Result:=False;
  if bSite <> nil then begin
    mForm:= TForm.Create(BSite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 300;
    mForm.Height:= 125;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje k faktuře '+aName+':';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Popis:';
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mEd := TEdit.Create(mForm);
    mEd.Left := 125;
    mEd.Top := 10;
    mEd.Width := 150;
    mEd.Text := aPopis;
    mEd.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Částka:';
    mLabel.Top := 35;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;


    mNumEd1 := TNumEdit.Create(mForm);
    mNumEd1.Left := 125;
    mNumEd1.Top := 35;
    mNumEd1.Width := 80;
    mNumEd1.DecimalPlaces:=2;
    mNumEd1.Value := aAmount;
    mNumEd1.Parent := mForm;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 60;
    mButOk.Left := 80;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 60;
    mButCancel.Left := 160;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(BSite);
    aResult:=mResult;
    if mResult = 1 then begin
        aPopis:=mEd.Text;
        aAmount:=mNumEd1.Value;
        Result:=true;
    end;
  end;
end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Připojení FP';
  mAction.Items.Add('Připojí fakturu přijatou');
  mAction.Hint := 'Provede připojení faktury a založení vazby';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ConnectInvoice;
end;



begin
end.
