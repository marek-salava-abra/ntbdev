procedure ValidateObject(ABO: TNxCustomBusinessObject);
var
mQuantitySB:Extended;
mQuantityRO:Extended;
mSCBO,mSBBO:TNxCustomBusinessObject;

begin
  if (NxGetActualUserID_1(ABO)='3000000101') or (NxGetActualUserID_1(ABO)='3100000101')  or (NxGetActualUserID_1(ABO)='2100000101')   or (NxGetActualUserID_1(ABO)='1C00000101') then begin
    if not(NxIsEmptyOID(ABO.GetFieldValueAsString('X_StoreBatch_ID'))) then begin
    mQuantitySB:=scrGetStoreBatchQuantity(ABO.ObjectSpace,ABO.GetFieldValueAsString('X_StoreBatch_ID'),ABO.GetFieldValueAsString('Store_ID'));
    mQuantityRO:=scrStoreBatchQuantityFromRO(ABO.ObjectSpace,ABO.GetFieldValueAsString('X_StoreBatch_ID'),ABO.GetFieldValueAsString('Store_ID'),ABO.GetFieldValueAsString('StoreCard_ID'));

    if (mQuantitySB-mQuantityRO-ABO.GetFieldValueAsFloat('Quantity'))<0 then begin
        mSCBO:=ABO.ObjectSpace.CreateObject(Class_StoreCard);
        mscbo.Load(ABO.GetFieldValueAsString('StoreCard_ID'),nil);
        mSBBO:=ABO.ObjectSpace.CreateObject(Class_StoreBatch);
        mSBBO.Load(ABO.GetFieldValueAsString('X_StoreBatch_ID'),nil);
        ShowMessage('Množství na zadané šarži:'+ mSBBO.GetFieldValueAsString('Name')+' pro kartu '+mSCBO.GetFieldValueAsString('Name')+' by po splnění OP bylo záporné');

     end;
    end;
  end;
end;

function scrGetStoreBatchQuantity(AOS : TNxCustomObjectSpace; AStoreBatch_ID : string; AStore_ID : string) : Extended;
const
  cSQL = 'SELECT Quantity FROM StoreSubBatches WHERE StoreBatch_ID like ''%s'' and Store_id like ''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AStoreBatch_ID,AStore_ID]), mList);
    Result:=0;
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrStoreBatchQuantityFromRO(AOS : TNxCustomObjectSpace; AStoreBatch_ID : string; AStore_ID : string; AStoreCard_ID : string) : Extended;
const
  cSQL = 'SELECT sum(ro2.Quantity) FROM receivedorders ro left join receivedorders2 ro2 on RO2.parent_id=ro.id WHERE ro2.X_StoreBatch_ID like ''%s'' and ro2.Store_id like ''%s'' and ro2.storecard_id=''%s'' and ro.closed=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AStoreBatch_ID,AStore_ID,AStoreCard_ID]), mList);
    Result:=0;
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.