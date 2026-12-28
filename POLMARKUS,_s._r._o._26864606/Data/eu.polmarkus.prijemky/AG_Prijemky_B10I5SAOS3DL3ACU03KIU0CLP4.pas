procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
  mUser:TNxCustomBusinessObject;
begin
  mUser:=Self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.load(NxGetActualUserID(self.BaseObjectSpace),nil);

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import PLIK';
  mAction.Hint := 'Naimportuje data z PLIKu';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportPLIK;
  mAction.OnUpdate := @OnUpdate;
  if mUser.OID='SUPER00000' then begin
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Hromadný import PLIK';
    mAction.Hint := 'Naimportuje data z PLIKu';
    mAction.Category := 'tabList';
    mAction.OnExecute := @MassImportPLIK;
  end;
end;

Procedure MassImportPLIK(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mOpenDlg:TOpenDialog;
 i,j,k,l:integer;
 mXMLHead:TNxScriptingXMLWrapper;
 mNotFoundList, mRCList:TStringList;
 mMessage, mStoreCard_ID, mCurrency_ID, mDocQueue_id, mStore_ID, mFPDocQueue_ID, mVatRate_ID:string;
 mRowBO, mBO:TNxCustomBusinessObject;
 mRows, mFPRows:TNxCustomBusinessMonikerCollection;
 mImportManager: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mLowRateSum, mHighRateSum:Extended;
begin
 mStore_ID:='1410000101';
 mDocQueue_id:='2K10000101';
 mFPDocQueue_ID:='5000000101';
 mSite:=TComponent(sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Title := 'Import dat z Polska';
 mOpenDlg.Options :=([ofAllowMultiSelect]);;
 mOpenDlg.Filter := 'Soubory XML (*.xml)| *.xml';
 mNotFoundList:=TStringList.create;
   if mOpenDlg.Execute then begin
    if mOpenDlg.Files.Count>0 then begin
           WaitWin.StartProgress('Kontroluji, prosím ...', '', mOpenDlg.Files.Count);
            for k:=0 to mOpenDlg.Files.Count-1 do begin
               mXMLHead:=TNxScriptingXMLWrapper.Create;
               mXMLHead.loadFromFile(mOpenDlg.Files.Strings[k]);
               if mXMLHead.getElementsCountInArray('Invoice-Lines.Line')>0 then begin
                  for i:=0 to mXMLHead.getElementsCountInArray('Invoice-Lines.Line')-1 do begin
                     mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.EAN'));
                     if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard2_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.SupplierItemCode'));
                     if NxIsEmptyOID(mStoreCard_ID) then begin
                       mNotFoundList.add(mXMLHead.getElementAsString('Invoice-Header.InvoiceNumber')+Chr(9)+
                         mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.LineNumber')+Chr(9)+
                         mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.EAN')+Chr(9)+
                         mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.SupplierItemCode')+chr(9)+
                         mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.ItemDescription'))
                     end;
                  end;
                end;
               mXMLHead.free;
               WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mOpenDlg.Files.Count));
               WaitWin.StepIt;
            end;
           WaitWin.Stop;
         if mNotFoundList.count>0 then begin
               mMessage:='Nenalezené položky ('+IntToStr(mNotFoundList.Count)+'), ukončuji:';
               for i:=0 to mNotFoundList.count-1 do begin
                 mMessage:=mMessage+#13#10+mNotFoundList.strings[i];
               end;
               NxShowSimpleMessage(mMessage,msite);
               exit;
         end else begin
           WaitWin.StartProgress('Vytvářím příjemky, čekejte ...', '', mOpenDlg.Files.Count);
           mRCList:=TStringList.create;
            for k:=0 to mOpenDlg.Files.Count-1 do begin
               mLowRateSum:=0;
               mHighRateSum:=0;
               mXMLHead:=TNxScriptingXMLWrapper.Create;
               mXMLHead.loadFromFile(mOpenDlg.Files.Strings[k]);
               mBO:=mOS.CreateObject(Class_ReceiptCard);
               mBO.New;
               mBO.Prefill;
               mCurrency_ID:=mOS.SQLSelectFirstAsString('Select id from currencies where code='+QuotedStr(mXMLHead.getElementAsString('Invoice-Header.InvoiceCurrency')),'');
               mBO.SetFieldValueAsString('Currency_ID', mCurrency_ID);
               mBO.SetFieldValueAsString('DocQueue_ID', mDocQueue_id);
               mBO.SetFieldValueAsString('Firm_ID','2VA0000101');
               mBO.SetFieldValueAsInteger('TradeType',2);
               mBO.SetFieldValueAsString('Country_ID','00000PL000');
               mBO.SetFieldValueAsDateTime('DocDate$Date',CFxDate.StrToDateEx(mXMLHead.getElementAsString('Invoice-Header.InvoiceDate'),'YYYY-MM-DD','-'));
               mBO.SetFieldValueAsString('Description','FP '+mXMLHead.getElementAsString('Invoice-Header.InvoiceNumber'));
               mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
               if mXMLHead.getElementsCountInArray('Invoice-Lines.Line')>0 then begin
                  for i:=0 to mXMLHead.getElementsCountInArray('Invoice-Lines.Line')-1 do begin
                     mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.EAN'));
                     if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard2_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.SupplierItemCode'));
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.Prefill;
                     mRowBO.SetFieldValueAsInteger('RowType',3);
                     mRowBO.SetFieldValueAsString('Store_ID',mStore_ID);
                     mRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                     mRowBO.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.InvoiceQuantity')));
                     mRowBO.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.InvoiceUnitNetPrice')));
                     mRowBO.SetFieldValueAsString('Division_ID','1000000101');
                     if mRowBO.GetFieldValueAsString('StoreCard_ID.VATRate_ID')='01200X0000' then mLowRateSum:=mLowRateSum + mRowBO.GetFieldValueAsFloat('TotalPrice');
                     if mRowBO.GetFieldValueAsString('StoreCard_ID.VATRate_ID')='02100X0000' then mHighRateSum:=mHighRateSum + mRowBO.GetFieldValueAsFloat('TotalPrice');
                  end;
                end;
               mBO.save;
               try
                  mInputParams := TNxParameters.Create;
                  mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                  mParam.AsString := mFPDocQueue_ID;
                  mParam := mInputParams.GetOrCreateParam(dtString,'ExpenseType_ID');
                  mParam.AsString := 'D100000101';
                  mParam := mInputParams.GetOrCreateParam(dtInteger, 'RowGroupingKind');
                  mParam.AsInteger := 2;
                  mParam := mInputParams.GetOrCreateParam(dtBoolean, 'AddToSourceGroups');
                  mParam.AsBoolean := True;
                  mImportManager := NxCreateDocumentImportManager(mOS, Class_ReceiptCard, Class_ReceivedInvoice);
                  mImportManager.AddInputDocument(mBO.OID);
                  mImportManager.SelectedHeader:=mImportManager.InputDocuments[0];
                  mImportManager.LoadParams(mInputParams);
                  mImportManager.Execute;
                  mImportManager.OutputDocument.SetFieldValueAsString('DocQueue_ID',mFPDocQueue_ID);
                  mImportManager.OutputDocument.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('Invoice-Header.InvoiceNumber'));
                  mImportManager.OutputDocument.SetFieldValueAsDateTime('DocDate$Date',CFxDate.StrToDateEx(mXMLHead.getElementAsString('Invoice-Header.InvoiceDate'),'YYYY-MM-DD','-'));
                  mImportManager.OutputDocument.SetFieldValueAsDateTime('DueDate$Date',CFxDate.StrToDateEx(mXMLHead.getElementAsString('Invoice-Header.InvoicePaymentDueDate'),'YYYY-MM-DD','-'));
                  mFPRows:=mImportManager.OutputDocument.GetCollectionMonikerForFieldCode(mImportManager.OutputDocument.GetFieldCode('Rows'));
                  for l:=0 to mFPRows.Count-1 do begin
                       if mFPRows.BusinessObject[l].GetFieldValueAsFloat('TAmountWithoutVAT')=mLowRateSum
                        then mFPRows.BusinessObject[l].SetFieldValueAsString('DRCVATRate_ID','01200X0000');
                       if mFPRows.BusinessObject[l].GetFieldValueAsFloat('TAmountWithoutVAT')=mHighRateSum
                        then mFPRows.BusinessObject[l].SetFieldValueAsString('DRCVATRate_ID','02100X0000');
                  end;
                  mImportManager.OutputDocument.save;
               except
                 NxShowSimpleMessage(ExceptionMessage,mSite);
               end;
               mBO.free;
               mXMLHead.free;
               WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mOpenDlg.Files.Count));
               WaitWin.StepIt;
            end;
           WaitWin.Stop;
          if mRCList.Count>0 then begin
            NxShowSimpleMessage('založil jsem '+IntToStr(mRCList.Count)+' příjemek',mSite);
          end;
         end;
    end;
   end;
