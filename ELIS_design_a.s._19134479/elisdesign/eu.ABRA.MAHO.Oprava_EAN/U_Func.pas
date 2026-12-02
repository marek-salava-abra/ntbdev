

procedure Aktualizace_EAN (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
begin
  Select_EAN(OS);
  Success := True;
  LogInfoStr := '';
end;

procedure Table_Update_EAN(OS: TNxCustomObjectSpace; slID: TStringList);
var
  i, j: integer;
  aStoreCard: TNxCustomBusinessObject;
  StoreUnitss   : TNxCustomBusinessMonikerCollection;
  StoreUnits : TNxCustomBusinessObject;
begin
  aStoreCard:= OS.CreateObject(Class_StoreCard);
  try
    for i:=0 to slID.Count-1 do
    begin
      aStoreCard.Load(slID.Strings(i), nil);
      StoreUnitss:=aStoreCard.GetLoadedCollectionMonikerForFieldCode(aStoreCard.GetFieldCode('StoreUnits'));
      if StoreUnitss.Count>0 then
      begin
        for j:=0 to StoreUnitss.Count-1 do
        begin
          StoreUnits:=StoreUnitss.BusinessObject(j);
          StoreUnits.SetFieldValueAsString('EAN'  , aStoreCard.GetFieldValueAsString('EAN'));
        end;
      end;
      aStoreCard.Save;
    end;
  finally
    aStoreCard.Free;
  end;
end;

procedure Select_EAN(OS: TNxCustomObjectSpace);
var slID: TStringList;
    SQL_Text: string;
begin
  slID:=TStringList.Create;
  SQL_Text:='select SC.ID from StoreCards sc join StoreUnits su on su.Parent_ID = sc.ID '+
          ' WHERE  SC.EAN <>'+QuotedStr('')+' and SU.EAN = '+QuotedStr(''); //+' and CHAR_LENGTH(SC.EAN) = 13';
  try
    OS.SQLSelect(SQL_Text, slID);
    if slID.count > 0 then Table_Update_EAN(OS,slID);
  finally
    slID.Free;
  end;
end;



begin
end.