uses '.progress';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import karet z XLS';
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
  mStoreCard_ID, mQunit:string;
  mBO, mUnitBO:TNxCustomBusinessObject;
  mUnits:TNxCustomBusinessMonikerCollection;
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
                if NxIsEmptyOID(mStoreCard_ID) then begin
                  mBO:=mOS.CreateObject(class_StoreCard);
                  mBO.new;
                  mBO.prefill;
                  mBO.SetFieldValueAsString('Code',mCode);
                  mBO.SetFieldValueAsString('Name',VarToStr(mSheet.Cells[i, 2]));
                  mBO.SetFieldValueAsString('Specification',VarToStr(mSheet.Cells[i, 6]));
                  mBO.SetFieldValueAsString('Specification2',VarToStr(mSheet.Cells[i, 7]));
                  if VarToStr(mSheet.Cells[i, 8])='A' then mbo.SetFieldValueAsBoolean('IsProduct',true);
                  mBO.SetFieldValueAsString('StoreCardCategory_ID',mOS.SQLSelectFirstAsString('Select id from storecardcategories where code='+Quotedstr(VarToStr(mSheet.Cells[i, 3])),'4001000000'));
                  mBO.SetFieldValueAsString('VatRate_ID',mOS.SQLSelectFirstAsString('Select id from vatrates where hidden='+Quotedstr('N')+' and tariff='+VarToStr(mSheet.Cells[i, 4]),'02100X0000'));
                  mQunit:=VarToStr(mSheet.Cells[i, 5]);
                  if not(mQunit='ks') then begin
                    mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
                    mUnitBO:=mUnits.BusinessObject[0];
                    mUnitBO.SetFieldValueAsString('Code',mQunit);
                    mBO.SetFieldValueAsString('MainUnitCode',mQunit);
                  end;
                  mbo.save;
                  mbo.free;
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

  finally
   NxShowSimpleMessage('Dokončeno.',msite);
  end;
 end;


end;





begin
end.