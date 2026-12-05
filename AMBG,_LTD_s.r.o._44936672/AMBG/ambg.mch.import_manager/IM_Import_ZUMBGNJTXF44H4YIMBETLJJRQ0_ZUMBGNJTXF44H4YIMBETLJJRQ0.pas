procedure AfterFillOutputRowFromInputRow_Hook(mImportManager: TNxDocumentImportManager; mBillOfDeliveryRowBO: TNxCustomBusinessObject; mIssuedInvoiceRowBO: TNxCustomBusinessObject);
  var
    //mReceivedOrderBO: TNxCustomBusinessObject;
    //mReceivedOrderID: String;
    mTradeType: Integer;
  begin

    try

      OutputDebugString('ImportManager DL->FV');

      // kontroluji ze se jedna o skladovou kartu dopravy
      if(mIssuedInvoiceRowBO.GetFieldValueAsString('StoreCard_ID') in ['1MA2000101']) then
        begin

          OutputDebugString('Skladova karta = Balne');

          // kontroluji typ obchodu
          //mReceivedOrderID:= mBillOfDeliveryRowBO.GetFieldValueAsString('Provide_ID');
          //mReceivedOrderBO:= mBillOfDeliveryRowBO.ObjectSpace.CreateObject(Class_ReceivedOrder);
          //mReceivedOrderBO.Load(mReceivedOrderID, nil);
          //mTradeType:= mReceivedOrderBO.GetFieldValueAsInteger('TradeType');
          mTradeType:= TNxRowBusinessObject(mBillOfDeliveryRowBO).Header.BusinessObject.GetFieldValueAsInteger('TradeType');
          OutputDebugString('OP TradeType = ' + IntToStr(mTradeType));

          if(mTradeType = 2) then
            begin

              OutputDebugString('Typ obchodu = EU osvobozene');

              // nastavuji ESL
              OutputDebugString('Nastavuji ESL');
              mIssuedInvoiceRowBO.SetFieldValueAsString('ESLIndicator_ID', '4000000000');

              // nastavuji DphIndex
              OutputDebugString('Nastavuji Index DPH');
              mIssuedInvoiceRowBO.SetFieldValueAsString('VATIndex_ID', '3B00000000');

            end;

        end;

    except

      OutputDebugString(ExceptionMessage);

    end;

  end;

begin
end.