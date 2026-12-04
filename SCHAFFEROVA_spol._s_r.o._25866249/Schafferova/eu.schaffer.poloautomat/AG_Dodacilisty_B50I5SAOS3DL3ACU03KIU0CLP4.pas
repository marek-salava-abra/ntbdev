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
    mAction.Caption := 'Poloautomat DL';
    mAction.Hint := 'Poloautomatická fakturace';
    mAction.Category := 'tabList';
    mAction.OnExecute := @PoloautomatDL;
    mAction.OnUpdate := @ImportOnUpdate;
  end;


procedure ImportOnUpdate(Sender: TObject);
begin
  TBasicAction(Sender).Enabled := True;
end;

Procedure PoloautomatDL(sender:Tobject);
var
 mSite:TSiteForm;
 OS:TNxCustomObjectSpace;
 mBODList,mFirmList, mBODList2, mlistII:TStringList;
 mBoDBO, mBillOfDelivery, mBODforRO, mIssuedInvoice:TNxCustomBusinessObject;
 i,t,l, z:Integer;
 IsInList:Boolean;
 mTempString, mSQL, mOrder_ID, mII_ID, mFormID, mDynSource:String;
 mBODmanager, mSourceDocs:Variant;
 fOLE:Variant;
begin
  mSite:=TComponent(sender).DynSite;
  OS:=msite.BaseObjectSpace;
  mBODList:=TStringList.Create;
  mFirmList:=TStringList.create;
  msite.List.GetSelectedId(mBODList);
  if NxMessageBox('Dotaz', 'Přejete si zpracovat dodací listy?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
    for i:=0 to mBODList.count-1 do begin
    //začátek
      mBoDBO:=os.CreateObject(Class_BillOfDelivery);
      mBoDBO.Load(mBODList.strings[i],nil);
      if not(mBoDBO.GetFieldValueAsBoolean('X_Ignore')) and not(mBoDBO.GetFieldValueAsBoolean('Firm_ID.X_MonthlyInvoice')) then begin
       if NxIsBlank(mTempString) then mTempString:=QuotedStr(mBODList.Strings[i])
       else
       mTempString:=mTempString+','+QuotedStr(mBODList.Strings[i]);

       if mFirmList.count>0 then begin
         IsInList:=False;
         for z:=0 to mFirmList.Count-1 do begin
           if mFirmList.strings[z]=mBoDBO.GetFieldValueAsString('Firm_ID') then IsInList:=True;

         end;
         if not(IsInList) then mFirmList.Add(mBoDBO.GetFieldValueAsString('Firm_ID'));
       end;
      if mFirmList.Count=0 then mFirmList.Add(mBoDBO.GetFieldValueAsString('Firm_ID'));
      end;
    mBoDBO.Free;
  end;
  // tady mám firm list a tempstring plný DL které mohu likvidovat
  for t:=0 to mFirmList.Count-1 do begin
    mSQL:='Select sd.id from storedocuments sd where sd.docqueue_id=''L500000102'' and sd.finished=''N'' and sd.IsAvailableForDelivery=''A'' and sd.firm_id=''%s'' and sd.ID in ('+mTempString+')';
    mBODList2:=TStringList.Create;
    os.SQLSelect(Format(mSQL,[mFirmList.strings[t]]),mBODList2);
    mSourceDocs := fOLE.CreateStrings;
        //for l:=0 to mBODList.count-1 do begin
          if mBODList2.Count>0 then begin
          FillNxStringWithStringList(mSourceDocs,mBODList2);
        //end;

                 mBillOfDelivery:=OS.CreateObject(Class_BillOfDelivery);
                 mBillOfDelivery.Load(mBODList2.strings[0],nil);
                 //NxShowSimpleMessage(mBillOfDelivery.DisplayName,nil);
                 for l:=0 to mBODList2.count-1 do begin
                 mBODforRO:=OS.CreateObject(Class_BillOfDelivery);
                 mBODforRO.Load(mBODList2.strings[l],nil);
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
       mBODList2.Free;
    end;


  end;


end;


begin
end.