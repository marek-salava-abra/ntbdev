function POST_ActivitySave(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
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

function POST_ActivityClone(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mActivity, mActivity2: TNxCustomBusinessObject;
  mActivity_ID:string;
  mFirm_ID, mFirmOffice_ID, mFOName,mHledam:string;
begin
 try
  mOS := AContext.GetObjectSpace;
  mActivity := mOS.CreateObject(Class_CRMActivity);
  mActivity.Load(AInput.S['ID'], nil);
  mActivity2:=mActivity.Clone;
  //mActivity2.SetFieldValueAsString('ActQueue_ID', mActivity.GetFieldValueAsString('ActQueue_ID'));
  mActivity2.SetFieldValueAsInteger('Status',1);
  mHledam:='Ne';
  mFirm_ID:=mOS.SQLSelectFirstAsString('Select firm_id from firms where id='+QuotedStr(mActivity.GetFieldValueAsString('Firm_ID')),'');
  if not(NxIsEmptyOID(mFirm_ID)) then begin
        mHledam:='ano';
        mFOName:=mOS.SQLSelectFirstAsString('Select name from firmOffices where id='+QuotedStr(mActivity.GetFieldValueAsString('BusOrder_ID.X_FirmOffice_ID')),'');
        mFirmOFfice_ID:= mOS.SQLSelectFirstAsString('Select id from firmOffices where name='+QuotedStr(mFOName)+
                                                                          ' and parent_id='+QuotedStr(mFirm_ID),'');
        mActivity2.SetFieldValueAsString('Firm_ID',mFirm_ID);
        mActivity2.SetFieldValueAsString('FirmOFfice_ID',mFirmOffice_ID);
  end;
  mActivity2.Save;
  mActivity_ID:=mActivity2.OID;
  mActivity2.free;
  Result := TJSONSuperObject.Create;
  Result.S['Input_ID'] := mActivity.OID;
  Result.S['Output_ID'] := mActivity_ID;
  Result.S['result'] := 'saved';
 except
  Result := TJSONSuperObject.Create;
  Result.S['result']:='error';
  Result.S['ExceptionMessage']:=ExceptionMessage;
  Result.S['hledam']:=mHledam;
  Result.S['SQLL']:='Select firm_id from firms where id='+QuotedStr(mActivity.GetFieldValueAsString('Firm_ID'));
  Result.S['SQL']:='Select id from firmOffices where name='+QuotedStr(mFOName)+' and parent_id='+QuotedStr(mFirm_ID);
 end;
end;

begin
end.