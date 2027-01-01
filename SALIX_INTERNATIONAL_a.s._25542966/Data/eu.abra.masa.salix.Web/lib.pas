

procedure GET_NOTE(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mOutputJSON:TJSONSuperObject;
  mBO:TNxCustomBusinessObject;
  mStoreCard_ID:String;
  mCode, mSQL:String;
begin
  mOutputJSON:=TJSONSuperObject.Create;
  mCode:=ARequest.GetQueryParamValue('code');
  try
       if not(NxIsBlank(mCode)) then begin

          mSQL:='Select sc.id from storecards sc left join storeunits su on su.parent_id=sc.id left join storeeans se on se.parent_id=su.id where sc.hidden=''N'' and se.ean='+QuotedStr(mCode);
          mStoreCard_ID:=AContext.SQLSelectFirstAsString(mSQL,'');
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
            mBO:=AContext.GetObjectSpace.CreateObject(Class_StoreCard);
            mBO.Load(mStoreCard_ID,nil);
            mOutputJSON.S['status']:='ok';
            mOutputJSON.S['code']:=mCode;
            mOutputJSON.S['note']:=mBO.GetFieldValueAsString('note');
            mOutputJSON.S['name']:=mBO.GetFieldValueAsString('name');
            mOutputJSON.S['ID']:=mBO.OID;
            mbo.free;
          end else begin
            mOutputJSON.S['status']:='error';
            mOutputJSON.S['code']:=mCode;
            mOutputJSON.S['note']:='';
            mOutputJSON.S['name']:='';
            mOutputJSON.S['ID']:='';
         end;
        end else begin
          mOutputJSON.S['status']:='error';
          mOutputJSON.S['code']:=mCode;
          mOutputJSON.S['note']:='';
          mOutputJSON.S['name']:='';
          mOutputJSON.S['ID']:='';
        end;
        CFxLog.SaveLog(AContext,'LOG','Code '+mCode,msql+nxCrLf+mStoreCard_ID+nxCrLf+mOutputJSON.AsString,2,now);
        AResponse.Body:=mOutputJSON.AsString;
        AResponse.SetHeader('Content-Type','application/json');
        AResponse.SetHeader('Access-Control-Allow-Origin', '*');
        AResponse.Status := 200;

  finally

  end;
end;

procedure POST_Note(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mHeaders: TStringList;
  mInputJSON, mOutputJSON:TJSONSuperObject;
  i: Integer;
  mBO:TNxCustomBusinessObject;
  mStoreCard_ID:String;
begin
  mInputJSON:=TJSONSuperObject.Create;
  mOutputJSON:=TJSONSuperObject.Create;
  mInputJSON:=TJSONSuperObject.ParseString(ARequest.Body,True);
  try
       if not(NxIsBlank(mInputJSON.S['code'])) then begin
          mStoreCard_ID:=AContext.SQLSelectFirstAsString('Select id from StoreCards where hidden=''N'' and ean='+QuotedStr(mInputJSON.S['code']),'');
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
            mBO:=AContext.GetObjectSpace.CreateObject(Class_StoreCard);
            mBO.Load(mStoreCard_ID,nil);
            mOutputJSON.S['status']:='ok';
            mOutputJSON.S['code']:=mInputJSON.S['code'];
            mOutputJSON.S['note']:=mBO.GetFieldValueAsString('note');
            mOutputJSON.S['name']:=mBO.GetFieldValueAsString('name');
            mOutputJSON.S['ID']:=mBO.OID;
            mbo.free;
          end else begin
            mOutputJSON.S['status']:='error';
            mOutputJSON.S['code']:=mInputJSON.S['code'];
            mOutputJSON.S['note']:='';
            mOutputJSON.S['name']:='';
            mOutputJSON.S['ID']:='';
         end;
        end else begin
          mOutputJSON.S['status']:='error';
          mOutputJSON.S['code']:=mInputJSON.S['code'];
          mOutputJSON.S['note']:='';
          mOutputJSON.S['name']:='';
          mOutputJSON.S['ID']:='';
        end;

        AResponse.Body:=mOutputJSON.AsString;
        AResponse.SetHeader('Content-Type','application/json');
        AResponse.Status := 200;
  finally
    mHeaders.Free;
  end;
end;

begin
end.