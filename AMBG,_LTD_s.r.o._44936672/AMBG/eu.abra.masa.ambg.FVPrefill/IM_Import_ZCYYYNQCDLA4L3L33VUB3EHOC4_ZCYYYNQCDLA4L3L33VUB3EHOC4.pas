procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
begin
  try
    if self.InputDocument.GetFieldValueAsInteger('TradeType') = 2 then begin
      //self.OutputDocument.SetFieldValueAsInteger('tradetype',2);
      self.OutputDocument.SetFieldValueAsString('IntrastatTransactionType_ID','6001000000'); // povaha transakce 21
      self.OutputDocument.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000'); // druh dopravy intrastat 3 - silniční
    end;
  except
  end;
end;

begin
end.