uses 'eu.schaffer.poloautomat.fce', 'eu.schaffer.poloautomat.const';



procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Poloautomat';
    mAction.Hint := 'Poloautomatická fakturace';
    mAction.Category := 'tabList';
    mAction.OnExecute := @Poloautomat;
    mAction.OnUpdate := @ImportOnUpdate;
  end;


procedure ImportOnUpdate(Sender: TObject);
begin
  TBasicAction(Sender).Enabled := True;
end;

Procedure Poloautomat(sender:Tobject);
var
 mSite:TSiteForm;
 mOrderList, mTempOrderList, mSelectedHeaders, mListBOD, mListII, mFirmList2, mPrintBOD:TstringList;
 mOrder, mFirm, mBODRow, mBillOfDelivery, mBODforRO, mIssuedInvoice:TNxCustomBusinessObject;
 i, j, k, firms, BODs, l, z, temporder, t, n :Integer;
 mSQL, mFormID, mOrder_ID, mDynSource, mII_ID:String;
 mImportMan:TNxDocumentImportManager;
 mInputParams, mTestParams:TNxParameters;
 mParam:TNxParameter;
 mBODRows:TNxCustomBusinessMonikerCollection;
 mAvalQuantity, mReserverdQuantity, mRowType0Quantity:Extended;
 mFirmList, mBODList :TstringList;
 fOLE:Variant;
 IsInList:Boolean;
 mBODmanager, mSourceDocs:Variant;
 OS:TNxCustomObjectSpace;
 mTempString:String;
