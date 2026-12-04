{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
//  mObj: TNxCustomBusinessObject;
  mSql: string;
begin
            try
//                mObj := Self.ObjectSpace.CreateObject('WEC02QYERNCL35CH000ILPWJF4');
                if not NxIsEmptyOID(Self.GetFieldValueAsString('PERSON_ID')) then begin

                  mSql := 'UPDATE PERSONS SET X_ESHOP_CONTACT = ' + QuotedStr(Self.GetFieldValueAsString('X_ESHOP_CONTACT')) + ', ' +
                        'X_ESHOP_MAIN_CONTACT = ' + QuotedStr(Self.GetFieldValueAsString('X_ESHOP_MAIN_CONTACT')) + ', ';

                  if not NxIsEmptyOID(Self.GetFieldValueAsString('X_REGION_ID')) then begin
                    mSql := mSql + 'X_REGION_ID = ' + QuotedStr(Self.GetFieldValueAsString('X_REGION_ID')) + ', ';
                  end;

                  if not NxIsEmptyOID(Self.GetFieldValueAsString('PICTURE_ID')) then begin
                    mSql := mSql + 'PICTURE_ID = ' + QuotedStr(Self.GetFieldValueAsString('PICTURE_ID')) + ', ';
                  end;

                  if not NxIsEmptyOID(Self.GetFieldValueAsString('X_ESHOP_DEPARTMENT_ID')) then begin
                    mSql := mSql + 'X_ESHOP_DEPARTMENT_ID = ' + QuotedStr(Self.GetFieldValueAsString('X_ESHOP_DEPARTMENT_ID')) + ', ' +
                  end;

                  mSql := mSql +
                        'X_POSINDEX = ' + QuotedStr(Self.GetFieldValueAsString('X_POSINDEX')) + ' ' +
                        'WHERE ID = ' + QuotedStr(Self.GetFieldValueAsString('PERSON_ID'));
                  SqlExecute(mSql, Self);

{                  mObj.Load(Self.GetFieldValueAsString('PERSON_ID'), nil);
                  mObj.SetFieldValueAsString('X_ESHOP_CONTACT', Self.GetFieldValueAsString('X_ESHOP_CONTACT'));
                  mObj.SetFieldValueAsString('X_ESHOP_MAIN_CONTACT', Self.GetFieldValueAsString('X_ESHOP_MAIN_CONTACT'));
                  mObj.SetFieldValueAsString('X_REGION_ID', Self.GetFieldValueAsString('X_REGION_ID'));
                  mObj.SetFieldValueAsString('PICTURE_ID', Self.GetFieldValueAsString('PICTURE_ID'));
                  mObj.SetFieldValueAsInteger('X_POSINDEX', Self.GetFieldValueAsInteger('X_POSINDEX'));
                  mObj.SetFieldValueAsString('X_ESHOP_DEPARTMENT_ID', Self.GetFieldValueAsString('X_ESHOP_DEPARTMENT_ID'));
                  mObj.Save();}
                end;
            finally
//              mObj.Free();
            end;
end;

function SqlExecute(sql: string; mObj: TNxCustomBusinessObject): Integer;
var
    mList: TStrings;
    mContext: TNxContext;
begin
    mList := TStringList.Create;
    Result := -1;
    try
        mContext := NxCreateContext_1(mObj);
        try
            Result := mContext.SQLExecute(sql);
        finally
            mContext.Free;
        end;
    finally
        mList.Free;
    end;
end;

begin
end.