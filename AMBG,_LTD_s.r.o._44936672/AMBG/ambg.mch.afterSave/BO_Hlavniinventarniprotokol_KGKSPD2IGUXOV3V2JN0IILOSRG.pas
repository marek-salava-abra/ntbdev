procedure AfterSave_Hook(mProtocol: TNxCustomBusinessObject);
  var
    mStoreId: String;
    mSqlQuery: String;
    mSqlResult: TStringList;
    mStoreBO: TNxCustomBusinessObject;
    mDatumInventury: Integer;
  begin
    try
      if(mProtocol.GetFieldValueAsBoolean('Closed') = true) then
        begin
          OutputDebugString('Inventura uzavrena, mohu menit datum na skladu');
          mStoreId:= mProtocol.GetFieldValueAsString('Store_ID');
          mSqlQuery:= 'SELECT MAX(DateOfEnd$DATE) FROM MainInvProtocols WHERE Store_ID = ' + QuotedStr(mStoreId);
          mSqlResult:= TStringList.Create();
          mProtocol.ObjectSpace.SQLSelect(mSqlQuery, mSqlResult);
          if(mSqlResult.Count() > 0) then
            begin
              mDatumInventury:= StrToInt(mSqlResult[0]);
              mStoreBO:= mProtocol.ObjectSpace.CreateObject(Class_Store);
              mStoreBO.Load(mStoreId, nil);
              if(mStoreBO.GetFieldValueAsDateTime('U_DateInventrury') <> mDatumInventury) then
                begin
                  mStoreBO.SetFieldValueAsDateTime('U_DateInventrury', mDatumInventury);
                  mStoreBO.Save();
                end;
            end;
        end;
    except
      OutputDebugString(ExceptionMessage);
    end;
  end;

begin
end.