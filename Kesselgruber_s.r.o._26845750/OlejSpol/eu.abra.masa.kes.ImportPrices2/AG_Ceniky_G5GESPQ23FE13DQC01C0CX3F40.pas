//uses 'eu.elvin.StorePlaces.fce';
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImport22';
  mAction.Caption := 'Import CEN 2';
  mAction.Hint := 'Naimportuje ceny z CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mPriceListBO, mStorePriceBO, mStorePriceRowBO:TNxCustomBusinessObject;
 mStorePrices:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mOpenDlg:TOpenDialog;
 mTempStr, mCode:String;
 mStorePrice_ID, mStoreCard_ID: String;
 mPrice1, mPrice2, mPrice3, mPrice4:Extended;
begin
  mSite:=TComponent(sender).BusRollSite;
  mPriceListBO:=TBusRollSiteForm(mSite).CurrentObject;
   if NxMessageBox('Dotaz','Přejete si nahrát ceny do '+mPriceListBO.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      mOS:=mSite.BaseObjectSpace;
      mList:=tstringlist.create;
      mOpenDlg := TOpenDialog.Create(Sender);
      mOpenDlg.Filter:= 'Import z CSV|*.csv';
      mOpenDlg.FilterIndex:= 0;
      if mOpenDlg.Execute then begin
       mList.LoadFromFile(mOpenDlg.FileName);
        if mList.Count>0 then begin
         WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
          for i:=1 to mlist.count-1 do begin
             mTempStr:=mlist.Strings[i];
             mCode:= NxTrapStrTrim(mTempStr, ';');
             mPrice1:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             //mPrice2:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             mPrice3:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             mPrice4:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             //mPrice1:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             //mPrice2:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             //mPrice3:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             //mPrice4:= NxIBStrToFloat(NxTrapStrTrim(mTempStr, ';'));
             //mCode:= NxTrapStrTrim(mTempStr, ';');
             //mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where hidden=''N'' and code='+QuotedStr('07-'+mCode),'');
             if i=1 then NxShowSimpleMessage(FloatToStr(mprice4),mSite);
             mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where hidden=''N'' and code='+QuotedStr('13-'+mCode),'');
             if not(NxIsEmptyOID(mStoreCard_ID)) then begin
               mStorePrice_ID:=mOS.SQLSelectFirstAsString('Select id from storeprices where pricelist_id='
                   +QuotedStr(mPriceListBO.OID)+' and storecard_id='+QuotedStr(mStoreCard_ID),'');
               if not(NxIsEmptyOID(mStorePrice_ID)) then begin
                  mStorePriceBO:=mOS.CreateObject(Class_StorePrice);
                  mStorePriceBO.load(mStorePrice_ID,nil);
                  mStorePrices:=mStorePriceBO.GetLoadedCollectionMonikerForFieldCode(mStorePriceBO.GetFieldCode('PriceRows'));
                  for j:=0 to mStorePrices.count-1 do begin
                     mStorePriceRowBO:=mStorePrices.BusinessObject[j];
                     {if (mStorePriceRowBO.GetFieldValueAsString('Price_id')='1000000101') and (mPrice1>0)
                        then mStorePriceRowBO.SetFieldValueAsFloat('Amount',mPrice1);
                     if (mStorePriceRowBO.GetFieldValueAsString('Price_id')='2000000101') and (mPrice2>0)
                        then mStorePriceRowBO.SetFieldValueAsFloat('Amount',mPrice2);
                     if (mStorePriceRowBO.GetFieldValueAsString('Price_id')='3000000101') and (mPrice3>0)
                        then mStorePriceRowBO.SetFieldValueAsFloat('Amount',mPrice3); }
                     if (mStorePriceRowBO.GetFieldValueAsString('Price_id')='4000000101') and (mPrice4>0)
                        then mStorePriceRowBO.SetFieldValueAsFloat('Amount',mPrice4);
                  end;
                  if mStorePriceBO.NeedSave then mStorePriceBO.save;
                  mStorePriceBO.free;
               end;
             end;
             WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
             WaitWin.StepIt;
          end;
         WaitWin.Stop;
         NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count)+' cen.',mSite);
        end;
       end;
   end;
end;




begin
end.