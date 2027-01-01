uses '.progress';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Aktualizace kusovníku z XLS';
  mAction.Items.Add('Zakládání karet');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z XLS souboru dle struktury';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ExecuteImportXLSData;
end;

procedure ExecuteImportXLSData(Sender: TComponent;Index:integer);
var
  mSite: TSiteForm;
  mListIDs: TStringList;
  mRes: String;
  mOpenDlg: TOpenDialog;
  mExcelFileName, mSupplier_ID: String;
  mOS:TNxCustomObjectSpace;
  mCode:string;
  mExcel, mWB, mSheet: Variant;
  i, j, mResult, mZpusob:integer;
  mStoreCard_ID, mVYP_ID, mMaterialSC_ID:string;
  mVypBO, mInputRowBO:TNxCustomBusinessObject;
  mInputs:TNxCustomBusinessMonikerCollection;
begin
  if Index=0 then begin
  try
    mResult:=0;
    j:=0;
    mSite := TComponent(Sender).Site;
    mOS:=msite.BaseObjectSpace;
    mOpenDlg:=TOpenDialog.Create(sender);
    mOpenDlg.Title := 'Import z Excelu';
    mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
    if mOpenDlg.Execute then begin
      try

        mExcel := CreateOleObject('Excel.Application');
        mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
        mSheet := mWB.Sheets[1];
        ProgressInit(mSite, 'importuji karty...', mSheet.UsedRange.Rows.Count);
               i:=2;
               while i<mSheet.UsedRange.Rows.Count+1 do begin
                mCode:=VarToStr(mSheet.Cells[i, 1]);
                mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where hidden='+Quotedstr('N')+' and code='+Quotedstr(mCode),'');
                mMaterialSC_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where hidden='+Quotedstr('N')+' and code='+Quotedstr(VarToStr(mSheet.Cells[i, 2])),'');
                if not(NxIsEmptyOID(mStoreCard_ID)) and not(NxIsEmptyOID(mMaterialSC_ID)) then begin
                 mVYP_ID:=mOS.SQLSelectFirstAsString('Select jo.id from plmjoborders jo LEFT JOIN ProductionTasks PT ON PT.ID=jo.ProductionTask_ID where PT.Quantity=0 and jo.storecard_id='+QuotedStr(mStoreCard_ID),'');
                 if not(NxIsEmptyOID(mVYP_ID)) then begin
                   mVypBO:=mOS.CreateObject(Class_PLMJobOrder);
                   mVypBO.load(mVYP_ID,nil);
                   mInputs:=mVypBO.GetLoadedCollectionMonikerForFieldCode(mVypBO.GetFieldCode('Nodes'));
                   for j:=0 to mInputs.count-1 do begin
                    mInputRowBO:=mInputs.BusinessObject[j];
                    if mInputRowBO.GetFieldValueAsString('StoreCard_ID')='IX23000101' then begin
                     mInputRowBO.SetFieldValueAsString('StoreCard_ID',mMaterialSC_ID);
                     mInputRowBO.SetFieldValueAsString('InputItem_ID.RealStoreCard_ID',mMaterialSC_ID);
                     mInputRowBO.SetFieldValueAsFloat('InputItem_ID.Quantity',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 3])));
                    end;
                   end;
                   mVypBO.save;
                   mVypBO.Free;
                 end;
                end;
                Inc(i);
                ProgressSetPos(i);
              end;
              ProgressDispose();
              //konec importu
              //mWB.save;
              mWB.Close;

      finally
      end;
    end;

  except
   NxShowSimpleMessage(ExceptionMessage,msite);
  end;
 end;


end;

begin
end.