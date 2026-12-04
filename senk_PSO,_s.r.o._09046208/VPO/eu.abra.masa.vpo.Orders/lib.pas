const
  cSourceStoreID = '1000000101';  // 154

function CanTransferRow(OS: TNxCustomObjectSpace; AOrderRow: TNxCustomBusinessObject;
  ATransferRows: TNxCustomBusinessMonikerCollection; ALogs: TStringList): Boolean;
var
  mStoreCardCode, mStoreCardID, mTodaySQL, mActiveReservationSQL: string;
  mReservationDate, mQuantity, mStoreQuantity, mReservedQuantity, mAvailableQuantity: Extended;
  i: Integer;
begin
  Result := False;
  mStoreCardCode := AOrderRow.GetFieldValueAsString('StoreCard_ID.Code');
  ALogs.Add(mStoreCardCode + ' (řádek ' + AOrderRow.OID + ')');
  if CompareText(mStoreCardCode, 'MN1') = 0 then begin
    ALogs.Add('Přeskočeno: karta MN1 je vyloučena z automatického převodu.');
    Exit;
  end;

  mStoreCardID := AOrderRow.GetFieldValueAsString('StoreCard_ID');
  mTodaySQL := IntToStr(Trunc(Date));
  mActiveReservationSQL := ' AND R.Reserved > R.Supplied AND R.Revided_ID IS NULL' +
    ' AND R.DateFrom$DATE <= ' + mTodaySQL +
    ' AND (R.DateTo$DATE = 0 OR R.DateTo$DATE >= ' + mTodaySQL + ')';

  mReservationDate := OS.SQLSelectFirstAsExtended(
    'SELECT COALESCE(MIN(R.DateFrom$DATE), -1) FROM Reservations R' +
    ' WHERE R.OwnerKind = 0 AND R.Owner_ID = ' + QuotedStr(AOrderRow.OID) +
    ' AND R.Store_ID = ' + QuotedStr(AOrderRow.GetFieldValueAsString('Store_ID')) +
    ' AND R.StoreCard_ID = ' + QuotedStr(mStoreCardID) + mActiveReservationSQL, -1);

  if mReservationDate = -1 then begin
    ALogs.Add('Přeskočeno: řádek nemá platnou nevyčerpanou rezervaci v cílovém skladu.');
    Exit;
  end;

  mQuantity := AOrderRow.GetFieldValueAsFloat('Quantity');
  mStoreQuantity := OS.SQLSelectFirstAsExtended(
    'SELECT COALESCE(SUM(Quantity), 0) FROM StoreSubCards' +
    ' WHERE StoreCard_ID = ' + QuotedStr(mStoreCardID) +
    ' AND Store_ID = ' + QuotedStr(cSourceStoreID), 0);
  mReservedQuantity := OS.SQLSelectFirstAsExtended(
    'SELECT COALESCE(SUM(R.Reserved - R.Supplied), 0) FROM Reservations R' +
    ' WHERE R.StoreCard_ID = ' + QuotedStr(mStoreCardID) +
    ' AND R.Store_ID = ' + QuotedStr(cSourceStoreID) + mActiveReservationSQL +
    ' AND R.DateFrom$DATE < ' + NxFloatToIBStr(mReservationDate), 0);

  mAvailableQuantity := mStoreQuantity - mReservedQuantity;
  // Řádky rozpracované převodky ještě nejsou odečtené ze skladového stavu.
  for i := 0 to ATransferRows.Count - 1 do
    if ATransferRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID') = mStoreCardID then
      mAvailableQuantity := mAvailableQuantity - ATransferRows.BusinessObject[i].GetFieldValueAsFloat('Quantity');

  ALogs.Add('Rezervace od = ' + DateToStr(mReservationDate) +
    ', množství řádku = ' + FloatToStr(mQuantity) +
    ', stav 154 = ' + FloatToStr(mStoreQuantity) +
    ', starší rezervace 154 = ' + FloatToStr(mReservedQuantity) +
    ', dostupné k převodu = ' + FloatToStr(mAvailableQuantity));
  // Skladová množství mají šest desetinných míst.
  Result := CompareValue(mAvailableQuantity, mQuantity, 0.0000005) > 0;
end;

procedure CreateTransfers(OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mList, mLogs:TStringList;
 mOTBO, mOTBORow, mOrderRow:TNxCustomBusinessObject;
 mHorizontalSplitter:string;
 mSQL381P, mSQL381B:string;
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
        mLogs.add(mHorizontalSplitter);
        if CanTransferRow(OS, mOrderRow, mOTRows, mLogs) then begin
          mOTBORow:=mOTRows.AddNewObject;
          mOTBORow.prefill;
          mOTBORow.SetFieldValueAsString('Store_ID', cSourceStoreID);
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
        mLogs.add(mHorizontalSplitter);
        if CanTransferRow(OS, mOrderRow, mOTRows, mLogs) then begin
          mOTBORow:=mOTRows.AddNewObject;
          mOTBORow.prefill;
          mOTBORow.SetFieldValueAsString('Store_ID', cSourceStoreID);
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
