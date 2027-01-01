
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
 mLink_ID:String;
begin
  mLink_ID:=GetLink_ID(self.ObjectSpace,self.OID);
  if NxIsEmptyOID(mLink_ID) then begin
     mBO:=self.ObjectSpace.CreateObject(Class_StoreCardMenuItemLink);
     mBO.New;
     mbo.SetFieldValueAsString('StoreCard_ID',self.OID);
     mbo.SetFieldValueAsString('StoreMenuItem_ID','1I00000101');
     mbo.Save;

  end;

end;
function GetLink_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID : string) : String;
const
  cSQL = 'SELECT id FROM storecardmeNUITEMLINKS WHERE Storecard_ID=''%s'' and StoreMenuItem_ID=''1I00000101'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.