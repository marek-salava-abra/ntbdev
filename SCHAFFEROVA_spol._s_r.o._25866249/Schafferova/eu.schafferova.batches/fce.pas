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
    try
    mList_ID:=TStringList.create;
    mSQL := 'SELECT sb.ID FROM storebatches sb left join storesubbatches ssb on ssb.storebatch_id=sb.id WHERE sb.storecard_id like ''%s'' and ssb.store_id=''%s'' and ssb.quantity>0 order by sb.ExpirationDate$Date';
    ARow.ObjectSpace.SQLSelect(Format(mSQL, [Arow.GetFieldValueAsString('StoreCard_ID'),Arow.GetFieldValueAsString('Store_ID')]), mList_ID);
    mRestQuantity:=ARow.GetFieldValueAsFloat('Quantity');
    mCollDRB := ARow.GetLoadedCollectionMonikerForFieldCode(ARow.GetFieldCode('DocRowBatches'));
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
          mBatchRow.SetFieldValueAsString('QUnit', ARow.GetFieldValueAsString('QUnit'));
          if mSToreSubBatch.GetFieldValueAsFloat('Quantity')>=mRestQuantity then begin
            mBatchRow.SetFieldValueAsFloat('Quantity',mRestQuantity);
            //mSToreSubBatch.SetFieldValueAsFloat('BookedQuantity',mBatchRow.GetFieldValueAsFloat('Quantity'));
            mRestQuantity:=0;
          end else begin
             mBatchRow.SetFieldValueAsFloat('Quantity',mSToreSubBatch.GetFieldValueAsFloat('Quantity'));
             //mSToreSubBatch.SetFieldValueAsFloat('BookedQuantity',mBatchRow.GetFieldValueAsFloat('Quantity'));
             mRestQuantity:=mRestQuantity-mSToreSubBatch.GetFieldValueAsFloat('Quantity');

          end;
        end;
        //mSToreSubBatch.save;
        mSToreSubBatch.free;
      end;
     mList_ID.free;
     except
     end;
    end;
  end;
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