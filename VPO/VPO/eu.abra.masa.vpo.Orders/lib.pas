procedure CreateTransfers(OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mList, mLogs:TStringList;
 mOTBO, mOTBORow, mOrderRow:TNxCustomBusinessObject;
 mHorizontalSplitter:string;
 mSQL381P, mSQL381B:string;
 mStoreCard_ID:string;
 mQuantity, mStoreQuantity,mReservedQuantity:Extended;
 i:integer;
 mOTRows:TNxCustomBusinessMonikerCollection;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
begin
  mLogs:=TStringList.Create;
  mList:=TStringList.Create;
  mHorizontalSplitter:=GetHorizontalSplitter(50);
  mSQL381P:=    'SELECT a.id'#13#10 +
    'FROM'#13#10 +
    '  ReceivedOrders2 A'#13#10 +
    '  JOIN ReceivedOrders RO ON RO.ID = A.Parent_ID                       '#13#10 +
    'WHERE'#13#10 +
    '  1=1'#13#10 +
    'AND ((((RO.DOCQUEUE_ID IN (''1130000101'',''1F30000101'',''1I30000101'')) )) AND (((/* MUSIME BOHUZEL DOPLNIT PODMINKU ZA NESK' +
    'LADOVE RADKY, ABY SE DO VYSTUPU DOSTALY CISTE TEXTOVE DOKLADY */ ((A.ROWTYPE=3 AND A.STORE_ID IN (''~000000102'')) OR (A.ROWTYPE<>3)) ))) AND (RO.closed = ''N'' ) AND ( ( (((SELECT SUM(W.quantity) FROM storesubcards W WHERE W.store_id = A.store_id AND W.storecard_id = A.storecard_id) < (A.Quantity - A.DeliveredQuantity)) and ((A.Quantity - A.DeliveredQuantity) > 0)) and ((SELECT SUM(W.quantity) FROM storesubcards W WHERE W.store_id = A.store_id AND W.storecard_id = A.storecard_id) >0)  OR  (((SELECT SUM(W.quantity) FROM storesubcards W WHERE W.store_id = A.store_id AND W.storecard_id = A.storecard_id) <= 0) and((A.Quantity - A.DeliveredQuantity) > 0)) ) '#13#10 +
    ')AND ((''N'' = ''A'') OR ((''N'' = ''N'') AND (A.Revided_ID IS NULL)) ))'#13#10;
  mSQL381B:=    'SELECT a.id'#13#10 +
    'FROM'#13#10 +
    '  ReceivedOrders2 A'#13#10 +
    '  JOIN ReceivedOrders RO ON RO.ID = A.Parent_ID                       '#13#10 +
    'WHERE'#13#10 +
    '  1=1'#13#10 +
    'AND ((((RO.DOCQUEUE_ID IN (''1130000101'',''1F30000101'',''1I30000101'')) )) AND (((/* MUSIME BOHUZEL DOPLNIT PODMINKU ZA NESK' +
    'LADOVE RADKY, ABY SE DO VYSTUPU DOSTALY CISTE TEXTOVE DOKLADY */ ((A.ROWTYPE=3 AND A.STORE_ID IN (''~000000001'')) OR (A.ROWTYPE<>3)) ))) AND (RO.closed = ''N'' ) AND ( ( (((SELECT SUM(W.quantity) FROM storesubcards W WHERE W.store_id = A.store_id AND W.storecard_id = A.storecard_id) < (A.Quantity - A.DeliveredQuantity)) and ((A.Quantity - A.DeliveredQuantity) > 0)) and ((SELECT SUM(W.quantity) FROM storesubcards W WHERE W.store_id = A.store_id AND W.storecard_id = A.storecard_id) >0)  OR  (((SELECT SUM(W.quantity) FROM storesubcards W WHERE W.store_id = A.store_id AND W.storecard_id = A.storecard_id) <= 0) and((A.Quantity - A.DeliveredQuantity) > 0)) ) '#13#10 +
    ')AND ((''N'' = ''A'') OR ((''N'' = ''N'') AND (A.Revided_ID IS NULL)) ))'#13#10;
  mLogs.Add(mHorizontalSplitter);
  mLogs.add(DateTimeToStr(now)+' začátek');
  mLogs.add(mHorizontalSplitter);
  OS.SQLSelect(mSQL381P,mList);
  if mList.count>0 then begin
    mOTBO:=OS.CreateObject(Class_OutgoingTransfer);
    mOTBO.new;
    mOTBo.Prefill;
    mOTBO.SetFieldValueAsString('DocQueue_ID','L100000101');
    mOTBO.SetFieldValueAsString('Description','Auto převod na sklad 381P ze dne '+DateToStr(date));
    mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
    mLogs.Add(DateTimeToStr(now)+'  Počet záznamů pro sklad 381P: '+IntToStr(mList.count));
    mOrderRow:=OS.CreateObject(Class_ReceivedOrderRow);
    for i:=0 to mList.count-1 do begin
      mOrderRow.load(mList.Strings[i],nil);
      if not(mOrderRow.GetFieldValueAsBoolean('BusOrder_ID.closed')) then begin
        mStoreCard_ID:=mOrderRow.GetFieldValueAsString('StoreCard_ID');
        mQuantity:=mOrderRow.GetFieldValueAsFloat('Quantity');
        mStoreQuantity:=OS.SQLSelectFirstAsExtended('Select sum(quantity) from storesubcards where storecard_id='+QuotedStr(mStoreCard_ID)+' and store_id='+QuotedStr('1000000101'),0);
        mReservedQuantity:=NxEvalObjectExprAsFloat(mOrderRow,'NxGetReservedQuantity('+QuotedStr(mStoreCard_ID)+','+QuotedStr('1000000101')+')');
        mLogs.add(mHorizontalSplitter);
        mLogs.Add(mOrderRow.GetFieldValueAsString('StoreCard_ID.Code')+chr(9)+'množství: '+FloatToStr(mQuantity)+chr(9)+
                  'sklad 154: '+FloatToStr(mStoreQuantity)+chr(9)+ 'Rezervace: '+FloatToStr(mReservedQuantity));
        mLogs.add('Výpočet cílového množství do převodu množství:'+FloatToStr(mQuantity)+chr(9)+'sklad:'+FloatToStr(mStoreQuantity-mReservedQuantity));
        if mQuantity<=(mStoreQuantity-mReservedQuantity) then begin
          mOTBORow:=mOTRows.AddNewObject;
          mOTBORow.prefill;
          mOTBORow.SetFieldValueAsString('Store_ID', '1000000101');
          mOTBORow.SetFieldValueAsString('StoreCard_ID',mOrderRow.GetFieldValueAsString('StoreCard_ID'));
          mOTBORow.SetFieldValueAsFloat('Quantity',mOrderRow.GetFieldValueAsFloat('Quantity'));
          mOTBORow.SetFieldValueAsString('Qunit',mOrderRow.GetFieldValueAsString('Qunit'));
          mOTBORow.SetFieldValueAsString('Division_ID',mOrderRow.GetFieldValueAsString('Division_ID'));
          mOTBORow.SetFieldValueAsString('BusOrder_ID',mOrderRow.GetFieldValueAsString('BusOrder_ID'));
          mOTBORow.SetFieldValueAsString('BusTransaction_ID',mOrderRow.GetFieldValueAsString('BusTransaction_ID'));
        end;
      end;
    end;
    if mOTRows.CountOfNotDeleted>0 then begin
        mOTBO.save;
        mLogs.add(mOTBO.DisplayName);
        mInputParams := TNxParameters.Create;
        mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
        mParam.AsString := 'N100000101';
        mParam :=  mInputParams.GetOrCreateParam(dtString, 'Store_ID');
        mParam.AsString := '~000000102';  //381P
        mImportMan := NxCreateDocumentImportManager(OS, Class_OutgoingTransfer, Class_IncomingTransfer);
        mImportMan.AddInputDocument(mOTBO.OID);
        mImportMan.LoadParams(mInputParams);
        mImportMan.Execute;
        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','N100000101');
        mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mOTBO.GetFieldValueAsString('Firm_ID'));
        mImportman.OutputDocument.save;
        mLogs.add(mImportMan.OutputDocument.DisplayName);
        mImportMan.free;
    end;
    mOTBO.free;
    mOrderRow.free;
  end;
  mLogs.add(mHorizontalSplitter);
  OS.SQLSelect(mSQL381B,mList);
  if mList.count>0 then begin
    mOTBO:=OS.CreateObject(Class_OutgoingTransfer);
    mOTBO.new;
    mOTBo.Prefill;
    mOTBO.SetFieldValueAsString('DocQueue_ID','L100000101');
    mOTBO.SetFieldValueAsString('Description','Auto převod na sklad 381B ze dne '+DateToStr(date));
    mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
    mLogs.Add(DateTimeToStr(now)+'  Počet záznamů pro sklad 381B: '+IntToStr(mList.count));
    mOrderRow:=OS.CreateObject(Class_ReceivedOrderRow);
    for i:=0 to mList.count-1 do begin
      mOrderRow.load(mList.Strings[i],nil);
      if not(mOrderRow.GetFieldValueAsBoolean('BusOrder_ID.closed')) then begin
        mStoreCard_ID:=mOrderRow.GetFieldValueAsString('StoreCard_ID');
        mQuantity:=mOrderRow.GetFieldValueAsFloat('Quantity');
        mStoreQuantity:=OS.SQLSelectFirstAsExtended('Select sum(quantity) from storesubcards where storecard_id='+QuotedStr(mStoreCard_ID)+' and store_id='+QuotedStr('1000000101'),0);
        mReservedQuantity:=NxEvalObjectExprAsFloat(mOrderRow,'NxGetReservedQuantity('+QuotedStr(mStoreCard_ID)+','+QuotedStr('1000000101')+')');
        mLogs.add(mHorizontalSplitter);
        mLogs.Add(mOrderRow.GetFieldValueAsString('StoreCard_ID.Code')+chr(9)+'množství: '+FloatToStr(mQuantity)+chr(9)+
                  'sklad 154: '+FloatToStr(mStoreQuantity)+chr(9)+ 'Rezervace: '+FloatToStr(mReservedQuantity));
        mLogs.add('Výpočet cílového množství do převodu množství:'+FloatToStr(mQuantity)+chr(9)+'sklad:'+FloatToStr(mStoreQuantity-mReservedQuantity));
        if mQuantity<=(mStoreQuantity-mReservedQuantity) then begin
          mOTBORow:=mOTRows.AddNewObject;
          mOTBORow.prefill;
          mOTBORow.SetFieldValueAsString('Store_ID', '1000000101');
          mOTBORow.SetFieldValueAsString('StoreCard_ID',mOrderRow.GetFieldValueAsString('StoreCard_ID'));
          mOTBORow.SetFieldValueAsFloat('Quantity',mOrderRow.GetFieldValueAsFloat('Quantity'));
          mOTBORow.SetFieldValueAsString('Qunit',mOrderRow.GetFieldValueAsString('Qunit'));
          mOTBORow.SetFieldValueAsString('Division_ID',mOrderRow.GetFieldValueAsString('Division_ID'));
          mOTBORow.SetFieldValueAsString('BusOrder_ID',mOrderRow.GetFieldValueAsString('BusOrder_ID'));
          mOTBORow.SetFieldValueAsString('BusTransaction_ID',mOrderRow.GetFieldValueAsString('BusTransaction_ID'));
        end;
       end;
    end;
    if mOTRows.CountOfNotDeleted>0 then begin
        mOTBO.save;
        mLogs.Add(mHorizontalSplitter);
        mLogs.add(mOTBO.DisplayName);
        mInputParams := TNxParameters.Create;
        mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
        mParam.AsString := 'N100000101';
        mParam :=  mInputParams.GetOrCreateParam(dtString, 'Store_ID');
        mParam.AsString := '~000000001';  //381B
        mImportMan := NxCreateDocumentImportManager(OS, Class_OutgoingTransfer, Class_IncomingTransfer);
        mImportMan.AddInputDocument(mOTBO.OID);
        mImportMan.LoadParams(mInputParams);
        mImportMan.Execute;
        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','N100000101');
        mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mOTBO.GetFieldValueAsString('Firm_ID'));
        mImportman.OutputDocument.save;
        mLogs.add(mImportMan.OutputDocument.DisplayName);
        mImportMan.free;
    end;
    mOTBO.free;
    mOrderRow.free;
  end;

  mLogs.Add(mHorizontalSplitter);
  mLogs.add(DateTimeToStr(now)+' konec');
  mLogs.add(mHorizontalSplitter);
  Success := True;
  LogInfoStr := ''+NxCrLf+mLogs.text;
  mLogs.free;
end;

function GetHorizontalSplitter(aLength: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to aLength do
    Result := Result + '─';
end;


begin
end.