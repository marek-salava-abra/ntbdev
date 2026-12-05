procedure AfterSave_Hook(mStoreSubCard_BO: TNxCustomBusinessObject);
  var
    mStoreCard_BO: TNxCustomBusinessObject;
  begin
    try
      OutputDebugString('SSC.AfterSave_Hook');
      // jedna se o sklad 001
      if(mStoreSubCard_BO.GetFieldValueAsString('Store_ID') = '1000000101') then
        begin
          OutputDebugString('Je to sklad 001');
          mStoreCard_BO:= mStoreSubCard_BO.ObjectSpace.CreateObject(Class_StoreCard);
          mStoreCard_BO.Load(mStoreSubCard_BO.GetFieldValueAsString('StoreCard_ID'), nil);
          mStoreCard_BO.SetFieldValueAsFloat('X_Store_1000000101_Quantity', mStoreSubCard_BO.GetFieldValueAsFloat('Quantity'));
          mStoreCard_BO.Save();
        end;
    except
      OutputDebugString(ExceptionMessage);
    end;
  end;

begin
end.