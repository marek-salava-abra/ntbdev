procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  if self.InputDocument.GetFieldValueAsInteger('TradeType') = 2 then begin
    self.OutputDocument.SetFieldValueAsString('IntrastatTransactionType_ID','6001000000'); // povaha transakce 21
    self.OutputDocument.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000'); // druh dopravy intrastat 3 - silniční
  end;
end;

begin
end.