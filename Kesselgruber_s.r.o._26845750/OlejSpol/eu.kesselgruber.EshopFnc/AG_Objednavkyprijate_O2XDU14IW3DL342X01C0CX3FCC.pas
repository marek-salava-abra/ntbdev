uses 'eu.kesselgruber.EshopFnc.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
 mAction: TAction;
 mMAction:TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vyfakturuje OPE';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Vyfakturuje OPE';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateIssuedInvoices;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'DL s cenou z OPE';
  mAction.Hint := 'Vytvoří DL a vytiskne formulář s cenou';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateBODandPrint1;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'DL bez cen z OPE';
  mAction.Hint := 'Vytvoří DL a vytiskne standardní formulář';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateBODandPrint2;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vytvoří převod';
  mAction.Hint := 'Vytvoří převod bez vazby';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateTransfer;

  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Sjednocení skladu - Holasovice';
  mMAction.Items.Add('Sjednocení skladu - Holasovice');
  mMAction.Items.Add('Sjednocení skladu - Opava');
  mMAction.Category := 'tabList';
  mMAction.OnExecuteItem := @SameStore;

end;

Procedure SameStore(sender:TComponent;index:integer);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
begin
 mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   mOS:=mbo.ObjectSpace;
   if index=0 then begin
    if NxMessageBox('Dotaz','Přejete si na objednávce '+mbo.DisplayName+' sjednotit sklad na Holasovice?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
       mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
       for i:=0 to mRows.Count-1 do begin
         if mRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then mRows.BusinessObject[i].SetFieldValueAsString('Store_ID','1200000101')
       end;
       mbo.save;
       TDynSiteForm(mSite).RefreshData;
       TDynSiteForm(mSite).ActiveDataSet.SeekID(mBO.OID);
    end;
   end;
   if index=1 then begin
    if NxMessageBox('Dotaz','Přejete si na objednávce '+mbo.DisplayName+' sjednotit sklad na Opava?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
       mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
       for i:=0 to mRows.Count-1 do begin
         if mRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then mRows.BusinessObject[i].SetFieldValueAsString('Store_ID','1000000101')
       end;
       mbo.save;
       TDynSiteForm(mSite).RefreshData;
       TDynSiteForm(mSite).ActiveDataSet.SeekID(mBO.OID);
    end;
   end;
  end;
end;


Procedure CreateBODandPrint1(Sender:tcomponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mPrintList:TStringList;
 mOS:TNxCustomObjectSpace;
begin
 mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   mOS:=mbo.ObjectSpace;
   if NxMessageBox('Dotaz','Přejete si vytvořit dodací list z '+mbo.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      try
                      mPrintList:=tstringlist.Create;
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := 'W000000101';
                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                      mParam.AsString := mbo.OID;
                      mImportMan:=NxCreateDocumentImportManager(mbo.ObjectSpace,Class_ReceivedOrder,Class_BillOfDelivery);
                      mImportMan.AddInputDocument(mbo.OID);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'W000000101');
                      mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                      mImportMan.OutputDocument.save;
                      mPrintList.Add(mImportMan.OutputDocument.OID);
                      try
                       CFxReportManager.PrintByIDs(NxCreateContext(mbo.ObjectSpace),mPrintList,GetDynSource(mbo.ObjectSpace,'1C00000101'),'1C00000101',rtoPreview,pekPDF,'', '');

                      finally
                      end;
      except
        NxShowSimpleMessage('Jejda, něco se nepovedlo...'+#13#10+ExceptionMessage,mSite);
      end;
   end;
 end;
end;

Procedure CreateBODandPrint2(Sender:tcomponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mPrintList:TStringList;
 mOS:TNxCustomObjectSpace;
begin
 mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   mOS:=mbo.ObjectSpace;
   if NxMessageBox('Dotaz','Přejete si vytvořit dodací list z '+mbo.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      try
                      mPrintList:=tstringlist.Create;
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := 'W000000101';
                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                      mParam.AsString := mbo.OID;
                      mImportMan:=NxCreateDocumentImportManager(mbo.ObjectSpace,Class_ReceivedOrder,Class_BillOfDelivery);
                      mImportMan.AddInputDocument(mbo.OID);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'W000000101');
                      mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                      mImportMan.OutputDocument.save;
                      mPrintList.Add(mImportMan.OutputDocument.OID);
                      try
                       CFxReportManager.PrintByIDs(NxCreateContext(mbo.ObjectSpace),mPrintList,GetDynSource(mbo.ObjectSpace,'4000000001'),'4000000001',rtoPreview,pekPDF,'', '');

                      finally
                      end;
      except
        NxShowSimpleMessage('Jejda, něco se nepovedlo...'+#13#10+ExceptionMessage,mSite);
      end;
   end;
 end;
end;

Procedure CreateIssuedInvoices(sender:TComponent);
var
 mSite:TSiteForm;
 mList, mIIList:tstringlist;
 i:Integer;
 mErrorMessage:string;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mBO:TNxCustomBusinessObject;
 mStoreDocQueue_ID, mStore_ID, mTemplate_ID:string;
begin
  mErrorMessage:='';
  mSite:=TComponent(sender).DynSite;
  mList:=TStringList.Create;
  TDynSiteForm(mSite).List.GetSelectedId(mList);
  if mList.count>0 then begin
    if NxMessageBox('Dotaz','Přejete vyfakturovat '+IntToStr(mlist.count)+' objednávek?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
       for i:=0 to mList.Count-1 do begin
         try
                      mIIList:=TStringList.create;
                      mBO:=mSite.BaseObjectSpace.CreateObject(Class_ReceivedOrder);
                      mBO.Load(mlist.Strings[i],nil);
                      mStore_ID:=mSite.BaseObjectSpace.SQLSelectFirstAsString('Select max(store_id) from receivedorders2 where parent_id='+QuotedStr(mBO.OID),'');
                      if mStore_ID='1200000101' then mStoreDocQueue_ID:='2FE0000101';
                      if mStore_ID='1000000101' then mStoreDocQueue_ID:='W000000101';
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := '1F80000101';
                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                      mParam.AsString := mBO.OID;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'StoreDocQueue_ID');
                      mParam.AsString := mStoreDocQueue_ID;

                      mImportMan:=NxCreateDocumentImportManager(mSite.BaseObjectSpace,Class_ReceivedOrder,Class_IssuedInvoice);
                      mImportMan.AddInputDocument(mList.strings[i]);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '1F80000101');
                      mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                      mImportMan.OutputDocument.SetFieldValueAsString('FirmOffice_ID',mBO.GetFieldValueAsString('FirmOffice_ID'));
                      mImportMan.OutputDocument.SetFieldValueAsString('StoreDocQueue_ID',mStoreDocQueue_ID);
                      mImportMan.OutputDocument.save;
                      UsageAllDeposit(mImportMan.OutputDocument);
                      mTemplate_ID:='1EF0000101';
                      if mImportMan.OutputDocument.GetFieldValueAsFloat('PaidAmount')>0 then mTemplate_ID:='1EF0000101';
                      mIIList.Add(mImportMan.OutputDocument.OID);
                      try
                       if mStore_ID='1200000101' then
                        CFxReportManager.PrintByIDs(NxCreateContext(mbo.ObjectSpace),mIIList,GetDynSource(mbo.ObjectSpace,mTemplate_ID),mTemplate_ID,rtoPrint,pekPDF,'HS-T2-Balirna', '')
                       else
                        CFxReportManager.PrintByIDs(NxCreateContext(mbo.ObjectSpace),mIIList,GetDynSource(mbo.ObjectSpace,mTemplate_ID),mTemplate_ID,rtoPrint,pekPDF,'MF440 Series', '');
                       //CFxReportManager.PrintByIDs(NxCreateContext(mbo.ObjectSpace),mIIList,GetDynSource(mbo.ObjectSpace,'1600000101'),'1600000101',rtoPrint,pekPDF,'MF440 Series', '');
                      finally
                      end;
                      mIIList.Clear;
                      mImportMan.free;
                      mBO.free;
         except
          mErrorMessage:=mErrorMessage+#13#10+ExceptionMessage;
         end;
         WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
         WaitWin.StepIt;
       end;
      WaitWin.Stop;
      if not(NxIsBlank(mErrorMessage)) then
       NxShowSimpleMessage(mErrorMessage,mSite);
    end;
  end;
end;

procedure UsageAllDeposit(AFV_HeaderBO: TNxCustomBusinessObject);
var
  mImportMan: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mZLV_List, mDZLV_List: TStringList;
  mOS: TNxCustomObjectSpace;
  i, x: integer;
  mOPRS_OID, mDZLV_OID, mSQL, mRowOID: string;
  mSumDZLVAmount, mMaxAmount, mDZLVAmount: Extended;

  mIssuedDepositInvoice, mIssuedInvoice, mIssuedDepositUsage, mHeaderBO: TNxCustomBusinessObject;
  mDataset: TMemoryDataset;
  mRecOrder_OID, mZLV_OID: string;
begin
  OutputDebugString('UsageAllDeposit - start');
  // nejdrive dohledam zdrohjovou OP - jen jedna pro jednu FV - musi zde platit
  mOS := AFV_HeaderBO.ObjectSpace;
  mSQL:= 'SELECT DISTINCT B.Provide_ID FROM IssuedInvoices2 A'+
       ' JOIN StoreDocuments2 B on B.ID = A.ProvideRow_ID'+
       ' WHERE A.Parent_ID = ''%s'' AND B.Provide_ID IS NOT NULL';
  mSQL := Format(mSQL, [AFV_HeaderBO.OID]);
  mRecOrder_OID := mOS.SQLSelectFirstAsString(mSQL,'');
  OutputDebugString('UsageAllDeposit - mRecOrder_OID: ' + mRecOrder_OID);
  if not NxIsEmptyOID(mRecOrder_OID) then begin
    mZLV_List := TStringList.Create;
    mDZLV_List := TStringList.Create;
    try
      //mExist_DZLV := False;
      //mSQL := 'select distinct ID from IssuedDInvoices where ReceivedOrder_ID = ''%s'' and Amount - UsedAmount > 0';
      mSQL := 'select distinct ID from IssuedDInvoices where ReceivedOrder_ID = ''%s'''; // jinak by to nefungovalo pro DZLV - je tim uz ZLV vycerpany
      mSQL := Format(mSQL, [mRecOrder_OID]);
      OutputDebugString('UsageAllDeposit - dohledani ZLV mSQL: ' + mSQL);
      mOS.SQLSelect(mSQL, mZLV_List);
      OutputDebugString('UsageAllDeposit - mZLV_List.Text: ' + mZLV_List.Text);
      for i := 0 to mZLV_List.Count - 1 do begin
        mZLV_OID := mZLV_List.Strings[i];
        // pokusim se dohledat pripadne DZLV pripojene k ZLV - pokud DZLV k ZLV najdu, neresim dlae castku daneho ZLV ale jen castku DZLV
        // ZLV se na FV zucotovava (nema vliv na castku FV), pokud je DZLV, tak se castka DZLV od castky FV odecita (DZLV ma vliv na castku FV)
        mSQL := 'select distinct DZLV.ID as DZLV_ID from IssuedDInvoices ZLV ' +
                'join IssuedDepositUsages IDU on IDU.DepositDocument_ID = ZLV.ID ' +
                'join VATIssuedDInvoices DZLV on IDU.PDocument_ID = DZLV.ID ' +
                'where ZLV.ID = ''%s''';
        mSQL := Format(mSQL, [mZLV_OID]);
        mDZLV_List.Clear;
        OutputDebugString('UsageAllDeposit - dohledani DZLV mSQL: ' + mSQL);
        mOS.SQLSelect(mSQL, mDZLV_List);
        OutputDebugString('UsageAllDeposit - mDZLV_List.Text: ' + mDZLV_List.Text);
        if mDZLV_List.Count > 0 then begin
          OutputDebugString('UsageAllDeposit - resim zuctovani ZLV');
          for x := 0 to mDZLV_List.Count - 1 do begin
            mDZLV_OID := mDZLV_List.Strings[x];
            // az zde otestuji, jestli je DZLV cerpatelny, pokud neni, nic nedelam
            mSQL := 'select AmountWithoutVAT - UsedAmountWithoutVAT from VATIssuedDInvoices where ID = ''%s''';
            mSQL := Format(mSQL, [mDZLV_OID]);
            OutputDebugString('UsageAllDeposit - castka DZLV mSQL: ' + mSQL);
            mDZLVAmount := mOS.SQLSelectFirstAsExtended(mSQL,0);
            if mDZLVAmount > 0 then begin
              mMaxAmount := AFV_HeaderBO.GetFieldValueAsFloat('Amount') - AFV_HeaderBO.GetFieldValueAsFloat('RoundingAmount'); // lubi ?? je ok ?
              mSumDZLVAmount := 0;
              mDataset := TMemoryDataset.Create(nil);
              try
                // pro jeden DZLV muzeme zuctovavat vice radek DZLV, po jednom, jinak to nefunguje
                mSQL := 'select (TAmountWithoutVAT - UsedAmountWithoutVAT - CreditAmountWithoutVAT) as SumAmount, ID as RowOID from VATIssuedDInvoices2 where RowType = 4 and Parent_ID = ''%s'' order by PosIndex';
                mSQL := Format(mSQL, [mDZLV_OID]);
                mOS.SQLSelect2(mSQL, mDataset);
                if mDataset.Active then begin
                  mDataset.First;
                  while not mDataset.Eof do begin
                    mDZLVAmount := mDataset.FieldByName('SumAmount').AsFloat;
                    mRowOID := mDataset.FieldByName('RowOID').AsString;
                    if mSumDZLVAmount >= mMaxAmount then begin
                      OutputDebugString('zuctovani DZLV castka je komplet zuctovana dle predpisu FV - vyskakuji');
                      Exit;
                    end;
                    mSumDZLVAmount := mSumDZLVAmount + mDZLVAmount;
                    if mSumDZLVAmount > mMaxAmount then begin
                      mDZLVAmount := mMaxAmount - (mSumDZLVAmount - mDZLVAmount);
                      OutputDebugString('zuctovani DZLV mohu zuctovat jen castecnou castku DZLV, prekrocila by predpis FV: ' + FloatToStr(mDZLVAmount));
                    end
                    else begin
                      OutputDebugString('zuctovani DZLV mohu zuctovat komplet castku radku DZLV: ' + FloatToStr(mDZLVAmount));
                    end;
                    mHeaderBO := mOS.CreateObject(Class_IssuedInvoice);
                    try
                      mHeaderBO.Load(AFV_HeaderBO.OID, nil); // znovunecteni FV kvuli osSaving
                      // pripravim si vstupni parametry pro ImportMana
                      mInputParams := TNxParameters.Create;
                      try
                        OutputDebugString('zuctovani DZLV do nove FV Nastavuji input params importmanageru');
                        mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                        mParam.AsString := AFV_HeaderBO.GetFieldValueAsString('DocQueue_ID');
                        OutputDebugString('mDZLVImportList.Text neni list: ' + mDZLV_OID);
                        OutputDebugString('DepositAmounts mDZLVAmount: ' + FloatToStr(mDZLVAmount));
                        mParam := mInputParams.GetOrCreateParam(dtString, 'DepositAmounts');
                        mParam.AsString := FloatToStr(mDZLVAmount);
                        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows');
                        mParam.AsString := mRowOID;
                        mImportMan := NxCreateDocumentImportManager(mOS, Class_VATIssuedDepositInvoice, Class_IssuedInvoice);
                        try
                          //mImportMan.AddInputDocuments(mDZLVImportList); nefunguje... takze po jednom..
                          mImportMan.AddInputDocument(mDZLV_OID);
                          mImportMan.OutputDocument := mHeaderBO; // opravuji existujici FV
                          mImportMan.LoadParams(mInputParams);
                          mImportMan.Execute;
                          mImportMan.CheckOutputDocument;
                          OutputDebugString('Zuctovani DZLV do FV Ukladani FV pomoci ImportMana - start');
                          mImportMan.OutputDocument.Save;
                          OutputDebugString('Zuctovani DZLV do FV Ukladani FV pomoci ImportMana - ulozeno ok');
                        finally
                          mImportMan.Free;
                        end;
                      finally
                        mInputParams.Free;
                      end;
                    finally
                      mHeaderBO.Free;
                    end;
                    mDataset.Next;
                  end;
                end;
              finally
                mDataset.Free;
              end;
            end;
          end;
        end
        else begin
          OutputDebugString('UsageAllDeposit - resim zuctovani ZLV');
          mIssuedDepositInvoice := mOS.CreateObject(Class_IssuedDepositInvoice);
          try
            mIssuedDepositInvoice.Load(mZLV_OID, nil);
            mIssuedInvoice := mOS.CreateObject(Class_IssuedInvoice);
            try
              mIssuedInvoice.Load(AFV_HeaderBO.OID, nil);
              if mIssuedDepositInvoice.GetFieldValueAsFloat('Amount') - mIssuedDepositInvoice.GetFieldValueAsFloat('UsedAmount') > 0 then begin
                mIssuedDepositUsage := NxCreateDepositUsage(mIssuedDepositInvoice, mIssuedInvoice);
                try
                  mIssuedDepositUsage.SetFieldValueAsFloat('LocalAmount', mIssuedDepositInvoice.GetFieldValueAsFloat('LocalAmount') - mIssuedDepositInvoice.GetFieldValueAsFloat('LocalUsedAmount'));
                  mIssuedDepositUsage.SetFieldValueAsFloat('Amount', mIssuedDepositInvoice.GetFieldValueAsFloat('Amount') - mIssuedDepositInvoice.GetFieldValueAsFloat('UsedAmount'));
                  mIssuedDepositUsage.Save;
                  OutputDebugString('UsageAllDeposit - zuctovani ZLV ulozeno');
                finally
                  mIssuedDepositUsage.Free;
                end;
              end
              else
                OutputDebugString('UsageAllDeposit - ZLV nelze zucotvat, je uz plne cerpany');
            finally
              mIssuedInvoice.Free;
            end;
          finally
            mIssuedDepositInvoice.Free;
          end;
        end;
      end;
    finally
      mZLV_List.Free;
      mDZLV_List.Free;
    end;
  end;
end;

Procedure CreateTransfer(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mOTBO, mOTRowBO, mRowBO:TNxCustomBusinessObject;
 mRows, mOTRows:TNxCustomBusinessMonikerCollection;
 i, j:integer;
 mAvailableQuantityOrigStore,mAvailableQuantityOtherStore:Extended;
begin
 mSite:=TComponent(Sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
    if NxMessageBox('Dotaz','Přejete si vytvořit převodku z  '+mBO.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
       j:=0;
       mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
       for i:=0 to mrows.Count-1 do begin
         mRowBO:=mrows.BusinessObject[i];
         mAvailableQuantityOrigStore:=mbo.ObjectSpace.SQLSelectFirstAsExtended('Select sum(quantity-bookedquantity) from storesubcards where storecard_id='+
                                      QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+' and store_id='+QuotedStr(mRowBO.GetFieldValueAsString('Store_ID')),0);
         if mRowBO.GetFieldValueAsString('Store_ID')='1000000101' then
          mAvailableQuantityOtherStore:=mbo.ObjectSpace.SQLSelectFirstAsExtended('Select sum(quantity-bookedquantity) from storesubcards where storecard_id='+
                                      QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+' and store_id='+QuotedStr('1200000101'),0)
         else
          mAvailableQuantityOtherStore:=mbo.ObjectSpace.SQLSelectFirstAsExtended('Select sum(quantity-bookedquantity) from storesubcards where storecard_id='+
                                      QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+' and store_id='+QuotedStr('1000000101'),0);
         if (mAvailableQuantityOrigStore=0) and (mAvailableQuantityOtherStore> mRowBO.GetFieldValueAsFloat('Quantity')) then begin
           if j=0 then begin
             mOTBO:=mbo.ObjectSpace.CreateObject(Class_OutgoingTransfer);
             mOTBO.New;
             mOTBO.Prefill;
             mOTBO.SetFieldValueAsString('Description',mBO.DisplayName);
             if mRowBO.GetFieldValueAsString('Store_ID')='1000000101' then mOTBO.SetFieldValueAsString('DocQueue_ID','3FE0000101') else
               mOTBO.SetFieldValueAsString('DocQueue_ID','X000000101');
             mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
             j:=1;
           end;
           mOTRowBO:=mOTRows.AddNewObject;
           mOTRowBO.Prefill;
           if mRowBO.GetFieldValueAsString('Store_ID')='1000000101' then
            mOTRowBO.SetFieldValueAsString('Store_ID','1200000101') else mOTRowBO.SetFieldValueAsString('Store_ID','1000000101');
           mOTRowBO.SetFieldValueAsString('StoreCard_ID',mRowBO.GetFieldValueAsString('StoreCard_ID'));
           mOTRowBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
           mOTRowBO.SetFieldValueAsString('Division_ID','1000000101');
         end;
       end;
       if Assigned(mOTBO) then begin
         if mOTBO.NeedSave then mOTBO.save;
       end;
    end;
 end;
end;


begin
end.