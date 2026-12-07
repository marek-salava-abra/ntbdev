procedure Check10percent (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mStoreCardList:TStringList;
  mQuantity,mLowLimitQ, mOrderedQ:extended;
  i:integer;
  mMessage, mOrder_ID:string;
  mOrderBO:TNxCustomBusinessObject;
begin
  mStoreCardList:=TStringList.create;
  mMessage:='';
  OS.SQLSelect('Select storecard_id from storesubcards where X_MOQ>0',mStoreCardList);
  if mStoreCardList.count>0 then begin
    for i:=0 to mStoreCardList.count-1 do begin
       mQuantity:=os.SQLSelectFirstAsExtended('Select sum(quantity-bookedquantity) from storesubcards where storecard_id='+Quotedstr(mStoreCardList.strings[i])+
                                           ' and store_id in (''1200000101'') ',0);
       mLowLimitQ:=os.SQLSelectFirstAsExtended('Select sum(lowlimitquantity) from storesubcards where storecard_id='+Quotedstr(mStoreCardList.strings[i])+
                                           ' and store_id in (''1200000101'') ',0);
       mOrderedQ:=os.SQLSelectFirstAsExtended('Select sum(io2.quantity-io2.deliveredquantity) from issuedorders io left join issuedorders2 io2 on io2.parent_id=io.id '+
                                              ' where io2.storecard_id='+Quotedstr(mStoreCardList.strings[i])+ ' and io.confirmed=''A'' and io.issued=''N'' and io.closed=''N'' and io.docqueue_id=''2FI0000101'' '+
                                              ' and io2.store_id in (''1200000101'') ',0);
       if (mQuantity<(mLowLimitQ*0.1)) then begin
          if mOrderedQ>0 then begin
             mOrder_ID:=os.SQLSelectFirstAsString('Select distinct io.id from issuedorders io left join issuedorders2 io2 on io2.parent_id=io.id '+
                                              ' where io2.storecard_id='+Quotedstr(mStoreCardList.strings[i])+ ' and io.confirmed=''A'' and io.issued=''N'' and io.closed=''N'' and io.docqueue_id=''2FI0000101'' '+
                                              ' and io2.store_id in (''1200000101'') ','');
             if not(NxIsEmptyOID(mOrder_ID)) then begin
               mOrderBO:=OS.CreateObject(Class_IssuedOrder);
               mOrderBO.load(mOrder_ID,nil);
                 mMessage:=mMessage+#13#10+mOrderBO.DisplayName+' '+os.SQLSelectFirstAsString('select name from storecards where id='+QuotedStr(mStoreCardList.Strings[i]),'');
               mOrderBO.free;
             end;
          end;
       end;
     end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure CreateOrders(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mStoreCardList:TStringList;
 mOrderBO, mOrderRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i:Integer;
 mStoreCard_ID, mOrder_ID, mSupplier_ID:string;
 mQuantity,mLowLimitQ, mOrderedQ:extended;
begin
  //zjistit karty které jsou pod spodní limit a nejsou výrobky
  // vytvoří OV na X_MOQ na dílčí skladové kartě na sklad Holasovice na dodavatele, který je na skladové kartě jako hlavní
  // objednávka je potvrzená
  // odečítat potvrzené nedodané objednávky
  mStoreCardList:=TStringList.create;
  OS.SQLSelect('Select storecard_id from storesubcards where X_MOQ>0',mStoreCardList);
  if mStoreCardList.count>0 then begin
    for i:=0 to mStoreCardList.count-1 do begin
       mQuantity:=os.SQLSelectFirstAsExtended('Select sum(quantity-bookedquantity) from storesubcards where storecard_id='+Quotedstr(mStoreCardList.strings[i])+
                                           ' and store_id in (''1200000101'') ',0);
       mLowLimitQ:=os.SQLSelectFirstAsExtended('Select sum(lowlimitquantity) from storesubcards where storecard_id='+Quotedstr(mStoreCardList.strings[i])+
                                           ' and store_id in (''1200000101'') ',0);
       mOrderedQ:=os.SQLSelectFirstAsExtended('Select sum(io2.quantity-io2.deliveredquantity) from issuedorders io left join issuedorders2 io2 on io2.parent_id=io.id '+
                                              ' where io2.storecard_id='+Quotedstr(mStoreCardList.strings[i])+ ' and io.confirmed=''A'' and io.issued=''N'' and io.closed=''N'' and io.docqueue_id=''2FI0000101'' '+
                                              ' and io2.store_id in (''1200000101'') ',0);
       if mLowLimitQ>(mQuantity+mOrderedQ) then begin
          mSupplier_ID:=os.SQLSelectFirstAsString('select sp.firm_id from suppliers sp left join storecards sc on sc.id=sp.storecard_id and sp.id=sc.mainsupplier_id where sc.id='+Quotedstr(mStoreCardList.strings[i]),'');
          if not(NxIsEmptyOID(mSupplier_ID)) then begin
             mOrder_ID:=os.SQLSelectFirstAsString('Select id from issuedorders where docqueue_id=''2FI0000101'' and firm_id='+QuotedStr(mSupplier_ID)+' and docdate$date='+NxFloatToIBStr(date),'');
             mOrderBO:=OS.CreateObject(Class_IssuedOrder);
             if NxIsEmptyOID(mOrder_ID) then begin
               mOrderBO.New;
               mOrderBO.Prefill;
               mOrderBO.SetFieldValueAsString('DocQueue_ID','2FI0000101');
               mOrderBO.SetFieldValueAsString('Firm_ID',mSupplier_ID);
               mOrderBO.SetFieldValueAsBoolean('Confirmed',True);
              end else begin
               mOrderBO.load(mOrder_ID,nil);
             end;
             mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
             mOrderRowBO:=mRows.AddNewObject;
             mOrderRowBO.Prefill;
             mOrderRowBO.SetFieldValueAsInteger('RowType',3);
             mOrderRowBO.SetFieldValueAsString('Store_ID','1200000101');
             mOrderRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCardList.Strings[i]);
             mOrderRowBO.SetFieldValueAsFloat('Quantity',OS.SQLSelectFirstAsExtended('Select X_MOQ from storesubcards where storecard_id='+QuotedStr(mStoreCardList.strings[i])+' and X_MOQ>0',1));
             mOrderRowBO.SetFieldValueAsString('Division_ID','1000000101');
             mOrderBO.save;
          end;
       end;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;



begin
end.