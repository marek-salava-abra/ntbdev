procedure GenData(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
begin
  mIDsList:=TStringList.create;
  OS.SQLSelect('Select sc.id from StoreSubCards ssc left join storecards sc on sc.id=ssc.storecard_id where (sc.id=''9082000101'') ', mIDsList);
  NxExportByIDs(NxCreateContext(OS),mIDsList,'OGQQA2C25JDL342N01C0CX3FCC','6730000101',0,'','c:\abra_export\a.txt');
  Success := True;
  LogInfoStr := NxGetTempDir+'   počet '+IntToStr(mIDsList.count);
end;

begin
end.