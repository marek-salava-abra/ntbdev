uses '.const', 'MATL_functions.fcs';

procedure InitSite_Hook(Self: TSiteForm);
var
  grdRows: TMultiGrid;
  dtRows: TNxRowsObjectDataSet;
  mFieldDef: TFieldDef;
  mCol: TNxMultiGridObjectRollColumn;
  mAction, mAction3: TBasicAction;
  mAction2: TMultiAction;
begin
  mAction:=Self.GetNewAction;
  mAction.Name:='actBODS';
  mAction.Category:='tablist';
  mAction.Caption:='#Generovat dodací listy#';
  mAction.OnExecute:=@GenerateBOD;

  mAction3:=Self.GetNewAction;
  mAction3.Name:='actOutTransf';
  mAction3.Category:='tablist';
  mAction3.Caption:='#Generovat převodky výdej#';
  mAction3.OnExecute:=@GenerateOuts;

  {mAction2:=Self.GetNewMultiAction;
  mAction2.Name:='actSetDispatch';
  mAction2.Category:='tablist';
  mAction2.Caption:='#Nastavit k vyskladnění#';
  mAction2.Items.Add('#Nastavit k vyskladnění#');
  mAction2.Items.Add('#Zrušit k vyskladnění#');
  mAction2.OnExecuteItem:=@SetDispatch;}

  grdRows:=TMultiGrid(Self.FindChildControl('grdRows'));
  if Assigned(grdRows) then begin
    dtRows:=TNxRowsObjectDataSet(grdRows.DataSource.DataSet);
    mFieldDef:= TFieldDef.Create(dtRows.FieldDefs, 'X_Container_ID', ftWideString, 10, False, 300022);
    With mFieldDef.CreateField(dtRows, nil, 'X_Container_ID', False) do begin
      FieldKind:= fkData;
      FieldName:= 'X_Container_ID';
      Alignment:= taLeftJustify;
    end;

    mCol := TNxMultiGridObjectRollColumn.Create(grdRows);
    TNxMultiGridCustomColumn(mCol).Complete:=True;
    TNxMultiGridCustomColumn(mCol).Layout:= 3;
    TNxMultiGridCustomColumn(mCol).Line:= 1;
    TNxMultiGridCustomColumn(mCol).Order:=20;
    TNxMultiGridCustomColumn(mCol).FieldName := 'X_Container_ID';
    TNxMultiGridCustomColumn(mCol).Caption := 'Pouzdro';
    TNxMultiGridCustomColumn(mCol).Name := 'X_Container_ID_3';
    TNxMultiGridCustomColumn(mCol).Width := 100;
    TNxMultiGridCustomColumn(mCol).Elastic:= False;
    mCol.SecurityMask:=2;
    mCol.TextField:='Code';
    grdRows.AddColumn(mCol);
    mCol.ClassID:= Roll_StoreCards;
  end;
end;

procedure GenerateBOD(sender: TComponent);
var
  mOS: TNxCustomObjectSpace;
  i,j: Integer;
  mOrderList: TStringList;
  mHouseRowList, mBrandRowList, mMarketingRowList, mKOMs: TStringList;
  mOrderRows: TNxCustomBusinessMonikerCollection;
  mOrder, mRow, mBO: TNxCustomBusinessObject;
  mNewBODS, mSelectedIds: TStringList;
  mID: String;
