procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if ((NxCheckBit(Self.State, osNew)) and (GetUserID(Self) = 'AUTO000000') and (not Self.GetFieldValueAsBoolean('SynchronizeAddress'))) then begin
    Self.SetFieldValueAsInteger('PosIndex', 0);
    Self.SetFieldValueAsBoolean('MassCorrespondence', false);
  end;
end;

function GetUserID(mObj: TNxCustomBusinessObject) : string;
var
    mCompanyCache: TNxCompanyCache;
    mContext: TNxContext;
    mUserID: string;
begin
    mContext := NxCreateContext_1(mObj);
    try
        mUserID := mContext.GetCompanyCache().GetUserID();
    finally
        mContext.Free;
    end;
    Result := mUserID;
end;

begin
end.