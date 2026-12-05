procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode = self.GetFieldCode('TradeType') then begin
    if self.GetFieldValueAsInteger('TradeType') = 2 then begin
      self.SetFieldValueAsString('IntrastatTransactionType_ID','6001000000'); // povaha transakce 21
      self.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000'); // druh dopravy intrastat 3 - silniční
    end;
  end;
end;

begin
end.