begin
  mOS:=sender.Site.BaseObjectSpace;
  mOrderList:=TStringList.Create;
  mKOMs:=TStringList.Create;
  mSelectedIds:=TStringList.Create;

  TDynSiteForm(sender.Site).List.GetSelectedId(mSelectedIds);

  mOS.SQLSelect(
    'select id from docqueues where documenttype = ''RO'' and hidden = ''N'' and code like ''%KOM'''
  ,mKOMs);

  mOS.SQLSelect(
    'SELECT ID FROM RECEIVEDORDERS WHERE CLOSED = ''N'' AND '+
    'docqueue_id not in ('+ListToSQLIn(mKOMs)+') and '+
    'id in ('+ListToSQLIn(mSelectedIds)+') order by docdate$date asc',mOrderList);

  mNewBODS:=TStringList.Create;

  if mOrderList.Count > 0 then begin
    WaitWin.StartProgress('Zpracovávám...','',mOrderList.Count);
    for i:=0 to mOrderList.Count - 1 do begin
      WaitWin.ChangeText('Objednávka: '+IntToStr(i+1)+'/'+IntToStr(mOrderList.Count));
      mHouseRowList:=TStringList.Create;
      mBrandRowList:=TStringList.Create;
      mMarketingRowList:=TStringList.Create;

      mOrder:=mOS.CreateObject(Class_ReceivedOrder);
      mOrder.Load(mOrderList[i], nil);
      mOrderRows:=mOrder.GetLoadedCollectionMonikerForFieldCode(mOrder.GetFieldCode('rows'));
      for j:=0 to mOrderRows.Count - 1 do begin
        mRow:=mOrderRows.BusinessObject[j];
        if (mRow.GetFieldValueAsString('Store_ID') in [cStore001,cStore381,cStore573,cStore476]) then begin
          if ((mRow.GetFieldValueAsString('division_id') = cHouseDiv) or (mRow.GetFieldValueAsString('division_id.parent_id') = cHouseParent)) then begin
            mHouseRowList.Add(mRow.OID);
          end
          else if mRow.GetFieldValueAsString('division_id.parent_id') = cBrandDiv then begin
            mBrandRowList.Add(mRow.OID);
          end;
        end
        else if mRow.GetFieldValueAsString('store_id') = cStore710 then begin
          if  ((mRow.GetFieldValueAsString('division_id') = cHouseDiv) or
              (mRow.GetFieldValueAsString('division_id.parent_id') = cBrandDiv) or
              (mRow.GetFieldValueAsString('division_id.parent_id') = cHouseParent)) then begin
            mMarketingRowList.Add(mRow.OID);
          end;
        end;
      end;

      if mHouseRowList.Count > 0 then begin
        //NxShowSimpleMessage(mOrder.DisplayName + ' House', nil);
        mNewBODS.Add(QuotedStr(ImportManagerF(mOS,mOrder.OID, mHouseRowList, 'House')));
        if NxIsEmptyOID(NxExtractQuotedString(mNewBODS[mNewBODS.Count - 1],'''')) then begin
          mNewBODS.Delete(mNewBODS.Count - 1);
        end;
      end;

      if mBrandRowList.Count > 0 then begin
        //NxShowSimpleMessage(mOrder.DisplayName + ' Brand', nil);
        mNewBODS.Add(QuotedStr(ImportManagerF(mOS,mOrder.OID, mBrandRowList, 'Brand')));
        if NxIsEmptyOID(NxExtractQuotedString(mNewBODS[mNewBODS.Count - 1],'''')) then begin
          mNewBODS.Delete(mNewBODS.Count - 1);
        end;
      end;

      if mMarketingRowList.Count > 0 then begin
        //NxShowSimpleMessage(mOrder.DisplayName, nil);
        mNewBODS.Add(QuotedStr(ImportManagerF(mOS,mOrder.OID, mMarketingRowList, 'Marketing 710')));
        if NxIsEmptyOID(NxExtractQuotedString(mNewBODS[mNewBODS.Count - 1],'''')) then begin
          mNewBODS.Delete(mNewBODS.Count - 1);
        end;
      end;

      mOrder.Free;
      mBrandRowList.Free;
      mHouseRowList.Free;
      mMarketingRowList.Free;
      WaitWin.StepIt;
    end;
    WaitWin.Stop;
  end
  else begin
    NxShowSimpleMessage('Žádné objednávky ke zpracování', nil);
  end;

  mOrderList.Free;
  mKOMs.Free;
  mSelectedIds.Free;

  if mNewBODS.Count > 0 then begin
    for i:=0 to mNewBODS.Count - 1 do begin
      try
        mBO:=mOS.CreateObject(Class_BillOfDelivery);
        mID:= NxExtractQuotedString(mNewBODS[i],'''');
        if not NxIsEmptyOID(mID) then begin
          if not NxIsEmptyOID(
            mOS.SQLSelectFirstAsString('select id from storedocuments where id = '+QuotedStr(mID)+' and documenttype = ''21''','')
          ) then begin
            mBO.Load(mID, nil);
            mBO.PMChangeState(cDefaultPMState);
          end;
        end;
      finally
        mBO.Free;
      end;
    end;
  end;

  if mNewBODS.Count > 0 then begin
    sender.Site.ShowSite(Site_BillOfDeliveries, True, 'QueryByUserDynSQLCondition; A.ID in('+mNewBODS.DelimitedText+')');
  end
  else begin
    NxShowSimpleMessage('Žádné nové dodací listy', nil);
  end;
  mNewBODS.Free;
end;

procedure GenerateOuts(sender: TComponent);
var
  mOS: TNxCustomObjectSpace;
  i,j: Integer;
  mOrderList: TStringList;
  mRowList, mKOMs: TStringList;
  mOrderRows: TNxCustomBusinessMonikerCollection;
  mOrder, mRow, mBO: TNxCustomBusinessObject;
  mNewBODS: TStringList;
  mID, mTargetStore_ID: String;
  mErrors, mReport, mSelectedIDs: TStringList;
begin
  mOS:=sender.Site.BaseObjectSpace;
  mOrderList:=TStringList.Create;
  mKOMs:=TStringList.Create;
  mSelectedIDs:=TStringList.Create;
  mErrors:=TStringList.Create;
  mReport:=TStringList.Create;

  TDynSiteForm(sender.Site).List.GetSelectedId(mSelectedIDs);

  mOS.SQLSelect(
    'select id from docqueues where documenttype = ''RO'' and hidden = ''N'' and code like ''%KOM'''
  ,mKOMs);

  mOS.SQLSelect(
    'SELECT ID FROM RECEIVEDORDERS WHERE CLOSED = ''N'' AND '+
    'docqueue_id in ('+ListToSQLIn(mKOMs)+') and '+
    'id in('+ListToSQLIn(mSelectedIDs)+') order by docdate$date asc',mOrderList);

  mNewBODS:=TStringList.Create;

  WaitWin.StartProgress('Zpracovávám...','',mOrderList.Count);
  for i:=0 to mOrderList.Count - 1 do begin
    WaitWin.ChangeText('Objednávka: '+IntToStr(i+1)+'/'+IntToStr(mOrderList.Count));

    mOrder:=mOS.CreateObject(Class_ReceivedOrder);
    mOrder.Load(mOrderList[i], nil);

    mReport.Add(mOrder.DisplayName);

    mTargetStore_ID:=mOS.SQLSelectFirstAsString(
      'select S.ID from Stores S '+
      'join Firms StoreFirm on StoreFirm.ID = S.X_Customer_ID '+
      'join Firms OrderFirm on OrderFirm.ID = '+QuotedStr(mOrder.GetFieldValueAsString('Firm_ID'))+' '+
      'join FirmOffices StoreOffice on StoreOffice.ID = S.X_FirmOffice_ID '+
      'join FirmOffices OrderOffice on OrderOffice.ID = '+QuotedStr(mOrder.GetFieldValueAsString('FirmOffice_ID'))+' '+
      'where (StoreFirm.ID = OrderFirm.ID or StoreFirm.Firm_ID = OrderFirm.ID) '+
      'and StoreOffice.OfficeUnique_ID = OrderOffice.OfficeUnique_ID'
    ,'');

    mOrderRows:=mOrder.GetLoadedCollectionMonikerForFieldCode(mOrder.GetFieldCode('rows'));
    if not NxIsEmptyOID(mTargetStore_ID) then begin
      mRowList:=TStringList.Create;
      for j:=0 to mOrderRows.Count - 1 do begin
        mRow:=mOrderRows.BusinessObject[j];
        if mRow.GetFieldValueAsString('Store_id') = cStore001 then begin
          mRowList.Add(mRow.OID);
        end;
      end;

      //mReport.Add('Počet řádků k vyskladnění: '+IntToStr(mRowList.Count)+' Cílový sklad: '+mTargetStore_ID);

      mID:='';
      mID:=ImportManagerOT(mOS,mOrderList[i],mRowList,mTargetStore_ID, mReport);
      //NxShowSimpleMessage(mID, nil);

      if not NxIsEmptyOID(mID) then begin
        if ObjectExists(mOS, mID, Class_OutgoingTransfer) then begin
          mNewBODS.Add(mID);
        end
        else begin
          mErrors.Add('Z objednávky '+mOrder.DisplayName+' ('+mOrder.GetFieldValueAsString('firm_id.name')+') nebylo možné vydat žádné řádky.');
        end;
      end
      else begin
        mErrors.Add('Z objednávky '+mOrder.DisplayName+' ('+mOrder.GetFieldValueAsString('firm_id.name')+') nebylo možné vydat žádné řádky.');
      end;
      mRowList.Free;
    end
    else begin
      mErrors.Add(
        'K firmě a provozovně '+mOrder.GetFieldValueAsString('firm_id.name')+' z objednávky '+
        mOrder.DisplayName+' neexistuje napárovaný sklad.'
      );
    end;

    mOrder.Free;
    WaitWin.StepIt;
  end;
  WaitWin.Stop;

  mKOMs.Free;
  mSelectedIDs.Free;

  if mNewBODS.Count > 0 then begin
    sender.Site.ShowSite(Site_OutgoingTransfers, True, 'QueryByUserDynSQLCondition; A.ID in('+ListToSQLIn(mNewBODS)+')');
  end
  else begin
    NxShowSimpleMessage('Žádné nové převodky - výdej', nil);
    //NxShowEditorSite(NxCreateContext(mOS),'Report: '+#13#10+mReport.Text,True);
  end;
  mNewBODS.Free;
  if mErrors.Count > 0 then begin
    NxShowEditorSite(NxCreateContext(mOS),'V tomto procesu byly zpracovávány následující objednávky: '+#13#10+mReport.Text+#13#10+mErrors.Text,True);
  end
  else begin
    if mOrderList.Count > 0 then begin
      NxShowEditorSite(NxCreateContext(mOS),'V tomto procesu byly bez chyb zpracovávány následující objednávky: '+#13#10+mReport.Text,True);
    end;
  end;
  mErrors.Free;
  mReport.Free;
  mOrderList.Free;
end;


function ImportManagerF(AOS: TNxCustomObjectSpace ;AOrder_ID: string; ARowIDS: TStringList; Atype: String): String;
var
  mImportMgr:TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  i: Integer;
  mOutputRows: TNxCustomBusinessMonikerCollection;
  mBO, mRow: TNxCustomBusinessObject;
begin
  mImportMgr:=NxCreateDocumentImportManager(AOS,Class_ReceivedOrder,Class_BillOfDelivery);
  mImportMgr.AddInputDocument(AOrder_ID);
  mInputParams:=TNxParameters.Create;
  mParam:=mInputParams.GetOrCreateParam(dtString,'DocQueue_ID');

  if Atype = 'Marketing 710' then begin
    mParam.AsString:=cBODReklDQ;
  end
  else begin
    mParam.AsString:=cBODDocQueue;
  end;

  mParam:=mInputParams.GetOrCreateParam(dtString,'SelectedHeader');
  mParam.AsString:=mImportMgr.InputDocument.OID;
  mParam:=mInputParams.GetOrCreateParam(dtInteger,'StoreQuantityKind');
  if mImportMgr.InputDocument.GetFieldValueAsBoolean('OnlyWholeOrder') = False then begin
    mParam.AsInteger:=1;
  end
  else begin
    mParam.AsInteger:=0;
  end;

  mParam:=mInputParams.GetOrCreateParam(dtString,'SelectedRows');

  //NxShowSimpleMessage(ARowIDS.Text, nil);

  mParam.AsString:=ARowIDS.Text;

  mImportMgr.LoadParams(mInputParams);
  try
    mImportMgr.Execute;
    mOutputRows:=mImportMgr.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMgr.OutputDocument.GetFieldCode('rows'));
    if mOutputRows.Count > 0 then begin
      mImportMgr.OutputDocument.SetFieldValueAsString('description', mImportMgr.InputDocument.DisplayName+' - '+Atype);
      mImportMgr.OutputDocument.Save;
    end;
    Result:=mImportMgr.OutputDocument.OID;
  except
    Result:='';
  end;

  mImportMgr.Free;
  mInputParams.Free;
end;

function ImportManagerOT(AOS: TNxCustomObjectSpace ;AOrder_ID: string; ARowIDS: TStringList; ATargetStore_ID: String; AReport: TStringList): String;
var
  mImportMgr:TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  i: Integer;
  mOutputRows: TNxCustomBusinessMonikerCollection;
  mBO, mRow: TNxCustomBusinessObject;
begin
  mImportMgr:=NxCreateDocumentImportManager(AOS,Class_ReceivedOrder,Class_OutgoingTransfer);
  mImportMgr.AddInputDocument(AOrder_ID);
  mInputParams:=TNxParameters.Create;
  mParam:=mInputParams.GetOrCreateParam(dtString,'DocQueue_ID');
  mParam.AsString:=cOutDocQ;
  mParam:=mInputParams.GetOrCreateParam(dtString,'SelectedHeader');
  mParam.AsString:=mImportMgr.InputDocument.OID;
  mParam:=mInputParams.GetOrCreateParam(dtInteger,'StoreQuantityKind');

  if mImportMgr.InputDocument.GetFieldValueAsBoolean('OnlyWholeOrder') = False then begin
    mParam.AsInteger:=1;
  end
  else begin
    mParam.AsInteger:=0;
  end;

  {mParam:=mInputParams.GetOrCreateParam(dtString,'Store_ID');
  mParam.AsString:=ATargetStore_ID;}

  mParam:=mInputParams.GetOrCreateParam(dtString,'SelectedRows');
  mParam.AsString:=ARowIDS.Text;

  mImportMgr.LoadParams(mInputParams);
  try
    mImportMgr.Execute;
    mOutputRows:=mImportMgr.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMgr.OutputDocument.GetFieldCode('rows'));
    if mOutputRows.Count > 0 then begin
      mImportMgr.OutputDocument.SetFieldValueAsString('description', mImportMgr.InputDocument.DisplayName);
      mImportMgr.OutputDocument.SetFieldValueAsString('PlannedReverseDocumentDocQu_ID',cInDocQ);
      mImportMgr.OutputDocument.SetFieldValueAsString('PlannedReverseDocumentStore_ID',ATargetStore_ID);
      mImportMgr.OutputDocument.Save;
    end;
    Result:=mImportMgr.OutputDocument.OID;
  except
    Result:='';
    AReport.Add(ExceptionMessage);
  end;

  mImportMgr.Free;
  mInputParams.Free;
end;

{procedure SetDispatch(sender: TComponent; Index:Integer);
var
  mIdlist: TStringList;
  i: Integer;
  mBO: TNxCustomBusinessObject;
begin
  mIdlist:=TStringList.Create;
  sender.Site.List.GetSelectedId(mIdlist);
  for i:=0 to mIdlist.Count - 1 do begin
    mBO:=sender.Site.BaseObjectSpace.CreateObject(Class_ReceivedOrder);
    mBO.Load(mIdlist[i], nil);

    if Index = 0 then begin
      mBO.SetFieldValueAsBoolean('X_Dispatch', True);
      mBO.SetFieldValueAsBoolean('OnlyWholeOrder', False);
    end
    else if Index = 1 then begin
      mBO.SetFieldValueAsBoolean('X_Dispatch', False);
    end;

    mBO.Save;
    mBO.Free;

    sender.DynSite.RefreshData;
  end;
end;}


begin
end.
