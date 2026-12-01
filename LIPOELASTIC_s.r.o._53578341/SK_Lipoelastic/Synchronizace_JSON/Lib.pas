function POST_APINXSQLSELECT(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
	mParams: TNxParameters;
	mApplication: Variant;
	mCond: TNxDynSQLConditionKind;
	mDynSQL, mDataset: Variant;
	mResult: Double;
	mInfoType: String;
  mType,mFields,mTable,mWhere,mGroupBy,mOrderBy,mValues:string;
  mSMSQL:string;
  mr:TStringList;
  msBody:string;
  xxx:string;
  i, iField,iValue,ax:integer;
  a:string;
  mSeparator:string;
  mString:string;
  mJSONResult:TJSONSuperObject;
  mI:integer;
begin
	mType := AInput.S['Type'];
  mFields := AInput.S['Fields'];
  mTable := AInput.S['Table'];
  mWhere := AInput.S['Where'];
  mGroupBy := AInput.S['GroupBy'];
  mOrderBy := AInput.S['OrderBy'];
  mValues := AInput.S['Values'];
  mJSONResult:=TJSONSuperObject.create;

  if not NxIsBlank(mType) then begin
      if trim(UpperCase(mType))='INSERT' then begin
          try
                    mstring:= trim(mType) + ' INTO ' + trim(mTable) + ' (' + trim(mFields) +')' + ' values (' + mValues +')';

                    mJSONResult.S['mSQL']:=mString ;
                              mi:=AContext.SQLExecute(mString);
                              if mi=1 then begin
                                  mJSONResult.B['ResponseState']:=True ;
                                  mJSONResult.S['ResultFields']:=AInput.S['ID'] ;
                                  mJSONResult.S['API_state']:='200' ;
                              end;
                              if mi=0 then begin
                                  mJSONResult.B['ResponseState']:=False ;
                                  mJSONResult.S['ResultFields']:='' ;
                                  mJSONResult.S['API_state']:='400' ;
                              end;
            mJSONResult.I['Responsei']:=mi ;
          except
             mJSONResult.B['ResponseState']:=False ;
             mJSONResult.S['ResultFields']:='False' ;
             mJSONResult.S['API_state']:=IntToStr(mi) ;
             mJSONResult.S['ResultID']:='' ;
          end;

      end;

      if trim(UpperCase(mType))='DELETE' then begin
          try
                    mstring:= mType + ' from ' + mTable ;
                        if trim(mWhere)<>'' then  mstring:=mstring +' where ' + mWhere ;
                    mJSONResult.S['mSQL']:=mString ;
                         try
                              mi:=AContext.SQLExecute(mString);
                              if mi=1 then begin
                                  mJSONResult.B['ResponseState']:=True ;
                                  mJSONResult.S['ResultFields']:=NxSearchReplace(mr.Strings[0],'"','',[srAll]) ;
                                  mJSONResult.S['API_state']:='200' ;
                              end else begin
                                  mJSONResult.B['ResponseState']:=False ;
                                  mJSONResult.S['ResultFields']:='' ;
                                  mJSONResult.S['API_state']:='200' ;
                              end;
                         finally
                             mr.free;
                         end;
          except
             mJSONResult.B['ResponseState']:=False ;
             mJSONResult.S['ResultFields']:='False' ;
             mJSONResult.S['API_state']:='400' ;
          end;

      end;






      if trim(UpperCase(mType))='SELECT' then begin
          try
                    mstring:= mType + ' ' + mFields + ' from ' + mTable;
                        if trim(mWhere)<>'' then  mstring:=mstring +' where ' + mWhere ;
                        if trim(mGroupBy)<>'' then  mstring:=mstring +' group by ' + mGroupBy ;
                        if trim(mOrderBy)<>'' then  mstring:=mstring +' order by ' + mOrderBy ;
                    mJSONResult.S['mSQL']:=mString ;
                    mr:=TStringList.create;
                         try
                              AContext.sqlselect(mString,mr);
                              if mr.Count>0 then begin
                                  mJSONResult.B['ResponseState']:=True ;
                                  mJSONResult.S['ResultFields']:=NxSearchReplace(mr.Strings[0],'"','',[srAll]) ;
                                  mJSONResult.S['API_state']:='200' ;
                              end else begin
                                  mJSONResult.B['ResponseState']:=False ;
                                  mJSONResult.S['ResultFields']:='' ;
                                  mJSONResult.S['API_state']:='200' ;
                              end;
                         finally
                             mr.free;
                         end;
          except
             mJSONResult.B['ResponseState']:=False ;
             mJSONResult.S['ResultFields']:='False' ;
             mJSONResult.S['API_state']:='400' ;
          end;

      end;
  result := mJSONResult;
	end else begin
		RaiseException('Missing param info_type.');
	end;


end;

begin
end.