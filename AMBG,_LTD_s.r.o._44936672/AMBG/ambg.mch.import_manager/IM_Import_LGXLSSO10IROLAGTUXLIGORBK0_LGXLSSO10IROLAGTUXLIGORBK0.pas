procedure AfterFillOutputRowFromInputRow_Hook(mImportManager: TNxDocumentImportManager; mReceivedOrderRowBO: TNxCustomBusinessObject; mIssuedInvoiceRowBO: TNxCustomBusinessObject);
  var
    mReceivedOrderBO: TNxCustomBusinessObject;
    mTradeType: Integer;
  begin

    try

      OutputDebugString('ImportManager OP->FV');

      // kontroluji ze se jedna o skladovou kartu dopravy
      if(mIssuedInvoiceRowBO.GetFieldValueAsString('StoreCard_ID') in ['1MA2000101']) then
        begin

          OutputDebugString('Skladova karta = Balne');

          // kontroluji typ obchodu
          mReceivedOrderBO:= TNxRowBusinessObject(mReceivedOrderRowBO).Header.BusinessObject;
          mTradeType:= mReceivedOrderBO.GetFieldValueAsInteger('TradeType');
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