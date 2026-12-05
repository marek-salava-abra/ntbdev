procedure AfterSetFieldValue_Hook(mDocument: TNxCustomBusinessObject; mFieldCode: Integer; mValue: TNxParameter; mOriginalValue: TNxParameter);
  begin
    OutputDebugString('FV - Row - AfterSetFieldValue_Hook');
    OutputDebugString('  FieldCode = ' + IntToStr(mFieldCode));
    OutputDebugString('  OldValue = ' + mOriginalValue.AsString);
    OutputDebugString('  NewValue = ' + mValue.AsString);
    if (mFieldCode = mDocument.GetFieldCode('StoreCard_ID')) then
      begin
        OutputDebugString('FV - radek - nastavuji skladovou kartu');
        if (mDocument.GetFieldValueAsInteger('Parent_id.TradeType') = 2) then
          begin
            OutputDebugString('Trade type dokladu = 2');
            if (mDocument.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID') = '1200000101') then
              begin
                OutputDebugString('StoreCardCategory_ID = 1200000101');
                OutputDebugString('Nastavuji VatIndex = 3B00000000');
                mDocument.SetFieldValueAsString('VatIndex_ID','3B00000000');
              end;
          end;
      end;
  end;


begin
end.