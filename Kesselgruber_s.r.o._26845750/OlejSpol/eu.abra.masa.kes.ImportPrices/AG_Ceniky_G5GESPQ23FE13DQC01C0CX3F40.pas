//uses 'eu.elvin.StorePlaces.fce';
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportShell';
  mAction.Caption := 'Import Shell';
  mAction.Hint := 'Naimportuje ceny SHELL';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportCastrol';
  mAction.Caption := 'Import Castrol';
  mAction.Hint := 'Naimportuje ceny Castrol';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportCastrol;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportGreenSpot';
  mAction.Caption := 'Import GreenSpot';
  mAction.Hint := 'Naimportuje ceny GreenSpot';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportGreenSpot;
end;

Procedure ImportData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList, mNotFoundList:TStringList;
 mPriceListBO, mStorePriceBO, mStorePriceRowBO, mSSCBO:TNxCustomBusinessObject;
 mStorePrices:TNxCustomBusinessMonikerCollection;
 i,j, k:integer;
 mOpenDlg:TOpenDialog;
 mSaveDlg:TFileSaveDialog;
 mTempStr, mCode, mCode2:String;
 mStorePrice_ID, mStoreCard_ID, mStoreSubCard_ID: String;
 mPrice, mKoef,mVATKoef:Extended;
 mExcel, mWB, mSheet: Variant;
begin
  mSite:=TComponent(sender).BusRollSite;
  mPriceListBO:=TBusRollSiteForm(mSite).CurrentObject;
   if NxMessageBox('Dotaz','Přejete si nahrát ceny do '+mPriceListBO.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
    mKoef:=1.35;
    if GetKoef(msite, mKoef) then begin
      mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
      mOpenDlg:=TOpenDialog.Create(sender);
      mOpenDlg.Title := 'Import ceníku SHELL';
      mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
      mOpenDlg.FilterIndex:= 0;
      if mOpenDlg.Execute then begin
         mExcel := CreateOleObject('Excel.Application');
         mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
         mSheet := mWB.Sheets[1];
         k:=mSheet.UsedRange.Rows.Count+1;
         WaitWin.StartProgress('Čekejte, prosím ...', '', k);
         mNotFoundList:=TStringList.Create;
              i:=2;
              while i<mSheet.UsedRange.Rows.Count+1 do begin
               mCode:=VarToStr(mSheet.Cells[i, 1]);
               mCode2:=VarToStr(mSheet.Cells[i, 6]);
               mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where code='+QuotedStr('06-'+mCode)+' and hidden=''N'' ','');
               if NxIsEmptyOID(mStoreCard_ID) then
                mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where code='+QuotedStr('06-'+mCode2)+' and hidden=''N'' ','');
               mPrice:=NxIBStrToFloat(VarToStr(mSheet.Cells[i, 4]));
               if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                 mStoreSubCard_ID:=mOS.SQLSelectFirstAsString('Select id from storesubcards where storecard_id='+QuotedStr(mStoreCard_ID)+' and store_id='+QuotedStr('1000000101'),'');
                 if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mSSCBO:=mOS.CreateObject(Class_StoreSubCard);
                  mSSCBO.load(mStoreSubCard_ID,nil);
                  mSSCBO.SetFieldValueAsFloat('PurchasePrice',mPrice);
                  mSSCBO.SetFieldValueAsDateTime('PurchaseDate$Date',Date);
                  mSSCBO.save;
                  mSSCBO.free;
                 end;
                 mStorePrice_ID:=mOS.SQLSelectFirstAsString('Select id from storeprices where pricelist_id='
                     +QuotedStr(mPriceListBO.OID)+' and storecard_id='+QuotedStr(mStoreCard_ID),'');
                 if not(NxIsEmptyOID(mStorePrice_ID)) then begin
                    mStorePriceBO:=mOS.CreateObject(Class_StorePrice);
                    mStorePriceBO.load(mStorePrice_ID,nil);
                    mVatKoef:=(100+mStorePriceBO.GetFieldValueAsFloat('StoreCard_ID.VatRate_ID.Tariff'))/100;
                    mStorePrices:=mStorePriceBO.GetLoadedCollectionMonikerForFieldCode(mStorePriceBO.GetFieldCode('PriceRows'));
                    for j:=0 to mStorePrices.count-1 do begin
                       mStorePriceRowBO:=mStorePrices.BusinessObject[j];
                       if (mStorePriceRowBO.GetFieldValueAsString('Price_id')='4000000101') and (mPrice>0)
                          then mStorePriceRowBO.SetFieldValueAsFloat('Amount',NxRoundByValue(mPrice*mKoef*mVATKoef,ctUp,1));
                    end;
                    if mStorePriceBO.NeedSave then mStorePriceBO.save;
                    mStorePriceBO.free;
                 end;
               end else begin
                mNotFoundList.add(mCode+';'+mCode2);
               end;
               inc(i);
               WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(k));
               WaitWin.StepIt;
            end;
            if not VarIsEmpty(mWB) and not VarIsClear(mWB) then begin
              mWB.Close(False); // False = uložit změny? Ne, soubor jen čteme
            end;
            if not VarIsEmpty(mExcel) and not VarIsClear(mExcel) then begin
              mExcel.Quit;
            end;
           WaitWin.Stop;
           NxShowSimpleMessage('Nahráno.',mSite);
           if mNotFoundList.count>0 then begin
             mSaveDlg := TFileSaveDialog.Create(mSite);
             mSaveDlg.Filter := 'CSV soubory (*.csv)|*.csv|Všechny soubory (*.*)|*.*';
             mSaveDlg.DefaultExtension := 'csv';
             mSaveDlg.FileName := 'Shell_notfoundlist.csv';
             mSaveDlg.DefaultFolder:=GetEnvironmentVariable('USERPROFILE') + '\Documents';
             if mSaveDlg.Execute then begin
              mNotFoundList.SaveToFile(mSaveDlg.FileName);
              ShellAPI.Execute('open','explorer.exe','/select,"' + mSaveDlg.FileName + '"',ExtractFileDir(mSaveDlg.FileName));
             end;
           end;
          end;
         end else begin
           NxShowSimpleMessage('Nemám koeficient.',mSite);
         end;
       end;
