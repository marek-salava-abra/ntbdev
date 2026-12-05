// pri zmene polozky se provede nejaka akce
// tady se odchytava polozka firma, a na zaklade cizi firmy ( != CZ ) se nastavi konstantni symbol na 110
procedure AfterSetFieldValue_Hook(mDocument: TNxCustomBusinessObject; mFieldCode: Integer; mValue: TNxParameter; mOriginalValue: TNxParameter);
  begin
    try
      // pouze kdyz to je firma
      if (mFieldCode = mDocument.GetFieldCode('Firm_ID')) then
        begin
          // pouze kdyz ruzny od CZ
          if (mDocument.GetFieldValueAsString('Firm_ID.VATCountry_ID.Code') <> 'CZ') and (mDocument.GetFieldValueAsString('Firm_ID.VATCountry_ID') <> '0000000000') then
            begin
              mDocument.SetFieldValueAsString('ConstSymbol_ID','0000110000');
            end
          else
            begin
              mDocument.SetFieldValueAsString('ConstSymbol_ID','0000008000');
            end;
        end;
    except
    end;
  end;

begin
end.