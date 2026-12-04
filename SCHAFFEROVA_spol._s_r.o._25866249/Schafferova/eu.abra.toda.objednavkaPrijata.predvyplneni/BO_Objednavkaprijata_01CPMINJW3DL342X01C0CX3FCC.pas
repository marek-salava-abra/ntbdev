procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if ((AFieldCode=self.GetFieldCode('CURRENCY_ID')) and (Self.GetFieldValueAsString('CreatedBy_ID')= 'AUTO000000') and (Self.GetFieldValueAsString('CURRENCY_ID')= '0000EUR000') and (AValue.AsString <> AOriginalValue.AsString)) then begin
    {Cena na eshopu v EUR se pocita jinym kurzem z X_ESHOP_CURRRATE}
    Self.SetFieldValueAsFloat('CURRRATE', StrToFloat(SqlSelect('SELECT CAST(X_ESHOP_CURRRATE/REFCURRRATE AS DECIMAL(15,6)) FROM EXCHANGERATES2 ER2, EXCHANGERATES ER, CURRENCIES C WHERE ER.ID = ER2.PARENT_ID AND ER.CURRENCY_ID = C.ID AND C.ID = ' + QuotedStr(Self.GetFieldValueAsString('CURRENCY_ID')) + ' ORDER BY ER2.DATE$DATE DESC', Self)));
  end;
end;

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if ((Self.GetFieldValueAsString('CreatedBy_ID')= 'AUTO000000') and (Self.GetFieldValueAsString('CURRENCY_ID')= '0000EUR000')) then begin
    Self.SetFieldValueAsString('BANKACCOUNT_ID', '5500000101');
    {Self.SetFieldValueAsFloat('CURRRATE', StrToFloat(SqlSelect('SELECT CAST(CURRRATE/REFCURRRATE AS DECIMAL(15,6)) FROM EXCHANGERATES2 ER2, EXCHANGERATES ER, CURRENCIES C WHERE ER.ID = ER2.PARENT_ID AND ER.CURRENCY_ID = C.ID AND C.ID = ' + QuotedStr(Self.GetFieldValueAsString('CURRENCY_ID')) + ' ORDER BY ER2.DATE$DATE DESC', Self)));}
  end;
end;


function SqlSelect(sql: string; mObj: TNxCustomBusinessObject) : string;
var
    mList: TStrings;
    mContext: TNxContext;
begin
    mList := TStringList.Create;
    Result := '';
    try
        mContext := NxCreateContext_1(mObj);
        try
            mContext.SQLSelect(sql, mList);
        finally
            mContext.Free;
        end;
        if (mList.Count > 0) then
        begin
            if (VarIsStr(mList.Strings[0])) then
            begin
                Result := mList.Strings[0];
            end;
        end;
    finally
        mList.Free;
    end;
end;

begin
end.