function GenIntEAN(var ABO : TNxCustomBusinessObject;var APrefix : String) : string;
var
  mContext: TNxContext;
  mList: TStrings;
  mSQLSelect : string;
  mEAN : string;
  mEANPrefix : string;
  mNumEAN : Longint;
  mEANLen : integer;
  mSQL:string;
const
  cSQL =  'select max(cast(left(ean, 12) as varchar(12)) ) from StoreUnits where ean like ''%s'' ';
  //cSQL1 =  'select max(cast(left(ean, 12) as varchar(12)) ) from StoreUnits where ean like ''%s______'' ';
begin
  Result := '';
    //if aMode=1 then mSQL:=cSQL else mSQL:=cSQL1;
    //NxShowSimpleMessage(APrefix+' '+Format(cSQL, [APrefix]),nil);
    mSQLSelect := Format(cSQL, [APrefix]);
    mList := TStringList.Create;
    try
      mContext := NxCreateContext_1(ABO);
      try
        mContext.SQLSelect(mSQLSelect, mList);
      finally
        mContext.Free;
      end;
      if (mList.Count > 0) then begin
        mEAN := mList.Strings[0];
        //NxShowSimpleMessage(mEAN,nil);
        mEAN := Trim(mEAN);
        mEANPrefix := NxLeft(mEAN, 5);
        mEANLen := Length(mEAN);
        mEAN := NxRight(mEAN, mEANLen - 5);
        //NxShowSimpleMessage(mEAN,nil);
        mNumEAN := StrToInt(mEAN);
        mNumEAN := mNumEAN + 1;
        mEAN := IntToStr(mNumEAN);
        mEAN := NxPadL(mEAN, mEANLen - 5, '0');
        mEAN := mEANPrefix + mEAN;
        NxCorrectEAN13(mEAN);
        Result := mEAN;
      end;
    finally
      mList.Free;
    end;
end;




{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mMainUnitCode : string;
  mUnits : TNxCustomBusinessMonikerCollection;
  i : integer;
  mUnit : TNxCustomBusinessObject;
  mEAN : string;
begin
  if NxIsBlank(Self.GetFieldValueAsString('EAN')) and self.GetFieldValueAsBoolean('X_nova_polozka.X_closed') then begin
    mMainUnitCode := Self.GetFieldValueAsString('MainUnitCode');
    mUnits := Self.GetCollectionMonikerForFieldCode(Self.GetFieldCode('StoreUnits'));
    for i := 0 to mUnits.count - 1 do begin
      mUnit := mUnits.BusinessObject[i];
      if mUnit.GetFieldValueAsString('Code') = mMainUnitCode then begin
        if self.GetFieldValueAsBoolean('X_nova_polozka.X_closed') then
          mEAN := GenIntEAN(Self, '8596574%') else
          mEAN := GenIntEAN(Self, '2300000%');
        mUnit.SetFieldValueAsString('EAN', mEAN);
      end;
    end;
  end;
end;

begin
end.