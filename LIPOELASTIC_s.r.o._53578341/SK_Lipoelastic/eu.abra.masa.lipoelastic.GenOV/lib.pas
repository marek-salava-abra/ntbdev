{
karty pro typ #BM, sklad s0103, stav pod existující spodní limit, doplnit do spodního limit, brát v potaz množství na OV, potvrzeno Quantity-deliverequantity, jen nevyřízené

SOVMAt
}



procedure GenOVMat(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mSCList,mLogs:TStringList;
 mBO, mRowBO, mStoreCardBO:TNxCustomBusinessObject;
 i:integer;
 mRows:TNxCustomBusinessMonikerCollection;
 mMissQuantity, mOrderedQuantity:Extended;
 mHeader_ID:string;
begin
  mSCList:=TStringList.Create;
  mLogs:=TStringList.Create;
  OS.SQLSelect('Select sc.id from storecards sc left join storesubcards ssb on sc.id=ssb.storecard_id where ssb.lowlimitquantity>0 '+
               ' and ssb.store_id=''6131000101'' and sc.StoreCardCategory_ID=''~00000000A'' and (ssb.quantity < ssb.LowLimitQuantity)', mSCList);
  if mSCList.Count>0 then begin
    for i:=0 to mSCList.count-1 do begin
      mStoreCardBO:=OS.CreateObject(Class_StoreCard);
      mStoreCardBO.Load(mSCList.strings[i],nil);
      mHeader_ID:=OS.SQLSelectFirstAsString('Select id from issuedorders where docqueue_id='+QuotedStr('57F2000101')+
                  ' and createdby_id='+QuotedStr('~S00000502')+' and firm_id='+QuotedStr(mStoreCardBO.GetFieldValueAsString('MainSupplier_ID.Firm_ID'))+' and docdate$date='+inttostr(trunc(date)),'');
      mBO:=OS.CreateObject(Class_IssuedOrder);
      if NxIsEmptyOID(mHeader_ID) then begin

      mBO.new;
      mBO.prefill;
      mBO.SetFieldValueAsString('DocQueue_ID','57F2000101');
      mBO.SetFieldValueAsString('Firm_ID',mStoreCardBO.GetFieldValueAsString('MainSupplier_ID.Firm_ID'));
      mBO.SetFieldValueAsInteger('TradeType',6);
      mBO.SetFieldValueAsString('Country_ID', '00000CZ000');
      mbo.SetFieldValueAsString('IntrastatDeliveryTerm_ID','D000000000');
      mBO.SetFieldValueAsString('IntrastatTransactionType_ID','1000000000');
      mBO.SetFieldValueAsBoolean('Confirmed',True);
      end else begin
        mBO.Load(mHeader_ID,nil);
      end;
      mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
      mMissQuantity:=OS.SQLSelectFirstAsExtended('Select lowlimitquantity-quantity from storesubcards where storecard_id='+QuotedStr(mSCList.Strings[i])+' and store_id=''6131000101'' ',0);
      mOrderedQuantity:=OS.SQLSelectFirstAsExtended('SELECT sum(a.quantity-a.deliveredquantity) FROM IssuedOrders2 A '+
                                                 'JOIN issuedorders IO ON IO.id = A.parent_id WHERE  A.RowType=3 '+
                                                 'AND ((IO.DocQueue_ID IN ('+Quotedstr('57F2000101')+')) '+
                                                 'AND (A.StoreCard_ID = '+QuotedStr(mSCList.Strings[i])+' ) AND '+
                                                 '(/* musime bohuzel doplnit podminku za neskladove radky, aby se  do vystupu dostaly ciste textove doklady */ '+
                                                 '((A.RowType=3 and A.Store_ID = '+QuotedStr('6131000101')+') or (A.RowType<>3)) ) AND (IO.confirmed = '+Quotedstr('A')+' ) AND '+
                                                 '(IO.closed = '+Quotedstr('N')+' ) AND (('+Quotedstr('N')+' = '+Quotedstr('A')+') OR (('+Quotedstr('N')+' = '+Quotedstr('N')+') AND (A.Revided_ID IS NULL)) ))',0);
      mLogs.Add(mStoreCardBO.DisplayName+'   Miss '+NxFloatToIBStr(mMissQuantity)+'  Order'+NxFloatToIBStr(mOrderedQuantity));
      if mMissQuantity-mOrderedQuantity>0 then begin
        mRowBO:=mRows.AddNewObject;
        mRowBO.Prefill;
        mRowBO.SetFieldValueAsInteger('RowType',3);
        mRowBO.SetFieldValueAsString('Store_ID','6131000101');
        mRowBO.SetFieldValueAsString('StoreCard_ID', mSCList.strings[i]);
        mRowBO.SetFieldValueAsFloat('Quantity', mMissQuantity-mOrderedQuantity);
        mRowBO.SetFieldValueAsString('Division_ID','5O10000101');
      end;
      mBo.Save;
      mbO.free;
    end;
  end;
  Success := True;
  LogInfoStr := 'Počet karet '+IntToStr(mSCList.count)+nxCrLf+mLogs.text+exceptionmessage;
end;

{
karty pro typ #BM, sklad s0103, stav pod existující spodní limit, doplnit do spodního limit, brát v potaz množství na OV, potvrzeno Quantity-deliverequantity, jen nevyřízené

SOVMAt
}



procedure GenOVMatmold(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mSCList,mLogs:TStringList;
 mBO, mRowBO, mStoreCardBO:TNxCustomBusinessObject;
 i:integer;
 mRows:TNxCustomBusinessMonikerCollection;
 mMissQuantity, mOrderedQuantity:Extended;
 mHeader_ID:string;
begin
  mSCList:=TStringList.Create;
  mLogs:=TStringList.Create;
  OS.SQLSelect('Select sc.id from storecards sc left join storesubcards ssb on sc.id=ssb.storecard_id where ssb.lowlimitquantity>0 '+
               ' and ssb.store_id=''6131000101'' and sc.StoreCardCategory_ID=''~S00000103'' and (ssb.quantity < ssb.LowLimitQuantity)', mSCList);
  if mSCList.Count>0 then begin
    for i:=0 to mSCList.count-1 do begin
      mStoreCardBO:=OS.CreateObject(Class_StoreCard);
      mStoreCardBO.Load(mSCList.strings[i],nil);
      mHeader_ID:=OS.SQLSelectFirstAsString('Select id from issuedorders where docqueue_id='+QuotedStr('6772000101')+
                  ' and createdby_id='+QuotedStr('~S00000502')+
                  ' and firm_id='+QuotedStr(mStoreCardBO.GetFieldValueAsString('MainSupplier_ID.Firm_ID'))+
                  ' and docdate$date='+inttostr(trunc(date)),'');
      mBO:=OS.CreateObject(Class_IssuedOrder);
      if NxIsEmptyOID(mHeader_ID) then begin

      mBO.new;
      mBO.prefill;
      mBO.SetFieldValueAsString('DocQueue_ID','6772000101');
      mBO.SetFieldValueAsString('Firm_ID',mStoreCardBO.GetFieldValueAsString('MainSupplier_ID.Firm_ID'));
      mBO.SetFieldValueAsInteger('TradeType',6);
      mBO.SetFieldValueAsString('Country_ID', '00000CZ000');
      mbo.SetFieldValueAsString('IntrastatDeliveryTerm_ID','D000000000');
      mBO.SetFieldValueAsString('IntrastatTransactionType_ID','1000000000');
      mBO.SetFieldValueAsBoolean('Confirmed',True);
      end else begin
        mBO.Load(mHeader_ID,nil);
      end;
      mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
      mMissQuantity:=OS.SQLSelectFirstAsExtended('Select lowlimitquantity-quantity from storesubcards where storecard_id='+QuotedStr(mSCList.Strings[i])+' and store_id=''6131000101'' ',0);
      mOrderedQuantity:=OS.SQLSelectFirstAsExtended('SELECT sum(a.quantity-a.deliveredquantity) FROM IssuedOrders2 A '+
                                                 'JOIN issuedorders IO ON IO.id = A.parent_id WHERE  A.RowType=3 '+
                                                 'AND ((IO.DocQueue_ID IN ('+Quotedstr('6772000101')+')) '+
                                                 'AND (A.StoreCard_ID = '+QuotedStr(mSCList.Strings[i])+' ) AND '+
                                                 '(/* musime bohuzel doplnit podminku za neskladove radky, aby se  do vystupu dostaly ciste textove doklady */ '+
                                                 '((A.RowType=3 and A.Store_ID = '+QuotedStr('6131000101')+') or (A.RowType<>3)) ) AND (IO.confirmed = '+Quotedstr('A')+' ) AND '+
                                                 '(IO.closed = '+Quotedstr('N')+' ) AND (('+Quotedstr('N')+' = '+Quotedstr('A')+') OR (('+Quotedstr('N')+' = '+Quotedstr('N')+') AND (A.Revided_ID IS NULL)) ))',0);
      mLogs.Add(mStoreCardBO.DisplayName+'   Miss '+NxFloatToIBStr(mMissQuantity)+'  Order'+NxFloatToIBStr(mOrderedQuantity));
      if mMissQuantity-mOrderedQuantity>0 then begin
        mRowBO:=mRows.AddNewObject;
        mRowBO.Prefill;
        mRowBO.SetFieldValueAsInteger('RowType',3);
        mRowBO.SetFieldValueAsString('Store_ID','6131000101');
        mRowBO.SetFieldValueAsString('StoreCard_ID', mSCList.strings[i]);
        if mStoreCardBO.GetFieldValueAsFloat('X_Davka_sici')>0 then
          mRowBO.SetFieldValueAsFloat('Quantity', NxRoundByValue(mMissQuantity-mOrderedQuantity,ctUp,mStoreCardBO.GetFieldValueAsFloat('X_Davka_sici')))
        else mRowBO.SetFieldValueAsFloat('Quantity', mMissQuantity-mOrderedQuantity);
        mRowBO.SetFieldValueAsString('Division_ID','5O10000101');
      end;
      if mRows.CountOfNotDeleted>0 then
       mBo.Save;
      mbO.free;
    end;
  end;
  Success := True;
  LogInfoStr := 'Počet karet '+IntToStr(mSCList.count)+nxCrLf+mLogs.text+exceptionmessage;
end;

begin
end.