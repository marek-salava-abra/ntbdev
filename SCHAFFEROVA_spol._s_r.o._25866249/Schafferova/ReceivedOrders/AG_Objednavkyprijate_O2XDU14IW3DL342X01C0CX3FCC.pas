uses
  '_Books_803.uScOLEFunc', '_Books_803.uScFunc', '_Books_803.uScFuncOS', '_Books_803.uScDialog',
  'ReceivedOrders.BOOK', '_Books_803.uScPersistParam';

var
  gOID: String;
  gSite: TSiteForm;

procedure OnExecuteList(Sender: TObject; Index: integer);
var
  mSite: TDynSiteForm;
  mO: TNxHeaderBusinessObject;
  mORow: TNxCustomBusinessObject;
  ss, ss2: TStringlist;
  i: Integer;
  s: String;
  dtRows: TNxObjectDataSet;
begin
  mSite := TDynSiteForm(NxFindSiteForm(TComponent(Sender)));
  if not mSite.Edit then begin
    SimpleMessageII(mSite, mtInformation, 'Nastavování transportních parametrů lze pouze na rozeditovaném dokladu.');
    Exit;
  end;
  mO := TNxHeaderBusinessObject(mSite.CurrentObject);
  ss := TStringList.Create;
  ss2 := TStringList.Create;
  case Index of
    0:try
        for i:=0 to mO.Rows.Count-1 do begin
          mORow := mO.Rows.BusinessObject[i];
          s := 'Row_ID=' + mORow.GetFieldValueAsString('ID') + ';' +
               'StoreCard_ID=' + mORow.GetFieldValueAsString('StoreCard_ID') + ';' +
               'Quantity=' + FloatToStr(mORow.GetFieldValueAsFloat('Quantity')) + ';' +
               'UnitPrice=' + FloatToStr(mORow.GetFieldValueAsFloat('UnitPrice')) + ';' +
               'QUnit=' + mORow.GetFieldValueAsString('QUnit') + ';' +
               'X_Params=' + NxSearchReplace(mORow.GetFieldValueAsString('X_Params'), ';', '+', [srAll]) + ';' +
               'DeliveryDate$DATE=' + FloatToStr(mORow.GetFieldValueAsDateTime('DeliveryDate$DATE'));
          ss.Add(s);
        end;
        s := ExecuteDLL(mSite.BaseObjectSpace, 'DLLFillingTransport.dll', ss.Text);
        ss.Text := s;
        if ss.Values['Result'] = 'OK' then begin
          for i:=0 to mO.Rows.Count-1 do begin
            ss2.Text := NxSearchReplace(ss[i], ';', #13#10, [srAll]);
            mORow := mO.Rows.BusinessObject[i];
            mORow.SetFieldValueAsString('X_Params', ss2.Values['X_Params']);
          end;
          dtRows := TNxObjectDataSet(GetCurrentRowDataset(mSite));
          if Assigned(dtRows) then
            dtRows.RefreshAndRestoreLastSelectedItem;
        end;
      finally
        ss.Free;
        ss2.Free;
      end;
  end;
end;

procedure OnExecuteList2(Sender: TObject; Index: integer);
var
  mSite: TDynSiteForm;
  mO: TNxHeaderBusinessObject;
  ss: TStringlist;
begin
  mSite := TDynSiteForm(NxFindSiteForm(TComponent(Sender)));
  mO := TNxHeaderBusinessObject(mSite.CurrentObject);
  if not Assigned(mO) then
    Exit;
  ss := TStringList.Create;
  case Index of
    0:try
        ss.Values['ReceivedOrder_ID'] := mO.OID;
        ss.Text := ExecuteDLL(mSite.BaseObjectSpace, 'DLL_AuthorizeReclaim.dll', ss.Text);
      finally
        ss.Free;
      end;
  end;
end;

procedure Click(ASender: TButton);
var
  mFile, mNumTruck: String;
  mOLE: Variant;

  function iTypeFormatPrint: Integer;
  var
    mRG: TRadioGroup;
  begin
    Result := 0;
    mRG := TRadioGroup(NxFindChildControl(TForm(ASender.Owner), 'rgPrintFormat'));
    if Assigned(mRG) then
      case mRG.ItemIndex of
        1: Result := 3;
        2: Result := 4;
        3: Result := 8;
      end;
  end;

  function iSavePrintFile(ANumTruck: string): string;
  var
    mDQ: Variant;
    mConstr: Variant;
    mTempFile, mNameReport: string;
    mIDReport: string;
  begin
    Result := '';
    mNameReport := 'Předdodací list pro auta';
    mIDReport := SQLSel(gSite.SiteContext,
      'select ID from Reports where UPPER(Title Collate PXW_CSY) = ''' + AnsiUpperCase(mNameReport) + '''',
      '');
    if mIDReport = '' then begin
      SimpleMessageII(gSite, mtInformation, 'Nenalezen report: ' + mNameReport);
      Exit;
    end;
    case iTypeFormatPrint of
      3: mTempFile := NxGetTempDir + gSite.CompanyCache.GetUserID + mIDReport + '.xls';
      4: mTempFile := NxGetTempDir + gSite.CompanyCache.GetUserID + mIDReport + '.html';
      8: mTempFile := NxGetTempDir + gSite.CompanyCache.GetUserID + mIDReport + '.pdf';
    end;
    mDQ := mOLE.CreateCustomCommand('UFAD5B4B5JXO33PYKXE4HQERZ0');
    mConstr := mDQ.ConstraintByID('ID');
    mConstr.UsedKind := ckSingle;
    mConstr.Value := '''' + gOID + '''';
    mConstr := mDQ.ConstraintByID('NumTruck');
    mConstr.UsedKind := ckSingle;
    mConstr.Value := ANumTruck;
    case iTypeFormatPrint of
      0: mDQ.Print(mIDReport, iTypeFormatPrint, '', '');
      3: mDQ.Print(mIDReport, iTypeFormatPrint, ExtractFileDir(mTempFile), ExtractFileName(mTempFile));
      4: mDQ.Print(mIDReport, iTypeFormatPrint, ExtractFileDir(mTempFile), ExtractFileName(mTempFile));
      8: mDQ.Print(mIDReport, iTypeFormatPrint, ExtractFileDir(mTempFile), ExtractFileName(mTempFile));
    end;
    Result := mTempFile;
  end;
  
begin
  mOLE := GetAbraOLEApplication;
  mNumTruck := Copy(ASender.Name, 8, 2);
  mFile := iSavePrintFile(mNumTruck);
  if FileExists(mFile) then
    NxShellExecute('open', mFile, '', '');
end;

procedure ClickII(ASender: TButton);
var
  mOLE: Variant;
  mDIM: Variant;
  mColl: Variant;
  mData: Variant;
  i, j: Integer;
  mDeleteRow: Boolean;
  mTruck, s, mNewII_OID, mNewBOD_OID, mFirm_ID: String;
  ssPars: TStringList;
  e: Extended;
  mAgend: Variant;
  _ss: Variant;
  
  function iGetParams(AAOID_RowRO: String): String;
  begin
    Result := SQLValue('select X_Params from ReceivedOrders2 where ID = ''' + AAOID_RowRO + '''', '');
  end;
  
  function iGetParam(AAName: String; AADefault: Variant): Variant;
  var
    ms: String;
  begin
    ms := ssPars.Values[AAName];
    if ms = '' then
      Result := AADefault
    else
      case VarType(AADefault) of
        varInteger, varSmallint, varShortInt: Result := StrToInt(ms);
        varBoolean: Result := ms = 'A';
        varDouble, varCurrency, varDate: Result := StrToFloat(ms);
        else Result := ms;
      end;
  end;
  
  procedure iSetStateOnRO;
  var
    mO: TNxHeaderBusinessObject;
    mORow: TNxCustomBusinessObject;
    mRow: Integer;
  begin
    mO := TNxHeaderBusinessObject(gSite.SiteContext.GetObjectSpace.CreateObject('01CPMINJW3DL342X01C0CX3FCC'));
    mO.Load(gOID, nil);
    for mRow:=0 to mO.Rows.Count-1 do begin
      mORow := mO.Rows.BusinessObject(mRow);
      ssPars.Text := NxSearchReplace(mORow.GetFieldValueAsString('X_Params'), '+', #13#10, [srAll]);
      ssPars.Values['State'+mTruck] := '2';
      mORow.SetFieldValueAsString('X_Params', NxSearchReplace(ssPars.Text, #13#10, '+', [srAll]));
    end;
    mO.Save;
  end;

begin
  mTruck := Copy(ASender.Name, 8, 3); //btnButtxxx
  mOLE := GetAbraOLEApplication;
  ssPars := TStringList.Create;
  mOLE.StartTransaction;
  try
    try
      mDIM := mOLE.CreateDocumentImportManager('@ReceivedOrder', '@BillOfDelivery');
      mDIM.AddInputDocument(gOID);
      mDIM.SetParam('DocQueue_ID', '1400000101'); //DL
      mDIM.SetParam('SelectedHeader', gOID);
      mDIM.Execute;
      mColl := mDIM.OutputDocument.ValueByName['ROWS'];
      for i:=mColl.Count-1 downto 0 do begin
        mData := mColl.Item[i];
        ssPars.Text := NxSearchReplace(iGetParams(mData.ValueByName['ProvideRow_ID']), '+', #13#10, [srAll]);
        mFirm_ID := iGetParam('Firm_ID'+mTruck, '');
        if not NxIsEmptyOID(mFirm_ID) then
          mDIM.OutputDocument.ValueByName['Firm_ID'] := mFirm_ID;
        e := iGetParam('Truck'+mTruck, 0.0);
        j := iGetParam('State'+mTruck, 0);
        if mData.ValueByName['Quantity'] < e then
          e := mData.ValueByName['Quantity'];
        if (e > 0) and (j < 2) then
          mData.ValueByName['Quantity'] := e
        else
          mColl.Remove(i);
      end;
      if mColl.Count = 0 then begin
        mOLE.Rollback;
        SimpleMessageII(gSite, mtWarning, 'Pro vybrané auto není k dispozici žádná čerpatelná řádka.');
      end
      else begin
        mNewBOD_OID := mDIM.SaveOutputDocument;

        mDIM := mOLE.CreateDocumentImportManager('@BillOfDelivery', '@IssuedInvoice');
        mDIM.AddInputDocument(mNewBOD_OID);
        mDIM.SetParam('DocQueue_ID', 'D300000101'); //FV
        mDIM.SetParam('SelectedHeader', gOID);
        mDIM.Execute;
        mDIM.OutputDocument.ValueByName['X_Trasa_dopravy_ID'] := 'IO10000101'; //Osobní odběr
        mNewII_OID := mDIM.SaveOutputDocument;

        iSetStateOnRO;
        
        mOLE.Commit;

        mAgend := mOLE.GetAgenda('PLC2EX0BUJD13ACP03KIU0CLP4');
        _ss := mOLE.CreateStrings;
        _ss.Add(mNewII_OID);
        mAgend.ShowSelected(_ss, '');
      end;
    except
      mOLE.Rollback;
      SimpleMessageII(gSite, mtError, 'Chyba: ' + ExceptionMessage);
    end;
  finally
    ssPars.Free;
  end;
end;

procedure OnExecuteList3(Sender: TObject; Index: integer);
var
  mSite: TDynSiteForm;
  mO: TNxHeaderBusinessObject;
  mRO: TNxCustomBusinessObject;
  mColl: TNxCustomBusinessMonikerCollection;
  ss, ss2, ssPars: TStringlist;
  i: Integer;
  mCountTruck: Integer;

  function iPar(AName: String; ADefault: Variant): Variant;
  var
    ms: String;
  begin
    ms := ssPars.Values[AName];
    if ms = '' then
      Result := ADefault
    else
      case VarType(ADefault) of
        varEmpty, varNull: Result := ADefault;
        varInteger, varSmallint, varByte: Result := StrToInt(ms);
        varDouble, varDate: Result := StrToFloat(ms);
        varString, varOleStr: Result := ms;
        varBoolean: Result := UpperCase(ms) = 'A';
        else Result := ms;
      end;
  end;

begin
  mSite := TDynSiteForm(NxFindSiteForm(TComponent(Sender)));
  mO := TNxHeaderBusinessObject(mSite.CurrentObject);
  if not Assigned(mO) then
    Exit;
  ss := TStringList.Create;
  ss2 := TStringList.Create;
  ssPars := TStringList.Create;
  try
    case Index of
      0:begin
        mColl := mO.Rows;
        mRO := nil;
        for i:=0 to mColl.Count-1 do begin
          mRO := mColl.BusinessObject(i);
          if mRO.GetFieldValueAsInteger('Rowtype') = 3 then
            Break;
        end;
        if not Assigned(mRO) then begin
          SimpleMessageII(mSite, mtWarning, 'Nenašel se ani jeden skladový řádek na objednávce.');
          Exit;
        end;
        ssPars.Text := NxSearchReplace(mRO.GetFieldValueAsString('X_Params'), '+', #13#10, [srAll]);
        mCountTruck := iPar('CountTrucks', 0);
        if mCountTruck = 1 then
          if iPar('Truck1', 0.0) = 0 then
            mCountTruck := 0;
        if mCountTruck = 0 then begin
          SimpleMessageII(mSite, mtWarning, 'Objednávka nemá nastavení pro více aut.');
          Exit;
        end;
        ss2.Clear;
        ss2.Add(StrName('PrintFormat'));
        ss2.Add(StrDisplayName('Formát tisku'));
        ss2.Add(StrDataType(cDataType_Enum));
        ss2.Add(StrParamNames('Ukázka (preview);XLS (Excel);HTML (web stránka);PDF'));
        ss.Add(ss2.Text);
        for i:=1 to mCountTruck do begin
          ss2.Clear;
          ss2.Add(StrName('Butt' + IntToStr(i)));
          ss2.Add(StrDisplayName('Pořadí auta: ' + IntToStr(i) + '.'));
          ss2.Add(StrDataType(cDataType_Button));
          ss2.Add(StrButtonClick(@Click));
          ss.Add(ss2.Text);
        end;
        gSite := mSite;
        gOID := mO.OID;
        SetAndSaveParamsII(TForm(mSite.GetSiteAppForm), mSite.SiteContext, ss);
      end;
      1:begin
        mColl := mO.Rows;
        mRO := nil;
        for i:=0 to mColl.Count-1 do begin
          mRO := mColl.BusinessObject(i);
          if mRO.GetFieldValueAsInteger('Rowtype') = 3 then
            Break;
        end;
        if not Assigned(mRO) then begin
          SimpleMessageII(mSite, mtWarning, 'Nenašel se ani jeden skladový řádek na objednávce.');
          Exit;
        end;
        ssPars.Text := NxSearchReplace(mRO.GetFieldValueAsString('X_Params'), '+', #13#10, [srAll]);
        mCountTruck := iPar('CountTrucks', 0);
        if mCountTruck = 1 then
          if iPar('Truck1', 0.0) = 0 then
            mCountTruck := 0;
        if mCountTruck = 0 then begin
          SimpleMessageII(mSite, mtInformation, 'Objednávka nemá nastavení pro více aut.');
          Exit;
        end;
        for i:=1 to mCountTruck do begin
          ss2.Clear;
          ss2.Add(StrName('Butt' + IntToStr(i)));
          ss2.Add(StrDisplayName('Vytvoř fakturu pro auto ' + IntToStr(i) + '.'));
          ss2.Add(StrDataType(cDataType_Button));
          ss2.Add(StrButtonClick(@ClickII));
          ss.Add(ss2.Text);
        end;
        gSite := mSite;
        gOID := mO.OID;
        SetAndSaveParamsII(TForm(mSite.GetSiteAppForm), mSite.SiteContext, ss);
      end;
    end;
  finally
    ss.Free;
    ss2.Free;
    ssPars.Free;
  end;
end;

procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMG: TNxMultiGrid;
  mFieldDef: TFieldDef;
  i, mLayout, mLine, mOrder: Integer;
  mMGColUnitPrice: TNxMultiGridColumn;
  mMGCol: TNxMultiGridColumn;
  b: Boolean;

  procedure iPreparePosition(ALayout, ALine, ARequestPosition: Integer);
  var
    ii: Integer;
  begin
    for ii:=mMG.ColumnCount-1 downto 0 do
      if (mMG.Columns[ii].Layout = ALayout) and (mMG.Columns[ii].Line = ALine) and
        (mMG.Columns[ii].Order >= ARequestPosition) then
        mMG.Columns[ii].Order := mMG.Columns[ii].Order + 1;
  end;

begin
  CreateMultiAction(Self, 'Transport', @OnExecuteList, nil, 'tabDetail');
  CreateMultiAction(Self, 'Tisk transportů'#13#10'Fakturace', @OnExecuteList3, nil, 'tabList', 'Transport');
  CreateMultiAction(Self, 'Úprava rekl. protokolu', @OnExecuteList2, nil, 'tabList');

  if not ExistsUserField('05CPMINJW3DL342X01C0CX3FCC', 'X_OrigDeliveryDate') then
    GetOrCreateField(Self, '05CPMINJW3DL342X01C0CX3FCC', 'X_OrigDeliveryDate', dtDateTime, True, 'Původní datum expedice');
  if True then begin
    mMG := TNxMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdRows'));
    mMG.OnGetCellFontProps := @OnGetCellFontProps;
//    mMG.OnGetBackgroundColor := @OnGetBackgroundColor;
    if Assigned(mMG) then begin
      b := True;
      for i:=mMG.ColumnCount-1 downto 0 do
        if mMG.Columns[i].FieldName = 'DiscountsExcluded' then
          b := False;
      if b then begin
        mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'DiscountsExcluded', ftBoolean, 0, False, 301);
        with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'DiscountsExcluded', False) do begin
          ReadOnly:= False;
          FieldName:= 'DiscountsExcluded';
          FieldKind:= fkData;
        end;
        mMGCol := TNxMultiGridColumn(TNxMultiGridBooleanColumn.Create(mMG.Owner));
        mMGCol.FieldName := 'DiscountsExcluded';
        mMGCol.Caption := 'Beze slevy';
        mMGCol.ReadOnly := False;
        mMGCol.Kind := ckCombo;
        mMGCol.Elastic := True;
        mMGCol.Width := 50;
        mMGCol.Layout := 3;
        mMGColUnitPrice := FindColumnByFieldName2(mMG, mMGCol.Layout, 'QUnit');
        if Assigned(mMGColUnitPrice) then
          mOrder := mMGColUnitPrice.Order + 1
        else
          mOrder := 4;
        mMGCol.Line := 0;
        mMGCol.Order := mOrder;
        iPreparePosition(mMGCol.Layout, mMGCol.Line, mMGCol.Order);
        mMG.AddColumn(mMGCol);

        mMGCol := TNxMultiGridColumn(TNxMultiGridBooleanColumn.Create(mMG.Owner));
        mMGCol.FieldName := 'DiscountsExcluded';
        mMGCol.Caption := 'Beze slevy';
        mMGCol.ReadOnly := False;
        mMGCol.Kind := ckCombo;
        mMGCol.Elastic := True;
        mMGCol.Width := 50;
        mMGCol.Layout := 2;
        mMGColUnitPrice := FindColumnByFieldName2(mMG, mMGCol.Layout, 'QUnit');
        if Assigned(mMGColUnitPrice) then
          mOrder := mMGColUnitPrice.Order + 1
        else
          mOrder := 4;
        mMGCol.Line := 0;
        mMGCol.Order := mOrder;
        iPreparePosition(mMGCol.Layout, mMGCol.Line, mMGCol.Order);
        mMG.AddColumn(mMGCol);

        mMGCol := TNxMultiGridColumn(TNxMultiGridBooleanColumn.Create(mMG.Owner));
        mMGCol.FieldName := 'DiscountsExcluded';
        mMGCol.Caption := 'Beze slevy';
        mMGCol.ReadOnly := False;
        mMGCol.Kind := ckCombo;
        mMGCol.Elastic := True;
        mMGCol.Width := 50;
        mMGCol.Layout := 1;
        mOrder := 3;
        mMGCol.Line := 0;
        mMGCol.Order := mOrder;
        iPreparePosition(mMGCol.Layout, mMGCol.Line, mMGCol.Order);
        mMG.AddColumn(mMGCol);

        mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_OrderPlus', ftBoolean, 0, False, 302);
        with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_OrderPlus', False) do begin
          ReadOnly:= False;
          FieldName:= 'X_OrderPlus';
          FieldKind:= fkData;
        end;
        mMGCol := TNxMultiGridColumn(TNxMultiGridBooleanColumn.Create(mMG.Owner));
        mMGCol.FieldName := 'X_OrderPlus';
        mMGCol.Caption := 'Doobj.';
        mMGCol.ReadOnly := False;
        mMGCol.Kind := ckCombo;
        mMGCol.Elastic := True;
        mMGCol.Width := 50;
        mMGCol.Layout := 3;
        mMGColUnitPrice := FindColumnByFieldName2(mMG, mMGCol.Layout, 'OV');
        if Assigned(mMGColUnitPrice) then
          mOrder := mMGColUnitPrice.Order + 1
        else
          mOrder := 8;
        mMGCol.Line := 1;
        mMGCol.Order := mOrder;
        iPreparePosition(mMGCol.Layout, mMGCol.Line, mMGCol.Order);
        mMG.AddColumn(mMGCol);

        mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_OrderPlusDate', ftDate, 0, False, 303);
        with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_OrderPlusDate', False) do begin
          ReadOnly:= False;
          FieldName:= 'X_OrderPlusDate';
          FieldKind:= fkData;
        end;
        mMGCol := TNxMultiGridColumn(TNxMultiGridDateColumn.Create(mMG.Owner));
        mMGCol.FieldName := 'X_OrderPlusDate';
        mMGCol.Caption := 'Datum doobj.';
        mMGCol.ReadOnly := False;
        mMGCol.Kind := ckText;
        mMGCol.Elastic := True;
        mMGCol.Width := 80;
        mMGCol.Layout := 3;
        mMGColUnitPrice := FindColumnByFieldName2(mMG, mMGCol.Layout, 'OV');
        if Assigned(mMGColUnitPrice) then
          mOrder := mMGColUnitPrice.Order + 2
        else
          mOrder := 9;
        mMGCol.Line := 1;
        mMGCol.Order := mOrder;
        iPreparePosition(mMGCol.Layout, mMGCol.Line, mMGCol.Order);
        mMG.AddColumn(mMGCol);

        mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_OrigDeliveryDate', ftDateTime, 0, False, 304);
        with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_OrigDeliveryDate', False) do begin
          ReadOnly:= False;
          FieldName:= 'X_OrigDeliveryDate';
          FieldKind:= fkData;
        end;
        mMGCol := TNxMultiGridColumn(TNxMultiGridDateColumn.Create(mMG.Owner));
        mMGCol.FieldName := 'X_OrigDeliveryDate';
        mMGCol.Caption := 'Pův.dat.exp.';
        mMGCol.ReadOnly := False;
        mMGCol.Kind := ckText;
        mMGCol.Elastic := True;
        mMGCol.Width := 80;
        mMGCol.Layout := 3;
{        mMGColUnitPrice := FindColumnByFieldName2(mMG, mMGCol.Layout, 'OV');
        if Assigned(mMGColUnitPrice) then
          mOrder := mMGColUnitPrice.Order + 2
        else
          mOrder := 9; }
        mMGCol.Line := 1;
        mMGCol.Order := 10;
        iPreparePosition(mMGCol.Layout, mMGCol.Line, mMGCol.Order);
        mMG.AddColumn(mMGCol);
      end;
    end;
  end;

  if GetValueFromStorageForUserOS('ShowUnitBal', Self.BaseObjectSpace) = 'A' then
    InitSelf_PostHook2(Self);
end;

procedure _AfterNewRec_Hook(Self: TDynSiteForm);
begin
  Self.CurrentObject.SetFieldValueAsBoolean('Confirmed', True);
end;

procedure _CanSaveNow_Hook(Self: TDynSiteForm; var ACanSaveNow: Boolean);
var
  mO: TNxCustomBusinessObject;
begin
  mO := Self.CurrentObject;
  mO.GetMonikerForFieldCode(mO.GetFieldCode('Firm_ID')).BusinessObject.Refresh;
  ACanSaveNow := not NxIsEmptyOID(
    mO.GetMonikerForFieldCode(mO.GetFieldCode('Firm_ID')).BusinessObject.GetFieldValueAsString('X_TypeFirm'));
  if not ACanSaveNow then
//    MessageDlg('Není vyplněn druh firmy na firmě, je třeba ho před uložením dokladu zadat!', mtWarning, [mbOK], 0);
    SimpleMessage(Self.BaseObjectSpace, mtWarning, Self.GetSiteAppForm,
      'Není vyplněn druh firmy na firmě, je třeba ho před uložením dokladu zadat!');
end;

procedure OnGetCellFontProps(Sender: TObject; var AActColumn: TNxMultiGridCustomColumn; var AFont: TFont);
var
  mMG: TNxMultiGrid;
  mRowDS: TNxRowsObjectDataSet;
begin
  mMG := TNxMultiGrid(Sender);
  mRowDS := TNxRowsObjectDataSet(mMG.DataSource.DataSet);
  if not Assigned(mRowDS.ActiveObject) then
    Exit;
//  if mRowDS.ActiveObject = mRowDS.CurrentObject then
//    exit;
//  if not NxIsEmptyOID(mRowDS.CurrentObject.GetFieldValueAsString('X_Claim_ID')) then
    case mRowDS.ActiveObject.GetFieldValueAsInteger('X_TypeOfClaim') of
      0:if Odd(AActColumn.Order) then
        case mRowDS.ActiveObject.GetFieldValueAsInteger('X_RequestTypeOfClaim') of
          0:AFont.Color := clWindowText;
          5,8:AFont.Color := clGreen;
          9:AFont.Color := clBlue;
          else AFont.Color := clRed;
        end;
      0:;
      5,8:AFont.Color := clGreen;
      9:AFont.Color := clBlue;
      else AFont.Color := clRed;
    end;
end;

procedure OnGetBackgroundColor(Sender: TObject; AColumn: TNxMultiGridCustomColumn;
  const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean;
  var ABckColor: TColor);
var
  mMG: TNxMultiGrid;
  mDS: TNxRowsObjectDataSet;
begin
  EXIT;
  mMG := TNxMultiGrid(Sender);
  mDS := TNxRowsObjectDataSet(AColumn.Grid.DataSource.DataSet);
  if not Assigned(mDS.ActiveObject) then
    exit;
  if ASelectedActiveRow then
    exit;
//  if not NxIsEmptyOID(mDS.ActiveObject.GetFieldValueAsString('X_Claim_ID')) then
    case mDS.ActiveObject.GetFieldValueAsInteger('X_TypeOfClaim') of
      0:if Odd(AColumn.Order) then
        case mDS.ActiveObject.GetFieldValueAsInteger('X_RequestTypeOfClaim') of
          0:ABckColor := clWindowText;
          5,8:ABckColor := clGreen;
          9:ABckColor := clBlue;
          else ABckColor := clRed;
        end;
      5,8:ABckColor := clGreen;
      9:ABckColor := clBlue;
      else ABckColor := clRed;
    end;
end;

begin
end.
