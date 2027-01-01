uses '.progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  // Vytorime novou jednoduchou akci
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Přidání cen z XLS';
  mAction.Hint := 'Přidání cen z excelu';
  mAction.Category := 'tabList';
  mAction.OnExecute := @InsertPrice;
end;

Procedure InsertPrice(Sender:tcomponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mExcel, mWB, mSheet: Variant;
 i,j:integer;
 mBO, mPriceBO, mPriceRowBO:TNxCustomBusinessObject;
 mPriceRows:TNxCustomBusinessMonikerCollection;
 mStoreCard_ID, mStorePrice_ID:string;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if assigned(mBO) then begin
    mOpenDlg:=TOpenDialog.Create(sender);
    mOpenDlg.Title := 'Import z Excelu';
    mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
    if mOpenDlg.Execute then begin
      try

          mExcel := CreateOleObject('Excel.Application');
          mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
          mSheet := mWB.Sheets[1];
          ProgressInit(mSite, 'Zakládám řádky...', mSheet.UsedRange.Rows.Count);
               i:=2;
               while i<mSheet.UsedRange.Rows.Count+1 do begin
                mStoreCard_ID:=mos.SQLSelectFirstAsString('Select id from storecards where code='+Quotedstr(VarToStr(mSheet.Cells[i, 1]))+' and hidden='+QuotedStr('N'),'');
                if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                  mStorePrice_ID:=mOS.SQLSelectFirstAsString('Select id from storeprices where storecard_id='+QuotedStr(mStoreCard_ID)+' and PriceList_ID='+QuotedStr(mBO.OID),'');
                  if NxIsEmptyOID(mStorePrice_ID) then begin
                    mPriceBO:=mOS.CreateObject(Class_StorePrice);
                    mPriceBO.New;
                    mPriceBO.Prefill;
                    mPriceBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                    mPriceBO.SetFieldValueAsString('PriceList_ID',mBO.OID);
                    mPriceRows:=mPriceBO.GetCollectionMonikerForFieldCode(mPriceBO.GetFieldCode('PriceRows'));
                    if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 2]))>0 then begin
                      mPriceRowBO:=mPriceRows.AddNewObject;
                      mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 2])));
                      mPriceRowBO.SetFieldValueAsString('Price_ID','2100000101');
                      mPriceRowBO.SetFieldValueAsString('Qunit', mPriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
                      mPriceRowBO.SetFieldValueAsFloat('UnitRate',1);
                    end;
                    if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 3]))>0 then begin
                      mPriceRowBO:=mPriceRows.AddNewObject;
                      mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 3])));
                      mPriceRowBO.SetFieldValueAsString('Price_ID','1000000101');
                      mPriceRowBO.SetFieldValueAsString('Qunit', mPriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
                      mPriceRowBO.SetFieldValueAsFloat('UnitRate',1);
                    end;
                    if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 4]))>0 then begin
                      mPriceRowBO:=mPriceRows.AddNewObject;
                      mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 4])));
                      mPriceRowBO.SetFieldValueAsString('Price_ID','3100000101');
                      mPriceRowBO.SetFieldValueAsString('Qunit', mPriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
                      mPriceRowBO.SetFieldValueAsFloat('UnitRate',1);
                    end;
                    if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 5]))>0 then begin
                      mPriceRowBO:=mPriceRows.AddNewObject;
                      mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 5])));
                      mPriceRowBO.SetFieldValueAsString('Price_ID','4100000101');
                      mPriceRowBO.SetFieldValueAsString('Qunit', mPriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
                      mPriceRowBO.SetFieldValueAsFloat('UnitRate',1);
                    end;
                    if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 6]))>0 then begin
                      mPriceRowBO:=mPriceRows.AddNewObject;
                      mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 6])));
                      mPriceRowBO.SetFieldValueAsString('Price_ID','5100000101');
                      mPriceRowBO.SetFieldValueAsString('Qunit', mPriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
                      mPriceRowBO.SetFieldValueAsFloat('UnitRate',1);
                    end;
                    if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 7]))>0 then begin
                      mPriceRowBO:=mPriceRows.AddNewObject;
                      mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 7])));
                      mPriceRowBO.SetFieldValueAsString('Price_ID','1200000101');
                      mPriceRowBO.SetFieldValueAsString('Qunit', mPriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
                      mPriceRowBO.SetFieldValueAsFloat('UnitRate',1);
                    end;
                    if NxIBStrToFloat(VarToStr(mSheet.Cells[i, 8]))>0 then begin
                      mPriceRowBO:=mPriceRows.AddNewObject;
                      mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 8])));
                      mPriceRowBO.SetFieldValueAsString('Price_ID','1400000101');
                      mPriceRowBO.SetFieldValueAsString('Qunit', mPriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
                      mPriceRowBO.SetFieldValueAsFloat('UnitRate',1);
                    end;
                    mPriceBO.save;
                    mPriceBO.free;
                  end else begin
                     mPriceBO:=mOS.CreateObject(Class_StorePrice);
                     mPriceBO.load(mStorePrice_ID,nil);
                     mPriceRows:=mPriceBO.GetLoadedCollectionMonikerForFieldCode(mPriceBO.GetFieldCode('PriceRows'));
                     for j:=0 to mPriceRows.count-1 do begin
                        mPriceRowBO:=mpriceRows.BusinessObject[j];
                        if mPriceRowBO.GetFieldValueAsString('Price_ID')='2100000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 2])));
                        if mPriceRowBO.GetFieldValueAsString('Price_ID')='1000000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 3])));
                        if mPriceRowBO.GetFieldValueAsString('Price_ID')='3100000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 4])));
                        if mPriceRowBO.GetFieldValueAsString('Price_ID')='4100000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 5])));
                        if mPriceRowBO.GetFieldValueAsString('Price_ID')='5100000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 6])));
                        if mPriceRowBO.GetFieldValueAsString('Price_ID')='1200000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 7])));
                        if mPriceRowBO.GetFieldValueAsString('Price_ID')='1400000101' then mPriceRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(VarToStr(mSheet.Cells[i, 8])));
                     end;
                     mPriceBO.Save;
                     mPriceBo.free;
                  end;
                end;
                Inc(i);
                ProgressSetPos(i);
              end;
              ProgressDispose();
              //konec importu
              mWB.Close;
      except
        NxShowSimpleMessage(ExceptionMessage,mSite);
      end;
    end;
  end;
end;

begin
end.