end;

Procedure ImportCastrol(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList, mNotFoundList:TStringList;
 mPriceListBO, mStorePriceBO, mStorePriceRowBO, mSSCBO:TNxCustomBusinessObject;
 mStorePrices:TNxCustomBusinessMonikerCollection;
 i,j, k:integer;
 mOpenDlg:TOpenDialog;
 mSaveDlg: TFileSaveDialog;
 mTempStr, mCode, mCode2, mName:String;
 mStorePrice_ID, mStoreCard_ID, mStoreSubCard_ID: String;
 mPrice, mKoef,mVATKoef:Extended;
 mExcel, mWB, mSheet: Variant;
begin
  mSite:=TComponent(sender).BusRollSite;
  mPriceListBO:=TBusRollSiteForm(mSite).CurrentObject;
   if NxMessageBox('Dotaz','Přejete si nahrát ceny do '+mPriceListBO.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
    mKoef:=1.13;
    if GetKoef(msite, mKoef) then begin
      mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
      mOpenDlg:=TOpenDialog.Create(sender);
      mOpenDlg.Title := 'Import ceníku Castrol';
      mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
      mOpenDlg.FilterIndex:= 0;
      if mOpenDlg.Execute then begin
         mExcel := CreateOleObject('Excel.Application');
         mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
         mSheet := mWB.Sheets[1];
         k:=mSheet.UsedRange.Rows.Count+1;
         WaitWin.StartProgress('Čekejte, prosím ...', '', k);
         mNotFoundList:=TStringList.Create;
              i:=4;
              while i<mSheet.UsedRange.Rows.Count+1 do begin
               mCode:=VarToStr(mSheet.Cells[i, 3]);
               mCode2:=VarToStr(mSheet.Cells[i, 4]);
               mName:=AnsiUpperCase(VarToStr(mSheet.Cells[i, 1]));
               mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where code='+QuotedStr('02-'+mCode)+' and hidden=''N'' ','');
               if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select A.id from StoreCards A '+
                                                 ' WHERE (((A.EAN='+QuotedStr(mcode2)+') OR (A.ID IN (SELECT SU.Parent_ID'+
                                                 ' FROM StoreEANs SE JOIN StoreUnits SU ON SE.Parent_Id = SU.Id WHERE SU.Parent_ID = A.ID '+
                                                 ' AND SE.Ean='+QuotedStr(mcode2)+')))) AND (A.Hidden = ''N'')','');
               if NxIsEmptyOID(mStoreCard_ID) then
                 mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where upper(name)='+QuotedStr(mName)+' and hidden=''N'' ','');
               mPrice:=NxIBStrToFloat(VarToStr(mSheet.Cells[i, 6]));
               //NxShowSimpleMessage(mStoreCard_ID,nil);
               if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                 {mStoreSubCard_ID:=mOS.SQLSelectFirstAsString('Select id from storesubcards where storecard_id='+QuotedStr(mStoreCard_ID)+' and store_id='+QuotedStr('1000000101'),'');
                 if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mSSCBO:=mOS.CreateObject(Class_StoreSubCard);
                  mSSCBO.load(mStoreSubCard_ID,nil);
                  mSSCBO.SetFieldValueAsFloat('PurchasePrice',mPrice);
                  mSSCBO.SetFieldValueAsDateTime('PurchaseDate$Date',Date);
                  mSSCBO.save;
                  mSSCBO.free;
                 end; }
                 mStorePrice_ID:=mOS.SQLSelectFirstAsString('Select id from storeprices where pricelist_id='
                     +QuotedStr(mPriceListBO.OID)+' and storecard_id='+QuotedStr(mStoreCard_ID),'');
                 if not(NxIsEmptyOID(mStorePrice_ID)) then begin
                    mStorePriceBO:=mOS.CreateObject(Class_StorePrice);
                    mStorePriceBO.load(mStorePrice_ID,nil);
                    mVatKoef:=(100+mStorePriceBO.GetFieldValueAsFloat('StoreCard_ID.VatRate_ID.Tariff'))/100;
                    mStorePrices:=mStorePriceBO.GetLoadedCollectionMonikerForFieldCode(mStorePriceBO.GetFieldCode('PriceRows'));
                    for j:=0 to mStorePrices.count-1 do begin
                       mStorePriceRowBO:=mStorePrices.BusinessObject[j];
                       if (mStorePriceRowBO.GetFieldValueAsString('Price_id')='4000000101') and (mPrice>0)
                          then mStorePriceRowBO.SetFieldValueAsFloat('Amount',NxRoundByValue(mPrice*mKoef*mVATKoef,ctUp,1));
                    end;
                    if mStorePriceBO.NeedSave then mStorePriceBO.save;
                    mStorePriceBO.free;
                 end;
               end else begin
                 mNotFoundList.Add(mCode+';'+mcode2+';'+mName);
               end;
               inc(i);
               WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(k));
               WaitWin.StepIt;
            end;
            if not VarIsEmpty(mWB) and not VarIsClear(mWB) then begin
              mWB.Close(False); // False = uložit změny? Ne, soubor jen čteme
            end;
            if not VarIsEmpty(mExcel) and not VarIsClear(mExcel) then begin
              mExcel.Quit;
            end;
           WaitWin.Stop;
           NxShowSimpleMessage('Nahráno.',mSite);
           if mNotFoundList.count>0 then begin
             mSaveDlg := TFileSaveDialog.Create(mSite);
             mSaveDlg.Filter := 'CSV soubory (*.csv)|*.csv|Všechny soubory (*.*)|*.*';
             mSaveDlg.DefaultExtension := 'csv';
             mSaveDlg.FileName := 'Castrol_notfoundlist.csv';
             mSaveDlg.DefaultFolder:=GetEnvironmentVariable('USERPROFILE') + '\Documents';
             if mSaveDlg.Execute then begin
              mNotFoundList.SaveToFile(mSaveDlg.FileName);
              ShellAPI.Execute('open','explorer.exe','/select,"' + mSaveDlg.FileName + '"',ExtractFileDir(mSaveDlg.FileName));
             end;
           end;
          end;
         end else begin
           NxShowSimpleMessage('Nemám koeficient.',mSite);
         end;
       end;
