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
  mStoreCard_ID, mPL_ID, mMaterialSC_ID:string;
  mPLBO, mPLRowBO:TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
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
                 mPL_ID:=mOS.SQLSelectFirstAsString('Select id from plmpiecelists where storecard_id='+QuotedStr(mStoreCard_ID),'');
                 if not(NxIsEmptyOID(mPL_ID)) then begin
                   mPLBO:=mOS.CreateObject(Class_PLMPieceList);
                   mPLBO.load(mPL_ID,nil);
                   mRows:=mPLBO.GetLoadedCollectionMonikerForFieldCode(mPLBO.GetFieldCode('Rows'));
                   for j:=0 to mRows.count-1 do begin
                    mPLRowBO:=mRows.BusinessObject[j];
                    if mPLRowBO.GetFieldValueAsString('StoreCard_ID')='IX23000101' then begin
                     mPLRowBO.SetFieldValueAsString('StoreCard_ID',mMaterialSC_ID);
                     mPlRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 3])));
                    end;
                   end;
                   mPLBO.save;
                   mplbo.Free;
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