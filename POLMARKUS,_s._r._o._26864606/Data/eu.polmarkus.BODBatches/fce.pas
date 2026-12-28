procedure MyValidate_Hook(ARow: TNxCustomBusinessObject);
var
  mID_SB, mSQL, mSQL2: string;
  mList_ID, mSubBatch_ID:TstringList;
  mSToreSubBatch, mBatchRow:TNxCustomBusinessObject;
  mCollDRB: TNxCustomBusinessMonikerCollection; // DocRowBatch
  i: integer;
  mRestQuantity:Extended;
  mTotalquantity:Extended;
begin
  if NxCheckBit(ARow.State, osNew) then begin
    if arow.GetFieldValueAsInteger('StoreCard_id.Category')=2 then begin
    mList_ID:=TStringList.create;
    mSQL := 'SELECT sb.ID FROM storebatches sb left join storesubbatches ssb on ssb.storebatch_id=sb.id WHERE sb.storecard_id like ''%s'' and ssb.store_id=''%s'' and ssb.quantity>0 order by sb.ExpirationDate$Date';
    ARow.ObjectSpace.SQLSelect(Format(mSQL, [Arow.GetFieldValueAsString('StoreCard_ID'),Arow.GetFieldValueAsString('Store_ID')]), mList_ID);
    mRestQuantity:=ARow.GetFieldValueAsFloat('Quantity');
    mCollDRB := ARow.GetCollectionMonikerForFieldCode(ARow.GetFieldCode('DocRowBatches'));
    if mCollDRB.Count>0 then exit;
    for i:=0 to mList_ID.count-1 do begin
        mID_SB:=mList_ID.Strings[i];
        mSQL2:='SELECT id FROM storesubbatches where storebatch_id=''%s'' and store_id=''%s'' ';
        mSubBatch_ID:=Tstringlist.create;
        ARow.ObjectSpace.SQLSelect(Format(mSQL2,[mID_SB,Arow.GetFieldValueAsString('Store_ID')]),mSubBatch_ID);
        mSToreSubBatch:=arow.ObjectSpace.CreateObject(Class_StoreSubBatch);
        mSToreSubBatch.Load(mSubBatch_ID.strings[0],nil);
        if mRestQuantity>0 then begin
          mBatchRow:=mCollDRB.AddNewObject;
          mBatchRow.SetFieldValueAsBoolean('NewBatch', False);
          mBatchRow.SetFieldValueAsString('StoreBatch_ID', mID_SB);
          mBatchRow.SetFieldValueAsBoolean('X_scripted',true);
          mBatchRow.SetFieldValueAsString('QUnit', ARow.GetFieldValueAsString('QUnit'));
          if mSToreSubBatch.GetFieldValueAsFloat('Quantity')>=mRestQuantity then begin
            mBatchRow.SetFieldValueAsFloat('Quantity',mRestQuantity);
            mSToreSubBatch.SetFieldValueAsFloat('Quantity',mSToreSubBatch.GetFieldValueAsFloat('Quantity')-mRestQuantity);
            mRestQuantity:=0;
          end;
          if mSToreSubBatch.GetFieldValueAsFloat('Quantity')<mRestQuantity then begin
             mBatchRow.SetFieldValueAsFloat('Quantity',mSToreSubBatch.GetFieldValueAsFloat('Quantity'));
             mRestQuantity:=mRestQuantity-mSToreSubBatch.GetFieldValueAsFloat('Quantity');
             mSToreSubBatch.SetFieldValueAsFloat('Quantity',0);

          end;
        end;
        mSToreSubBatch.save;
        mSToreSubBatch.free;
       mSubBatch_ID.Free;
      end;
     mList_ID.free;
    end;
  end;
end;


function scrGetStoreCardQuantity(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : Extended;
const
  cSQL = 'SELECT sum(Quantity) FROM StoreSubCards WHERE Store_ID=''%s'' and storecard_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function GetRowType0Quantity(AOS : TNxCustomObjectSpace; AprovideRow_ID:string) : Extended;
const
  cSQL = 'SELECT DeliveredQuantity FROM receivedorders2 WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AprovideRow_ID]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetStoreCardReservedQuantity(AOS : TNxCustomObjectSpace; aStore_ID : string; aStoreCard_ID : string; aRow_ID : String; aDate:TDateTime) : Extended;
const
  cSQL = 'SELECT sum(reserved-supplied) FROM Reservations WHERE Store_ID=''%s'' and storecard_id=''%s'' and Owner_ID=''%s'' and datefrom$date>''%s'' and dateto$date<''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [aStore_ID, aStoreCard_ID,aRow_ID,IntToStr(Trunc(adate-1)),IntToStr(Trunc(adate+1))]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function GetOrder_ID (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT max(provide_id) FROM StoreDocuments2 WHERE Parent_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;
function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetStoreCardOrderedQuantity(AOS : TNxCustomObjectSpace; aStoreCard_ID : string; aRow_ID:String) : Extended;
const
  cSQL = 'Select sum(r.reserved-r.supplied) from reservations r '+
         'where not(r.reserved-r.supplied=0) and r.datefrom$date<=''%s'' and r.dateto$date>=''%s'' and r.storecard_id=''%s'' '+
         'and not(r.owner_id=''%s'') and r.orderdate$date<(select orderdate$date from reservations where owner_id=''%s'') ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [IntToStr(Trunc(date)),IntToStr(Trunc(date)), aStoreCard_ID, aRow_ID,aRow_ID]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

procedure FillNxStringWithStringList(AStrings : Variant; AStringList : TStringList);
var
  i : Integer;
begin
  For i := 0 to AStringList.Count - 1 do
    AStrings.Add(AStringList[i]);
end;

procedure ComplementAfterImport(AHeader: TNxHeaderBusinessObject);
var
  i: Integer;
begin
  for i:=0 to AHeader.Rows.Count-1 do
    MyValidate_Hook(AHeader.Rows.BusinessObject[i]);
end;

{
if not NxIsEmptyOID(mID_SB) then begin
      mCollDRB := ARow.GetCollectionMonikerForFieldCode(ARow.GetFieldCode('DocRowBatches'));
      if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
        with mCollDRB.AddNewObject do begin
          SetFieldValueAsBoolean('NewBatch', False);
          SetFieldValueAsString('StoreBatch_ID', mID_SB);
          SetFieldValueAsFloat('Quantity', ARow.GetFieldValueAsFloat('Quantity'));
          SetFieldValueAsString('QUnit', ARow.GetFieldValueAsString('QUnit'));
        end;
        }

// vykrývání šarže dle expirace, tzn vždy vydávat od nejstarší šarže délka rezervace 3, dodané věci za posledních 28 dní z dodacích listů na firmu

function scrGetStoreBatchRO_ID(AOS : TNxCustomObjectSpace; AValue : string;Store_ID :STring; BValue:Extended) : string;
const
  cSQL = 'SELECT sb.ID FROM storebatches sb left join storesubbatches ssb on ssb.storebatch_id=sb.id WHERE sb.storecard_id like ''%s'' and ssb.store_id=''%s'' and ssb.quantity>%s ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(Format(cSQL, [AValue, Store_ID, NxSearchReplace(FloatToStr(BValue),',','.',[srALL])]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;



begin
end.