end;

function SetGreenSpotPrice(AOS: TNxCustomObjectSpace; APriceListID, AStoreCardID: String;
  APrice: Extended): Boolean;
var
  mPriceBO, mRowBO: TNxCustomBusinessObject;
  mRows: TNxCustomBusinessMonikerCollection;
  mPriceID: String;
  j: Integer;
begin
  Result := False;
  mPriceID := AOS.SQLSelectFirstAsString('select ID from StorePrices where PriceList_ID='
    + QuotedStr(APriceListID) + ' and StoreCard_ID=' + QuotedStr(AStoreCardID)
    + ' and DeletedFromPriceList=''N''', '');
  if NxIsEmptyOID(mPriceID) then Exit;

  mPriceBO := AOS.CreateObject(Class_StorePrice);
  try
    mPriceBO.Load(mPriceID, nil);
    mRows := mPriceBO.GetLoadedCollectionMonikerForFieldCode(mPriceBO.GetFieldCode('PriceRows'));
    for j := 0 to mRows.Count - 1 do begin
      mRowBO := mRows.BusinessObject[j];
      if mRowBO.GetFieldValueAsString('Price_ID') = '4000000101' then begin
        mRowBO.SetFieldValueAsFloat('Amount', NxRoundByValue(APrice, ctUp, 1));
        Result := True;
      end;
    end;
    if mPriceBO.NeedSave then mPriceBO.Save;
  finally
    mPriceBO.Free;
  end;
end;