begin
  mSite:=TComponent(sender).DynSite;
  OS:=msite.BaseObjectSpace;
  mOrderList:=TStringList.Create;
  mFirmList2:=TStringList.create;
  mPrintBOD:=TStringList.create;
  msite.List.GetSelectedId(mOrderList);
  if NxMessageBox('Dotaz', 'Přejete si zpracovat objednávky?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
  for t:=0 to mOrderList.count-1 do begin
      if t=0 then mTempString:=QuotedStr(mOrderList.strings[0])
      else
      mTempString:=mTempString+','+QuotedStr(mOrderList.strings[t]);

  end;
 // NxShowSimpleMessage(mTempString,msite);
  for i:=0 to mOrderList.count-1 do begin
    //začátek
      mOrder:=os.CreateObject(Class_ReceivedOrder);
      mOrder.Load(mOrderList.strings[i],nil);
      //if not(mOrder.GetFieldValueAsBoolean('Firm_ID.X_MonthlyInvoice')) then begin
       if mFirmList2.count>0 then begin
         IsInList:=False;
         for z:=0 to mFirmList2.Count-1 do begin
           if mFirmList2.strings[z]=mOrder.GetFieldValueAsString('Firm_ID') then IsInList:=True;

         end;
         if not(IsInList) then mFirmList2.Add(mOrder.GetFieldValueAsString('Firm_ID'));
       end;
      if mFirmList2.Count=0 then mFirmList2.Add(mOrder.GetFieldValueAsString('Firm_ID'));
      //end;
    morder.Free;
  end;
     for n:=0 to mFirmList2.count-1 do begin
      mTempOrderList:=Tstringlist.Create;
      os.SQLSelect(Format('Select id from receivedorders where firm_id=''%s'' and id in('+mTempString+') order by docdate$date desc',[mFirmList2.strings[n]]),mTempOrderList);
        for temporder:=0 to mTempOrderList.count-1 do begin
           //NxShowSimpleMessage(mTempOrderList.strings[temporder]+' '+mFirmList2.strings[n],mSite);

         end;
                 mInputParams := TNxParameters.Create;
                 mTestParams := TNxParameters.Create;
                 mSelectedHeaders := TStringList.Create;
                 mOrder:=os.CreateObject(Class_ReceivedOrder);
                 morder.Load(mTempOrderList.strings[0], nil);
                 mSelectedHeaders.Add(mOrder.OID);
                 mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                 mParam.AsString := cBODDocQueue_ID;
                 mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                 mParam.AsString := mSelectedHeaders.Strings[0];
                 mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
                 mParam.AsString := mOrder.GetFieldValueAsString('Firm_ID');
                 mParam := mInputParams.GetOrCreateParam(dtString, 'FirmOffice_ID');
                 mParam.AsString := mOrder.GetFieldValueAsString('FirmOffice_ID');

                 mImportMan := NxCreateDocumentImportManager(OS, Class_ReceivedOrder, Class_BillOfDelivery);
                    try
                    mListBOD:=TStringList.Create;
                    mImportMan.AddInputDocuments(mTempOrderList);
                    mImportMan.LoadParams(mInputParams);
                    mImportMan.Execute;
                    mImportMan.CheckOutputDocument;
                    if Assigned(mImportMan.OutputDocument) then begin
                     mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', cBODDocQueue_ID); // musi byt...
                     mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mOrder.GetFieldValueAsString('Firm_ID'));
                     mImportMan.OutputDocument.SetFieldValueAsString('FirmOffice_ID', mOrder.GetFieldValueAsString('FirmOffice_ID'));
                     mimportMan.OutputDocument.SetFieldValueAsString('U_paymenttype_ID', mOrder.GetFieldValueAsString('PaymentType_ID'));
                     mBODRows:= mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                     for j:=0 to mBODRows.Count-1 do begin
                       mBODRow:=mBODRows.BusinessObject[j];
                       if mBODRow.GetFieldValueAsInteger('RowType')=0 then begin
                         mRowType0Quantity:=GetRowType0Quantity(OS,mBODRow.GetFieldValueAsString('ProvideRow_ID'));
                         if mRowType0Quantity>0 then mBODRow.MarkForDelete;


                       end;
                       if mBODRow.GetFieldValueAsInteger('RowType')=3 then begin

                         //mReserverdQuantity:=scrGetStoreCardReservedQuantity(OS, mBODRow.GetFieldValueAsString('Store_ID'), mBODRow.GetFieldValueAsString('StoreCard_ID'), mBODRow.GetFieldValueAsString('ProvideRow_ID'), Date );
                         mReserverdQuantity:=scrGetStoreCardOrderedQuantity(OS,mBODrow.GetFieldValueAsString('Storecard_ID'),mBODRow.GetFieldValueAsString('ProvideRow_ID'));
                         mAvalQuantity:=scrGetStoreCardQuantity(OS, mBODRow.GetFieldValueAsString('Store_ID'), mBODRow.GetFieldValueAsString('StoreCard_ID'))-mReserverdQuantity;
                         if (mAvalQuantity>0) and (mAvalQuantity<mBODRow.GetFieldValueAsFloat('Quantity')) then mBODRow.SetFieldValueAsFloat('Quantity',mAvalQuantity);
                         if (mAvalQuantity=0) or (mAvalQuantity<0) then mBODRow.MarkForDelete;
                       end;
                     end;
                     mBODRows:= mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                     if mBODRows.CountOfNotDeleted>0 then begin
                     ComplementAfterImport(TNxHeaderBusinessObject(mImportMan.OutputDocument));
                     mImportMan.OutputDocument.Save;

                     mListBOD.Add(mImportMan.OutputDocument.OID);
                     mPrintBOD.Add(mImportMan.OutputDocument.OID);
                     end;
                    end;
                    finally
                    // tady bude tisk DL
                    if mListBOD.Count>0 then begin
                    mFormID:='';
                    if NxIsEmptyOID(mOrder.GetFieldValueAsString('Firm_ID.U_BODForm_ID')) then mFormID:=cDefaultBODFormID else mFormID:=mOrder.GetFieldValueAsString('Firm_ID.U_BODForm_ID');
                    mDynSource:=GetDynSource(OS,mFormID);
                    try
                      //CFxReportManager.PrintByIDs(NxCreateContext(OS),mListBOD,mDynSource,mFormID,rtoPrint,pekPDF,'Kyocera FS-4100DN KX', '');
                      //CFxReportManager.PrintByIDs(NxCreateContext(OS),mListBOD,mDynSource,mFormID,rtoPrint,pekPDF,'Kyocera FS-4100DN KX', '');
                    finally
                    end;
                    end;
                    //
                    mListBOD.Free;
                    mImportMan.Free;
                    mSelectedHeaders.Free;
                    end;
                mInputParams.Free;

          //     end;





      mTempOrderList.free;
     end;




      // pouze DL
      //if not(mOrder.GetFieldValueAsBoolean('Firm_ID.X_MonthlyInvoice')) then begin

       {if true then begin
        if mOrder.GetFieldValueAsBoolean('IsAvailableForDelivery') and not(mOrder.GetFieldValueAsBoolean('X_Ignore')) then begin
                   }
      //konec pouze DL

   //end;
   NxShowSimpleMessage('Teď budu tvořit faktury',msite);
     //konec
   // tvorba faktur
    fOLE := GetAbraOLEApplication;
    //mFirmList:=TStringList.Create;
    //mSQL:='Select sd.firm_ID from storedocuments sd where sd.documenttype=''21'' and sd.docqueue_id=''L500000102'' and sd.finished=''N'' and sd.IsAvailableForDelivery=''A'' and sd.X_Ignore=''N''  group by sd.firm_ID ';
    //os.SQLSelect(mSQL,mFirmList);
    for firms:=0 to mFirmList2.count-1 do begin
        mBODList:=TStringList.Create;
        mSQL:='Select sd.id from storedocuments sd where sd.documenttype=''21'' and sd.docqueue_id=''L500000102'' and sd.finished=''N'' and sd.IsAvailableForDelivery=''A'' and sd.firm_id=''%s'' and sd.X_Ignore=''N'' ';
        os.SQLSelect(Format(mSQL,[mFirmList2.strings[firms]]),mBODList);
        //for BODs:=0 to mBODList.Count-1 do begin
        mSourceDocs := fOLE.CreateStrings;
        //for l:=0 to mBODList.count-1 do begin
          if mBODList.Count>0 then begin
          FillNxStringWithStringList(mSourceDocs,mBODList);
        //end;

                 mBillOfDelivery:=OS.CreateObject(Class_BillOfDelivery);
                 mBillOfDelivery.Load(mBODList.strings[0],nil);
                 //NxShowSimpleMessage(mBillOfDelivery.DisplayName,nil);
                 for l:=0 to mBODList.count-1 do begin
                 mBODforRO:=OS.CreateObject(Class_BillOfDelivery);
                 mBODforRO.Load(mBODList.strings[l],nil);
                 if(NxIsEmptyOID(mOrder_ID)) then mOrder_ID:=GetOrder_ID(os,mBODforRO.OID);
                 end;
             if not(mBillOfDelivery.GetFieldValueAsBoolean('Firm_ID.X_MonthlyInvoice')) then begin
                 mListII:=TStringList.create;
                // try
                 mBODmanager:= fOLE.CreateDocumentImportManager('050I5SAOS3DL3ACU03KIU0CLP4', 'O3BDOKTWEFD13ACM03KIU0CLP4');
                 mBODmanager.AddInputDocuments(mSourceDocs);
                 mBODmanager.SetParam('DocQueue_ID', cIIDocQueue_ID);
                 mBODmanager.SetParam('StoreDocQueue_ID',cBODDocQueue_ID);
                 mBODmanager.execute;


                    if Not(NxIsEmptyOID(mBODmanager.OutputDocument.ValueByName['ID']))then begin
                     mBODmanager.OutputDocument.ValueByName['DocQueue_ID']:= cIIDocQueue_ID; // musi byt...
                     mBODmanager.OutputDocument.ValueByName['Firm_ID']:=mBillOfDelivery.GetFieldValueAsString('Firm_ID');
                     mBODmanager.OutputDocument.ValueByName['FirmOffice_ID']:= mbillofdelivery.GetFieldValueAsString('FirmOffice_ID');
                     mBODmanager.OutputDocument.ValueByName['VatDate$Date']:= mBODmanager.OutputDocument.ValueByName['DocDate$Date'];
                     mBODmanager.OutputDocument.ValueByName['PaymentType_ID']:= mBillOfDelivery.GetFieldValueAsString('U_paymenttype_ID');
                     mBODmanager.OutputDocument.ValueByName['TransportationType_ID']:= mBillOfDelivery.GetFieldValueAsString('TransportationType_ID');
                     mII_ID:=mBODmanager.SaveOutputDocument;
                     mIssuedInvoice:=OS.CreateObject(Class_IssuedInvoice);
                     mIssuedInvoice.Load(mII_ID,nil);

                     if (mIssuedInvoice.GetFieldValueAsFloat('Amount')>cAmount) or ( mBODList.count>1) then
                      mListII.Add(mII_ID) else
                      mIssuedInvoice.Delete;

                     mIssuedInvoice.free;


                    end;
                   // finally
                    // tady bude tisk FV
                    if mListII.Count>0 then begin
                      mFormID:='';
                      if NxIsEmptyOID(mBillOfDelivery.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID')) then mFormID:=cDefaultIIFormID else mFormID:=mBillOfDelivery.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID');
                      mDynSource:=GetDynSource(OS,mFormID);
                      try
                         CFxReportManager.PrintByIDs(NxCreateContext(OS),mListII,mDynSource,mFormID,rtoPrint,pekPDF,'Kyocera FS-4100DN KX', '');
                         CFxReportManager.PrintByIDs(NxCreateContext(OS),mListII,mDynSource,mFormID,rtoPrint,pekPDF,'Kyocera FS-4100DN KX', '');
                      finally
                      end;
                      end;
                    //
                    mListII.Free;
                    //mBODmanager.Free;
                    //mSelectedHeaders.Free;
                   // end;
                //mInputParams.Free;
                end;
                //mBillOfDelivery.free;
               //end;




        end;
        mSourceDocs.clear;
       mBODList.Free;
    end;
  //finally

  //end;
  //konec faktury
   // konec faktur
  end;
  //tisk DL
  NxShowSimpleMessage('Tisk dodacích listů',msite);
  for t:=0 to mPrintBOD.count-1 do begin
      if t=0 then mTempString:=QuotedStr(mPrintBOD.strings[0])
      else
      mTempString:=mTempString+','+QuotedStr(mPrintBOD.strings[t]);

  end;
  mPrintBOD.Clear;
  os.SQLSelect('Select id from StoreDocuments where DocumentType=''21'' and IsAvailableForDelivery = ''A'' and finished=''N'' and id in('+mTempString+')',mPrintBOD);

  for i:=0 to mPrintBOD.count-1 do begin
                    mBillOfDelivery:=os.CreateObject(Class_BillOfDelivery);
                    mBillOfDelivery.Load(mPrintBOD.strings[i],nil);
                    mListBOD:=TStringList.Create;
                    mListBOD.Add(mBillOfDelivery.OID);
                    mFormID:='';
                    if NxIsEmptyOID(mBillOfDelivery.GetFieldValueAsString('Firm_ID.U_BODForm_ID')) then mFormID:=cDefaultBODFormID else mFormID:=mBillOfDelivery.GetFieldValueAsString('Firm_ID.U_BODForm_ID');
                    mDynSource:=GetDynSource(OS,mFormID);
                    try
                      CFxReportManager.PrintByIDs(NxCreateContext(OS),mListBOD,mDynSource,mFormID,rtoPrint,pekPDF,'Kyocera FS-4100DN KX', '');
                      CFxReportManager.PrintByIDs(NxCreateContext(OS),mListBOD,mDynSource,mFormID,rtoPrint,pekPDF,'Kyocera FS-4100DN KX', '');
                    finally
                    end;
                    mBillOfDelivery.free;
                    mListBOD.free;
  end;

  //konec tisku
  NxShowSimpleMessage('Hotovo',msite);
end;


begin
end.