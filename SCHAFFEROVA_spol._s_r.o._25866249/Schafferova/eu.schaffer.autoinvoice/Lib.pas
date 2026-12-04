uses 'eu.schaffer.autoinvoice.fce';

Const
 cBODDocQueue_ID='L500000102'; //DLL
 cIIDocQueue_ID='G400000102';  //FVL
 cDefaultBODFormID='9P20000101';
 cDefaultIIFormID='2820000101';
 cAmount=500;



procedure FileQueue (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
var
 aBool:Boolean;
 str:String;
begin
  ProcessContinue := True;
  GenerateDocs(os,aBool,str);
end;

procedure GenerateDocs (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);

Var
 mOrderList, mSelectedHeaders, mListBOD, mListII:TstringList;
 mOrder, mFirm, mBODRow, mBillOfDelivery, mBODforRO, mIssuedInvoice:TNxCustomBusinessObject;
 i, j, k, firms, BODs, l :Integer;
 mSQL, mFormID, mOrder_ID, mDynSource, mII_ID:String;
 mImportMan:TNxDocumentImportManager;
 mInputParams, mTestParams:TNxParameters;
 mParam:TNxParameter;
 mBODRows:TNxCustomBusinessMonikerCollection;
 mAvalQuantity, mReserverdQuantity, mRowType0Quantity:Extended;
 mFirmList, mBODList, mDLList :TstringList;
 fOLE:Variant;
 mBODmanager, mSourceDocs:Variant;
begin
  try      // jen olomoucký sklad
   mSQL:='Select ro.id from receivedorders ro left join receivedorders2 ro2 on ro2.parent_id=ro.id where ro2.Quantity>ro2.deliveredquantity and ro2.store_id=''1000000102'' and ro2.deliverydate$date<%s and ro.closed=''N'' and ro.X_ignore=''N'' group by ro.id ';
   mOrderList:=TStringList.Create;
   os.SQLSelect(Format(mSQL,[inttostr(Trunc(date+1))]), mOrderList);
   for i:=0 to mOrderList.Count-1 do begin
      mOrder:=os.CreateObject(Class_ReceivedOrder);
      mOrder.Load(mOrderList.strings[i],nil);
      // pouze DL
      //if not(mOrder.GetFieldValueAsBoolean('Firm_ID.X_MonthlyInvoice')) then begin
        if true then begin
        if mOrder.GetFieldValueAsBoolean('IsAvailableForDelivery') and not(mOrder.GetFieldValueAsBoolean('X_Ignore')) then begin
                 mInputParams := TNxParameters.Create;
                 mTestParams := TNxParameters.Create;
                 mSelectedHeaders := TStringList.Create;
                 mSelectedHeaders.Add(mOrder.OID);
                 mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                 mParam.AsString := cBODDocQueue_ID;
                 mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                 mParam.AsString := mSelectedHeaders.Strings[0];
                 mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky&#xD;
                 mParam.AsString := mDLList.Text;
                 mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
                 mParam.AsString := mOrder.GetFieldValueAsString('Firm_ID');
                 mParam := mInputParams.GetOrCreateParam(dtString, 'FirmOffice_ID');
                 mParam.AsString := mOrder.GetFieldValueAsString('FirmOffice_ID');

                 mImportMan := NxCreateDocumentImportManager(OS, Class_ReceivedOrder, Class_BillOfDelivery);
                    try
                    mListBOD:=TStringList.Create;
                    mImportMan.AddInputDocument(mOrder.OID);
                    mImportMan.LoadParams(mInputParams);
                    mImportMan.Execute;
                    mImportMan.CheckOutputDocument;
                    if Assigned(mImportMan.OutputDocument) then begin
                     mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', cBODDocQueue_ID); // musi byt...
                     mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mOrder.GetFieldValueAsString('Firm_ID'));
                     mImportMan.OutputDocument.SetFieldValueAsString('FirmOffice_ID', mOrder.GetFieldValueAsString('FirmOffice_ID'));
                     mImportMan.OutputDocument.SetFieldValueAsString('U_paymenttype_ID', morder.GetFieldValueAsString('PaymentType_ID'));
                     mBODRows:= mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                     for j:=0 to mBODRows.Count-1 do begin
                       mBODRow:=mBODRows.BusinessObject[j];
                       if mBODRow.GetFieldValueAsInteger('RowType')=0 then begin
                         mRowType0Quantity:=GetRowType0Quantity(OS,mBODRow.GetFieldValueAsString('ProvideRow_ID'));
                         if mRowType0Quantity>0 then mBODRow.MarkForDelete;


                       end;
                       if mBODRow.GetFieldValueAsInteger('RowType')=3 then begin

                         mReserverdQuantity:=scrGetStoreCardReservedQuantity(OS, mBODRow.GetFieldValueAsString('Store_ID'), mBODRow.GetFieldValueAsString('StoreCard_ID'), mBODRow.GetFieldValueAsString('ProvideRow_ID'), Date );
                         mAvalQuantity:=scrGetStoreCardQuantity(OS, mBODRow.GetFieldValueAsString('Store_ID'), mBODRow.GetFieldValueAsString('StoreCard_ID'));
                         if (mAvalQuantity>0) and (mAvalQuantity<mBODRow.GetFieldValueAsFloat('Quantity')) then mBODRow.SetFieldValueAsFloat('Quantity',mAvalQuantity);
                         if mAvalQuantity=0 then mBODRow.MarkForDelete;
                       end;
                     end;
                     mBODRows:= mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                     if mBODRows.CountOfNotDeleted>0 then begin
                     ComplementAfterImport(TNxHeaderBusinessObject(mImportMan.OutputDocument));
                     mImportMan.OutputDocument.Save;

                     mListBOD.Add(mImportMan.OutputDocument.OID);
                     end;
                    end;
                    finally
                    // tady bude tisk DL
                    if mListBOD.Count>0 then begin
                    mFormID:='';
                    if NxIsEmptyOID(mOrder.GetFieldValueAsString('Firm_ID.U_BODForm_ID')) then mFormID:=cDefaultBODFormID else mFormID:=mOrder.GetFieldValueAsString('Firm_ID.U_BODForm_ID');
                    mDynSource:=GetDynSource(OS,mFormID);
                    try
                      CFxReportManager.PrintByIDs(NxCreateContext(OS),mListBOD,mDynSource,mFormID,rtoPrint,pekPDF,'Kyocera FS-4100DN KX', '');
                    finally
                    end;
                    end;
                    //
                    mListBOD.Free;
                    mImportMan.Free;
                    mSelectedHeaders.Free;
                    end;
                mInputParams.Free;

               end;



      end;
      //konec pouze DL
      morder.Free;
   end;
  finally

  end;
  // začátek faktury
 // Try
  fOLE := GetAbraOLEApplication;
    mFirmList:=TStringList.Create;
    mSQL:='Select sd.firm_ID from storedocuments sd where sd.documenttype=''21'' and sd.docqueue_id=''L500000102'' and sd.finished=''N'' and sd.IsAvailableForDelivery=''A'' and sd.X_Ignore=''N''  group by sd.firm_ID ';
    os.SQLSelect(mSQL,mFirmList);
    for firms:=0 to mFirmList.count-1 do begin
        mBODList:=TStringList.Create;
        mSQL:='Select sd.id from storedocuments sd where sd.documenttype=''21'' and sd.docqueue_id=''L500000102'' and sd.finished=''N'' and sd.IsAvailableForDelivery=''A'' and sd.firm_id=''%s'' and sd.X_Ignore=''N'' ';
        os.SQLSelect(Format(mSQL,[mFirmList.strings[firms]]),mBODList);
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
                     if not(NxIsEmptyOID(mBillOfDelivery.GetLoadedCollectionMonikerForFieldCode(mBillOfDelivery.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Provide_ID.ConstSymbol_ID'))) then
                     mBODmanager.outputDocument.valuebyname['ConstSymbol_ID']:=mBillOfDelivery.GetLoadedCollectionMonikerForFieldCode(mBillOfDelivery.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Provide_ID.ConstSymbol_ID');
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

  Success := True;
  LogInfoStr := '';
end;

procedure GenerateDocs2 (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);

Var
 mOrderList, mSelectedHeaders, mListBOD, mListII:TstringList;
 mOrder, mFirm, mBODRow, mBillOfDelivery, mBODforRO, mIssuedInvoice:TNxCustomBusinessObject;
 i, j, k, firms, BODs, l,mPocetFV :Integer;
 mSQL, mFormID, mOrder_ID, mDynSource, mII_ID:String;
 mImportMan:TNxDocumentImportManager;
 mInputParams, mTestParams:TNxParameters;
 mParam:TNxParameter;
 mBODRows:TNxCustomBusinessMonikerCollection;
 mAvalQuantity, mReserverdQuantity, mRowType0Quantity:Extended;
 mFirmList, mBODList :TstringList;
 fOLE:Variant;
 mBODmanager, mSourceDocs:Variant;
begin
   // začátek faktury
 // Try
  mPocetFV:=0;
  fOLE := GetAbraOLEApplication;
    mFirmList:=TStringList.Create;
    mSQL:='Select sd.firm_ID from storedocuments sd where sd.documenttype=''21'' and sd.docqueue_id=''L500000102'' and sd.finished=''N'' and sd.IsAvailableForDelivery=''A'' and sd.X_Ignore=''N'' group by sd.firm_ID ';
    os.SQLSelect(mSQL,mFirmList);
    for firms:=0 to mFirmList.count-1 do begin
        mBODList:=TStringList.Create;
        mSQL:='Select sd.id from storedocuments sd where sd.documenttype=''21'' and sd.docqueue_id=''L500000102'' and sd.finished=''N'' and sd.IsAvailableForDelivery=''A'' and sd.X_Ignore=''N'' and sd.firm_id=''%s'' ';
        os.SQLSelect(Format(mSQL,[mFirmList.strings[firms]]),mBODList);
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
             if (mBillOfDelivery.GetFieldValueAsBoolean('Firm_ID.X_MonthlyInvoice')) then begin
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
                     //if not(NxIsEmptyOID(mBillOfDelivery.GetLoadedCollectionMonikerForFieldCode(mBillOfDelivery.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Provide_ID.ConstSymbol_ID'))) then
                     //mBODmanager.outputDocument.valuebyname['ConstSymbol_ID']:=mBillOfDelivery.GetLoadedCollectionMonikerForFieldCode(mBillOfDelivery.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Provide_ID.ConstSymbol_ID');
                     mBODmanager.OutputDocument.ValueByName['TransportationType_ID']:= mBillOfDelivery.GetFieldValueAsString('TransportationType_ID');
                     if NxIsEmptyOID(mBODmanager.OutputDocument.ValueByName['TransportationType_ID']) then  mBODmanager.OutputDocument.ValueByName['TransportationType_ID']:='3000000102';
                     if NxIsEmptyOID(mBODmanager.OutputDocument.ValueByName['PaymentType_ID']) then  mBODmanager.OutputDocument.ValueByName['PaymentType_ID']:='1000000102';

                     mII_ID:=mBODmanager.SaveOutputDocument;
                     mIssuedInvoice:=OS.CreateObject(Class_IssuedInvoice);
                     mIssuedInvoice.Load(mII_ID,nil);

                     mListII.Add(mII_ID);

                     mIssuedInvoice.free;


                    end;
                   // finally
                    // tady bude tisk FV
                    if mListII.Count>0 then begin
                      mFormID:='';
                      if NxIsEmptyOID(mBillOfDelivery.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID')) then mFormID:=cDefaultIIFormID else mFormID:=mBillOfDelivery.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID');
                      mDynSource:=GetDynSource(OS,mFormID);
                      try
                      mPocetFV:=mPocetFV+1;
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

  Success := True;
  LogInfoStr := 'Vytvořil jsem '+IntToStr(mPocetFV)+ 'faktur';
end;

begin
end.