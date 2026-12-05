// pri zmene polozky se provede nejaka akce
// tady se odchytava polozka tradetype
procedure AfterSetFieldValue_Hook(mDocument: TNxCustomBusinessObject; mFieldCode: Integer; mValue: TNxParameter; mOriginalValue: TNxParameter);
  var
   mDocumentRowList: TNxCustomBusinessMonikerCollection;
   mDocumentRow: TNxCustomBusinessObject;
   i: Integer;
  begin
    try
      // pouze kdyz to je firma
      if ((mFieldCode = mDocument.GetFieldCode('TradeType')) and (mValue.AsString <> mOriginalValue.AsString)) then
        begin
          OutputDebugString('Jedna se o zmenu TradeType: ' + mValue.AsString);
          // jedna se o TradeType = Jina Zeme EU = 2
          if(mValue.AsString = '2') then
            begin
              OutputDebugString('Jedna se o TradeType = 2');
              mDocumentRowList:= mDocument.GetLoadedCollectionMonikerForFieldCode(mDocument.GetFieldCode('ROWS'));
              OutputDebugString('Pocet radku na dokladu = ' + IntToStr(mDocumentRowList.Count()));
              for i:= 0 to mDocumentRowList.Count() - 1 do
                begin
                  mDocumentRow:= mDocumentRowList.BusinessObject[i];
                  // jedna se o skladovou kartu balneho
                  if(mDocumentRow.GetFieldValueAsString('StoreCard_ID') in ['1MA2000101']) then
                    begin

                      OutputDebugString('Je to balne');

                      // nastavuji ESL
                      OutputDebugString('Nastavuji ESL');
                      mDocumentRow.SetFieldValueAsString('ESLIndicator_ID', '4000000000');

                      // nastavuji DphIndex
                      OutputDebugString('Nastavuji Index DPH');
                      mDocumentRow.SetFieldValueAsString('VATIndex_ID', '3B00000000');

                    end;
                end;
            end;
        end;
    except
    end;
  end;

procedure Prefill_Hook(mDocument: TNxCustomBusinessObject);
  begin
    try
      // prednastavi DL
      mDocument.SetFieldValueAsString('StoreDocQueue_ID', 'K000000101');
    except
    end;
  end;

begin
end.