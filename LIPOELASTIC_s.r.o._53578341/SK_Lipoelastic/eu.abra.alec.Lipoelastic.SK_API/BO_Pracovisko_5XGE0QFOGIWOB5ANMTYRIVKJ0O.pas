

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mOrigStore_ID:string;
 mJSON:TJSONSuperObject;
begin
  self.GetOriginalValue('X_Store_ID',mOrigStore_ID);
  if not(mOrigStore_ID=self.GetFieldValueAsString('X_Store_ID')) then begin
    mJSON:=TJSONSuperObject.Create;
    mJSON.S['workPlaceCode']:=self.GetFieldValueAsString('Code');
    mJSON.S['storeId']:=self.GetFieldValueAsString('X_Store_ID');
    //API POST
  end;
end;

begin
end.