Const
      cDescription = 'Aut. zdanění';
      cRowtext = 'Zdanění zálohy: ';
      cDZL_Agenda = 'ZSR1DT11PBWOJ3MELFAGIQ22QO';
      cDZL_DocQueue_ID = '#000000032'; //řada dokladu DZV   /
      cVATRate_ID = '02100X0000';

procedure CreateDZV(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mDateList:tstringlist;
 i:Integer;
 mZL:TNxCustomBusinessObject;
 mOP_ID:string;
 mDate, mAmount:Extended;
 mMessage:string;
begin
  mMessage:='';
  try
  mList:=TStringList.Create;
  os.SQLSelect(format('SELECT a.ID FROM IssuedDInvoices A '+
                      'left join issueddepositUsages B on a.id=b.Depositdocument_id '+
                      'WHERE (A.Amount  = A.PaidAmount) '+
                      'AND (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= %s) and (PFD.DocDate$DATE < %s) '+
                      'and PFD.PDocumentType = '+QuotedStr('10')+' and PFD.PDocument_ID = A.ID)) and b.id is null',[IntToStr(Trunc(date-30)), IntToStr(trunc(date+1))]),mList);
  if mlist.Count>0 then begin
    for i:=0 to mlist.count-1 do begin
            mZL:=OS.CreateObject(Class_IssuedDepositInvoice);
            mZL.Load(mList.Strings[i],nil);
            //je na ZL co zúčtovat
            mAmount :=  mZL.GetFieldValueAsFloat('PaidAmount')- mZL.GetFieldValueAsFloat('UsedAmount');
            if mAmount > 0 then begin
              mOP_ID := mZL.GetFieldValueAsString('ReceivedOrder_ID');
              mDateList:=TStringList.Create;
              OS.SQLSelect(format('Select DocDate$Date from LastPaymentForDocument(''10'',''%s'') ',[mZL.OID]),mDateList);
              mDate:=NxIBStrToFloat(mDateList.strings[0]);
              if true then begin //not NxIsEmptyOID(mOP_ID) then begin
                //createDZL
                mMessage:=mMessage+#13#10+CreateDocDZL(mZL,mAmount, mOP_ID, mDate);
              end
              else begin
                //není vytvořeno z OP
              end;
            end
            else begin
              //není co zúčtovat
            end;

    end;
  end;
  except
   mMessage:='Dostal jsem se do EXCEPT';
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

Function CreateDocDZL(AZL:TNxCustomBusinessObject; mAMount: double; mOP_ID: string; ADate: Double):string;
var mManager : TNxDocumentImportManager ;
  mParams : TNxParameters;
  mRow, mRow_OP, mOP, mUsage, mUserXLink : TNxCustomBusinessObject;
  mRows, mRows_OP : TNxCustomBusinessMonikerCollection;
  mDate: TDateTime;
  mRowText, mVatRate_ID, mUsageID, mQuery, mAccID : string;
  mList : TStringList;
begin
  result := '';
  mManager := NxCreateDocumentImportManager(AZL.ObjectSpace,Class_IssuedDepositInvoice,Class_VATIssuedDepositInvoice);
  mOP := AZL.ObjectSpace.CreateObject(Class_ReceivedOrder);
  mParams := TNxParameters.Create();
  //mList := tStringlist.create;
  try
    if not NxIsEmptyOID(mOP_ID) then begin
      //potrebujeme radek objednávky
      mOP.Load(mOP_ID,nil);
      mRows_OP := mOP.GetLoadedCollectionMonikerForFieldCode(mOP.GetFieldCode('Rows'));
      mRow_OP := mRows_OP.BusinessObject[0];
      mVatRate_ID := mRow_OP.GetFieldValueAsString('VATRate_ID');
    end else begin //jinak to vememe z řádku ZL
      mRows_OP := AZL.GetLoadedCollectionMonikerForFieldCode(AZL.GetFieldCode('Rows'));
      mRow_OP := mRows_OP.BusinessObject[0];
      mVatRate_ID := cVATRate_ID;
    end;

    mManager.AddInputDocument(AZL.OID);
    mParams.GetOrCreateParam(dtFloat, 'DepositAmount').AsFloat := mAmount;
    mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := cDZL_DocQueue_ID;
    mParams.GetOrCreateParam(dtDateTime, 'VatDate').AsdateTime := mDate;
    mDate := ADate;
    mManager.LoadParams(mParams);
    mManager.Execute;
    mManager.OutputDocument.SetFieldValueAsDateTime('DocDate$DATE', mDate);
    mManager.OutputDocument.SetFieldValueAsDateTime('AccDate$DATE', mDate);
    mManager.OutputDocument.SetFieldValueAsDateTime('VATDate$DATE', mDate);
    mManager.OutputDocument.SetFieldValueAsBoolean('PricesWithVAT', True);
    //mManager.OutputDocument.SetFieldValueAsString('X_ContractNumber', mOP.GetFieldValueAsString('X_ContractNumber'));
    mManager.OutputDocument.SetFieldValueAsString('Description', NxLeft('Zúčtování '+AZL.DisplayName, 50));
    //JIPE doplněno dohledání období
     mManager.OutputDocument.SetFieldValueAsString('Period_ID',HledejID('ID','periods',
        'datefrom$date<=' + NxFloatToIBStr(mManager.OutputDocument.GetFieldValueAsDateTime('DocDate$date'))
         + ' and dateto$date > ' + NxFloatToIBStr(mManager.OutputDocument.GetFieldValueAsDateTime('DocDate$date')),'OID','',AZL.ObjectSpace));

    mRows := mManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mManager.OutputDocument.GetFieldCode('Rows'));
    mRow := mRows.AddNewObject;
    mRow.Prefill;
    mRow.SetFieldValueAsInteger('RowType',4);
    mRow.SetFieldValueAsString('Division_ID',mRow_OP.GetFieldValueAsString('Division_ID'));
    mRow.SetFieldValueAsString('VATRate_ID',mVatRate_ID);
    mRowText := cRowtext + AZL.GetFieldValueAsString('DisplayName');
    mRow.SetFieldValueAsString('Text',mRowText);
    mRow.SetFieldValueAsFloat('PaymentAmount',mAmount);
    mManager.OutputDocument.Save;
    Result := mManager.OutputDocument.OID;
    mUserXLink := AZL.ObjectSpace.CreateObject(Class_UserXLink);
    try
      mUserXLink.New;
      mUserXLink.Prefill;
      mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedDepositInvoice);
      mUserXLink.SetFieldValueAsString('Source_ID', AZL.OID);
      mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_VATIssuedDepositInvoice);
      mUserXLink.SetFieldValueAsString('Destination_ID', mManager.OutputDocument.OID);
      mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
      mUserXLink.Save;
    finally
      mUserXLink.Free;
    end;
    // FINE: úprava data zúčtování - nechtějí aktuální den, ale stejné datum jako zdanění
    mUsageID := HledejID('ID', 'IssuedDepositUsages', 'DepositDocument_ID = '+QuotedStr(AZL.OID)+' AND PDocument_ID = '+QuotedStr(mManager.OutputDocument.OID), '', '', AZL.ObjectSpace);
    if (not NxIsEmptyOID(mUsageID)) then begin
      mUsage := AZL.ObjectSpace.CreateObject(Class_IssuedDepositUsage);
      try
        mUsage.Load(mUsageID, nil);
        mUsage.SetFieldValueAsDateTime('PaymentDate$DATE', mDate);
        mUsage.SetFieldValueAsDateTime('AccDate$DATE', mDate);
        mUsage.Save;
      finally
        mUsage.Free;
      end;
      // doklad zúčtování musíme ručně přeúčtovat
      {mList := tStringlist.create;
      try
        mList.Add(mUsageID);
        CFxAccounting.ReAccount(Class_IssuedDepositUsage, mList);
      finally
        mList.Free;
      end; }

    end;

  finally
    mManager.Free;
    mOP.Free;
    mParams.free;
    //mList.Free;
  end;
end;

Function HledejID(What,Where,When,Alias,Res:string;mOS:TNxCustomObjectSpace):string;
 var
  mResult:TStrings;
  mSQL:String;
 begin
   try
     mResult := TStringList.Create;
     mSQL := 'Select '+ What +' from '+ Where + ' Where '+ When;
      //ShowMessage(mSQL);
      mOS.SQLSelect(mSQL, mResult);
      if (mResult.Count > 0) then begin
        Result:=mResult.Strings[0] ;
      end
      else begin
        Result:=Res;
      end;
    finally
      mResult := Nil;
    end;
 end;


begin
end.