procedure ImportGreenSpot(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mPriceListBO: TNxCustomBusinessObject;
  mOpenDlg: TOpenDialog;
  mSaveDlg: TFileSaveDialog;
  mNotFoundList: TStringList;
  mExcel, mWorkbook, mSheet, mCellPrice: Variant;
  mCode, mStoreCardID, mPriceListID: String;
  mPrice: Extended;
  i, mLastRow, mImported, mSkipped: Integer;
begin
  mSite := TComponent(Sender).BusRollSite;
  mPriceListBO := TBusRollSiteForm(mSite).CurrentObject;
  if mPriceListBO = nil then Exit;
  if NxMessageBox('Dotaz', 'Přejete si nahrát ceny do ' + mPriceListBO.DisplayName + '?',
    mdConfirm, mdbYesNo, 0, 0, False, mSite) <> mrYes then Exit;

  mOS := TBusRollSiteForm(mSite).BaseObjectSpace;
  mPriceListID := mPriceListBO.OID;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import ceníku GreenSpot';
    mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)|*.xls;*.xlsx';
    if not mOpenDlg.Execute then Exit;

    mNotFoundList := TStringList.Create;
    try
      mImported := 0;
      mSkipped := 0;
      mExcel := CreateOleObject('Excel.Application');
      try
        mWorkbook := mExcel.Workbooks.Open(mOpenDlg.FileName, 0, True);
        try
          mSheet := mWorkbook.Worksheets[1];
          mLastRow := mSheet.UsedRange.Row + mSheet.UsedRange.Rows.Count - 1;
          if mLastRow >= 3 then begin
            WaitWin.Start('Import ceníku GreenSpot', 'Načítám ceny…');
            try
              for i := 3 to mLastRow do begin
                mCode := Trim(VarToStr(mSheet.Cells[i, 1].Value2));
                if mCode <> '' then begin
                  mStoreCardID := mOS.SQLSelectFirstAsString('select ID from StoreCards where Code='
                    + QuotedStr(mCode) + ' and Hidden=''N''', '');
                  if NxIsEmptyOID(mStoreCardID) then
                    mNotFoundList.Add(AnsiQuotedStr(mCode, '"'))
                  else begin
                    mCellPrice := mSheet.Cells[i, 10].Value2;
                    mPrice := 0;
                    if VarIsNumeric(mCellPrice) then mPrice := mCellPrice;
                    if mPrice <= 0 then
                      Inc(mSkipped)
                    else if SetGreenSpotPrice(mOS, mPriceListID, mStoreCardID, mPrice) then
                      Inc(mImported)
                    else
                      Inc(mSkipped);
                  end;
                end;
                WaitWin.ChangeText(IntToStr(i - 2) + ' / ' + IntToStr(mLastRow - 2));
                WaitWin.StepIt;
              end;
            finally
              WaitWin.Stop;
            end;
          end;
        finally
          mWorkbook.Close(False);
        end;
      finally
        mExcel.Quit;
      end;

      NxShowSimpleMessage('Import GreenSpot dokončen. Načtené ceny: ' + IntToStr(mImported)
        + '. Nenalezené karty: ' + IntToStr(mNotFoundList.Count)
        + '. Přeskočené ceny: ' + IntToStr(mSkipped) + '.', mSite);
      if mNotFoundList.Count > 0 then begin
        mNotFoundList.Insert(0, 'Kod_karty');
        mSaveDlg := TFileSaveDialog.Create(mSite);
        try
          mSaveDlg.Filter := 'CSV soubory (*.csv)|*.csv';
          mSaveDlg.DefaultExtension := 'csv';
          mSaveDlg.FileName := 'GreenSpot_nenalezene_karty.csv';
          mSaveDlg.DefaultFolder := GetEnvironmentVariable('USERPROFILE') + '\Documents';
          if mSaveDlg.Execute then
            mNotFoundList.SaveToFile(mSaveDlg.FileName);
        finally
          mSaveDlg.Free;
        end;
      end;
    finally
      mNotFoundList.Free;
    end;
  finally
    mOpenDlg.Free;
  end;
end;

Function GetKoef(var ASite : TSiteform; var aKoeficient:Extended):Boolean;
var
    mLabel, mCBCCStore, mCBCCDivision: TLabel;
    mAllowed:TStringList;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mNumEd:TNumEdit;
    mED:TEdit;
 begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 300;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Info:';
    mForm.OnCloseQuery:= @OnFormCloseAction;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Koeficient:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd:= tNumEdit.Create(mForm);
    mNumEd.Left := 140;
    mNumEd.Top := (mCount*25)+12;
    mNumEd.Value:=aKoeficient;
    mNumEd.DecimalPlaces := 2;
    mNumEd.Width := 50;
    mNumEd.Parent := mForm;


    mCount:= mCount+1;



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Default:= true;
    mButOk.Caption := 'OK';
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aKoeficient:=mNumEd.Value;
         Result:=True;
     end;
    mAllowed.free;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;


begin
end.
