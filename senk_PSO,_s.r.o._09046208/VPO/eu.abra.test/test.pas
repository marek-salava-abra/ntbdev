function POST_Test(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mActivity: TNxCustomBusinessObject;
begin
  mOS := AContext.GetObjectSpace;
  mActivity := mOS.CreateObject(Class_CRMActivity);
  mActivity.Load(AInput.S['ID'], nil);
  mActivity.Validate;
  //mActivity.Invalidate;
  mActivity.Save;

  Result := TJSONSuperObject.Create;
  Result.S['result'] := 'saved';
end;

function POST_TestClone(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mActivity, mActivity2: TNxCustomBusinessObject;
  mActivity_ID:string;
begin
  mOS := AContext.GetObjectSpace;
  mActivity := mOS.CreateObject(Class_CRMActivity);
  mActivity.Load(AInput.S['ID'], nil);
  mActivity2:=mActivity.Clone;
  mActivity2.SetFieldValueAsInteger('Status',1);
  mActivity2.Save;
  mActivity_ID:=mActivity2.OID;
  mActivity2.free;
  Result := TJSONSuperObject.Create;
  Result.S['Input_ID'] := mActivity.OID;
  Result.S['Output_ID'] := mActivity_ID;
  Result.S['result'] := 'saved';
end;

begin
end.