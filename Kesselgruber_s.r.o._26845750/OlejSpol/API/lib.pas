function POST_SPMAssemblyLists(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
begin
  Result:=TJSONSuperObject.create;
  try
    mBO:=AContext.GetObjectSpace.CreateObject(Class_SPMAssemblyList);
    mBO.Load(AInput.S['id'],nil);
    mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
    for i:=0 to mrows.Count-1 do begin
      if NxIsEmptyOID(mrows.BusinessObject[i].GetFieldValueAsString('Master_ID')) then
        mrows.BusinessObject[i].SetFieldValueAsFloat('QuantityProduced',mrows.BusinessObject[i].GetFieldValueAsFloat('Quantity'));
    end;
    mbo.SetFieldValueAsInteger('Status',2);
    mbo.save;
    Result.S['result']:='OK';
    Result.S['message']:='';
  except
   Result.S['result']:='Error';
   Result.S['message']:=ExceptionMessage;
  end;
end;
begin
end.