procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;
begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Import dokladu';
  mMAction.Caption := 'import XLS';
  mMAction.Items.Add('Marcolin');
  mMAction.Items.Add('Thelios');
  mMAction.Category := 'tabDetail';
  mMAction.OnExecuteItem := @ImportXLS;
end;

Procedure ImportXLS(Sender:tcomponent;Index:integer);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mControl: TControl;
 mGrid : TMultiGrid;
 mActiveDataSet : TNxDataDataSet;
 mDataset: TNxRowsObjectDataSet;
 mExcel, mWB, mSheet: Variant;
 mOpenDlg:TOpenDialog;
 i,j,l:integer;
 mStoreCardCode, mEAN, mStoreCard_ID,mIO_ID:string;
 mQuantity, mPrice:extended;
 mLog,mIORowsFound, mIOList:TStringList;
 mOS:TNxCustomObjectSpace;
 mImportManager: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
begin
   msite:=TComponent(sender).DynSite;
   mGrid := TMultiGrid(NxFindChildControl(mSite.MainPanel, 'grdRows'));
   mBO:=TDynSiteForm(msite).CurrentObject;
   if not(TDynSiteForm(mSite).Edit) then begin
     NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde importovat.',mSite);
     exit;
   end;
   if not Assigned(mGrid) then begin
    NxShowMessage('info','Nenalezen dbgrid řádků.',mdInformation,false,mSite);
    exit;
   end;
   if NxIsEmptyOID(mbo.GetFieldValueAsString('Firm_ID')) then begin
    NxShowMessage('info','Není vybrána firma do příjemky.',mdInformation,false,mSite);
    exit;
   end;
   if Assigned(mBO) then begin
       mOS:=TDynSiteForm(mSite).BaseObjectSpace;
       mLog:=TStringList.Create;
       mOpenDlg:=TOpenDialog.Create(sender);
       mOpenDlg.Title := 'Import z Excelu';
       mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
        if mOpenDlg.Execute then begin
          try
            mExcel := CreateOleObject('Excel.Application');
            mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
            mSheet := mWB.Sheets[1];
            j:=mSheet.UsedRange.Rows.Count;
              //kontrola položek
               NxShowSimpleMessage('Jdeme provést kontrolu před načtením.', mSite);
               if Index=0 then begin
                i:=2;
                WaitWin.StartProgress('Kontroluji položky ...', '',  j);
                while (VarToStr(mSheet.Cells[i, 1]) <> '') do begin
                    mStoreCardCode:=VarToStr(msheet.cells(i,9))+'-'+VarToStr(msheet.cells(i,10));
                    mQuantity:=NxIBStrToFloat(VarToStr(msheet.cells(i,11)));
                    mPrice:=NxIBStrToFloat(VarToStr(msheet.cells(i,13)));
                    mStoreCard_ID:='';
                    if (mPrice>0) then begin
                      if not(mStoreCardCode='-') then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode);
                      if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode+'-BS');
                      if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode+'#1');
                      if NxIsEmptyOID(mStoreCard_ID) then mLog.Add(mStoreCardCode+' '+VarToStr(msheet.cells(i,6)));
                    end;
                    Inc(i);
                    WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(j));
                    WaitWin.StepIt;
                end;
                WaitWin.Stop;
                if mLog.count>0 then begin
                  NxShowSimpleMessage('Nenalezené kódy:'+#13#10+mlog.text,mSite);
                  exit;
                end;
                exit;
                i:=2;
                WaitWin.StartProgress('importuji položky ...', '',  j);
                while (VarToStr(mSheet.Cells[i, 1]) <> '') do begin
                    mStoreCardCode:=VarToStr(msheet.cells(i,9))+'-'+VarToStr(msheet.cells(i,10));
                    mQuantity:=NxIBStrToFloat(VarToStr(msheet.cells(i,11)));
                    mPrice:=NxIBStrToFloat(VarToStr(msheet.cells(i,13)));   //totalprice
                    mStoreCard_ID:='';
                    if (mPrice>0) then begin
                      if not(mStoreCardCode='-') then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode);
                      if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                        mIORowsFound:=TStringList.create;
                        mOS.SQLSelect(format('SELECT A.ID FROM IssuedOrders2 A JOIN issuedorders IO ON IO.id = A.parent_id '+
                                         'JOIN Firms F ON F.id = IO.firm_id  WHERE A.RowType=3 '+
                                         'AND ((F.ID=''%s'' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID=''%s'')) ) AND (A.StoreCard_ID = ''%s'' ) AND (IO.closed = ''N'' ) '+
                                         'AND ( (  A.DeliveredQuantity = 0  OR  (A.DeliveredQuantity < A.Quantity AND A.DeliveredQuantity > 0) ) '+
                                         ')  AND ((''N'' = ''A'') OR ((''N'' = ''N'') AND (A.Revided_ID IS NULL)) )) ',[mbo.GetFieldValueAsString('Firm_ID'),mbo.GetFieldValueAsString('Firm_ID'),mStoreCard_ID]),mIORowsFound);
                        if mIORowsFound.count>0 then begin
                          mIO_ID:=mOS.SQLSelectFirstAsString(format('Select parent_id from issuedorders2 where id=''%s'' ',[mIORowsFound.strings[0]]));
                          mIOList:=TStringList.Create;
                          for l:=0 to mIORowsFound.count-1 do begin
                           mIOList.Add(mOS.SQLSelectFirstAsString(format('Select parent_id from issuedorders2 where id=''%s'' ',[mIORowsFound.strings[l]])))
                          end;
                           mControl:= mSite.FindChildControl('tabRows.grdRows');
                           mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
                           if Assigned(mDataset) then begin
                           mDataSet.DisableControls;
                            try
                                   mInputParams := TNxParameters.Create;
                                  mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
                                  mParam.AsString := mIORowsFound.Text;
                                  mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                                  mParam.AsString := mIO_ID;
                                  mImportManager := NxCreateDocumentImportManager(mSite.BaseObjectSpace, Class_IssuedOrder, Class_ReceiptCard);
                                  try
                                        mImportManager.OutputDocument := mBO;
                                        mImportManager.AddInputDocuments(mIOList);
                                        mImportManager.LoadParams(mInputParams);
                                        mImportManager.Execute;
                                  except
                                   NxShowSimpleMessage(IntToStr(i)+'  '+mStoreCardCode+#13#10+ExceptionMessage,mSite);
                                  end;
                            finally
                                   TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
                                   mDataSet.RefreshAndRestoreLastSelectedItem;
                                   mDataset.Last;
                                   mDataSet.EnableControls;
                            end;
                          end;
                        end else begin

                        end;
                      end;
                    end;
                    Inc(i);
                    WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(j));
                    WaitWin.StepIt;
                end;
                WaitWin.Stop;
              end;
              //konec kontroly
            mWB.close;
           except
            NxShowSimpleMessage('Něco se nepovedlo:'+#13#10+ExceptionMessage,mSite);
            mWB.Close;
           end;
        end;
      mLog.free;
   end;
end;

Function GetSC_ID(AOS: TNxCustomObjectSpace;aCode:string): String;
var
  mRes, mCode: String;
  mSQLRes: TStringList;
begin
  mRes := '0000000000';

    mSQLRes := TStringList.Create;
    try
      //mCode := NxPadL(ACode, 5,'0');
      //NxShowSimpleMessage(format('Select ID from StoreCards where code=''%s'' and hidden=''N'' ',[aCode]),nil);
      aos.SQLSelect(format('Select ID from StoreCards where code=''%s'' and hidden=''N'' ',[aCode]), mSQLRes);
      if mSQLRes.Count > 0 then
        mRes := mSQLRes.strings[0];
    finally
      mSQLRes.Free;
    end;

  Result := mRes
end;

begin
end.