end;

procedure OnUpdate(Sender: TObject);
var
  mSite: TDynSiteForm;
begin
  mSite := TDynSiteForm(TComponent(Sender).Site);
  TBasicAction(Sender).Enabled := mSite.Edit;
end;

Procedure ImportPLIK(Sender:TComponent);
var
 mSite:TSiteForm;
 mFileName, mStoreCard_ID:string;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j:integer;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRowBO, mBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mNotFoundList:TStringList;
 mMessage:string;
 mStore_ID, mDocQueue_id, mCurrency_ID:string;
begin
 mSite:=TComponent(sender).DynSite;
 mNotFoundList:=TStringList.create;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Title := 'Import dat z Polska';
 mOpenDlg.Filter := 'Soubory XML (*.xml)| *.xml';
 if mOpenDlg.Execute then begin
    mXMLHead:=TNxScriptingXMLWrapper.Create;
    mXMLHead.loadFromFile(mOpenDlg.FileName);
    mStore_ID:='1410000101';
    mDocQueue_id:='2K10000101';
    if NxSearch(mOpenDlg.FileName,'eshop',[srAll],0)>1 then begin
     mStore_ID:='3400000101';
     mDocQueue_ID:='2K00000101'
    end;
    mBO:=TDynSiteForm(mSite).CurrentObject;
    mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
    for j:=0 to mRows.count-1 do begin
      mrows.BusinessObject[j].MarkForDelete;
    end;
    try
     mCurrency_ID:=mOS.SQLSelectFirstAsString('Select id from currencies where code='+QuotedStr(mXMLHead.getElementAsString('Invoice-Header.InvoiceCurrency')),'');
    except

    end;
    if not(NxIsEmptyOID(mCurrency_ID)) then begin
     mBO.SetFieldValueAsString('Currency_ID', mCurrency_ID);
     mBO.SetFieldValueAsString('DocQueue_ID', mDocQueue_id);
     mBO.SetFieldValueAsInteger('TradeType',2);
     mBO.SetFieldValueAsString('Country_ID','00000PL000');
     mBO.SetFieldValueAsString('Description','FP '+mXMLHead.getElementAsString('Invoice-Header.InvoiceNumber'));
    end;
    mControl:= mSite.FindChildControl('tabRows.grdRows');
    mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
    if Assigned(mDataset) then begin
          mDataSet.DisableControls;
          if mXMLHead.getElementsCountInArray('Invoice-Lines.Line')>0 then begin
            for i:=0 to mXMLHead.getElementsCountInArray('Invoice-Lines.Line')-1 do begin
               mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.EAN'));
               if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard2_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.SupplierItemCode'));
               if NxIsEmptyOID(mStoreCard_ID) then begin
                 mNotFoundList.add(mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.LineNumber')+Chr(9)+mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.EAN')+Chr(9)+mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.SupplierItemCode')+chr(9)+mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.ItemDescription'))
               end;
            end;
            if mNotFoundList.count>0 then begin
               mMessage:='Nenalezené položky ('+IntToStr(mNotFoundList.Count)+'), ukončuji:';
               for i:=0 to mNotFoundList.count-1 do begin
                 mMessage:=mMessage+#13#10+mNotFoundList.strings[i];
               end;
               NxShowSimpleMessage(mMessage,msite);
               exit;
            end;
            for i:=0 to mXMLHead.getElementsCountInArray('Invoice-Lines.Line')-1 do begin
               mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.EAN'));
               if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard2_ID(mOS,mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.SupplierItemCode'));
               if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                 mRowBO:=mDataset.CreateBusinessObject;
                 mRowBO.Prefill;
                 mRowBO.SetFieldValueAsInteger('RowType',3);
                 mRowBO.SetFieldValueAsString('Store_ID',mStore_ID);
                 mRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                 mRowBO.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.InvoiceQuantity')));
                 mRowBO.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('Invoice-Lines.Line['+IntToStr(i)+'].Line-Item.InvoiceUnitNetPrice')));
                 //mRowBO.SetFieldValueAsFloat('TotalPrice',mXMLHead.getElementAsFloat('ORDER[0].Rows.Row['+IntToStr(i)+'].TamountWithoutVAT'));
                 mRowBO.SetFieldValueAsString('Division_ID','1000000101');
                end;
             end;
          end;
    end;
    TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
    mDataset.RefreshAndRestoreLastSelectedItem;
    mDataSet.EnableControls;
 end;
 //mNotFoundList.free;
end;

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT sc.ID FROM StoreCards sc left join storeunits su on su.parent_id=sc.id left join storeeans se on se.parent_id=su.id where se.Ean=''%s'' and sc.Hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetStoreCard2_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT sc.ID FROM StoreCards sc where sc.Code=''%s'' and sc.Hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;


begin
end.