procedure MyValidate_Hook(ARow: TNxCustomBusinessObject);
var
  mSBList,: TStringList;
  mSB_ID:string;
  mCollDRB: TNxCustomBusinessMonikerCollection; // DocRowBatch
  i: integer;
  mRestQuantity, mQuantity:extended;
  mOS:TNxCustomObjectSpace;
  mStoreSubBatchBO, mDRBBO:TNxCustomBusinessObject;
begin
  if True then begin
    if arow.GetFieldValueAsInteger('RowType')=3 then begin
     if (arow.GetFieldValueAsInteger('StoreCard_ID.Category')=2) or (arow.GetFieldValueAsInteger('StoreCard_ID.Category')=2) then begin
       mCollDRB := ARow.GetCollectionMonikerForFieldCode(ARow.GetFieldCode('DocRowBatches'));
       if mCollDRB.Count = 0 then begin
        mRestQuantity:=ARow.GetFieldValueAsFloat('Quantity');
        mSBList:=TStringList.create;
        mOS:=ARow.ObjectSpace;
        mOS.SQLSelect(format('Select sb.id from StoreBatches sb left join storesubbatches ssb on ssb.storebatch_id=sb.id where sb.storecard_id=''%s'' '+
                             ' and ssb.store_id=''%s'' and ssb.quantity>0 order by sb.ExpirationDate$Date, sb.name ',[ARow.GetFieldValueAsString('StoreCard_ID'),ARow.GetFieldValueAsString('Store_ID')]),mSBList);
          if mSBList.Count>0 then begin
           for i:=0 to mSBlist.count-1 do begin
             if mRestQuantity>0 then begin
                   mSB_ID:=mOS.SQLSelectFirstAsString(format('select id from storesubbatches where storebatch_id=''%s'' and store_id=''%s'' ',[mSBList.strings[i],ARow.GetFieldValueAsString('Store_ID')]));
                   mStoreSubBatchBO:=mOS.CreateObject(Class_StoreSubBatch);
                   mStoreSubBatchBO.load(mSB_ID,nil);
                   if mRestQuantity>=mStoreSubBatchBO.GetFieldValueAsFloat('Quantity') then mQuantity:=mStoreSubBatchBO.GetFieldValueAsFloat('Quantity')
                    else mQuantity:=mRestQuantity;
                    mDRBBO:=mCollDRB.AddNewObject;
                    mDRBBO.SetFieldValueAsBoolean('NewBatch',false);
                    mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreSubBatchBO.GetFieldValueAsString('StoreBatch_ID'));
                    mdrbbo.SetFieldValueAsFloat('Quantity',mQuantity);
                    mDRBBO.SetFieldValueAsString('Qunit',arow.GetFieldValueAsString('Qunit'));
                    mRestQuantity:=mRestQuantity-mQuantity;
                   mStoreSubBatchBO.free;
             end;
           end;
          end;
        end;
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

begin
end.