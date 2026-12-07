procedure ExportQuantity(OS: TNxCustomObjectSpace;var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
begin
  mList:=TStringList.Create;
  OS.SqlSelect('Select sc.code,ssc.quantity from storesubcards ssc left join storecards sc on sc.id=ssc.storecard_id where ssc.store_id='+Quotedstr('1000000101'),mList);
  mList.SaveToFile('d:\abragen\_dataexchange\skylubequantity.csv');
  Success := True;
  LogInfoStr := '';
end;

begin
end.