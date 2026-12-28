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
  //if NxCheckBit(ARow.State, osNew) then begin
  if true then begin
    if arow.GetFieldValueAsInteger('RowType')=3 then begin
     if (arow.GetFieldValueAsInteger('StoreCard_ID.Category')=1) or (arow.GetFieldValueAsInteger('StoreCard_ID.Category')=2) then begin
       mCollDRB := ARow.GetCollectionMonikerForFieldCode(ARow.GetFieldCode('DocRowBatches'));
       if mCollDRB.Count = 0 then begin
        mRestQuantity:=ARow.GetFieldValueAsFloat('Quantity');
        mSBList:=TStringList.create;
        mOS:=ARow.ObjectSpace;
        mOS.SQLSelect(format('Select sb.id from StoreBatches sb left join storesubbatches ssb on ssb.storebatch_id=sb.id where sb.storecard_id=''%s'' '+
                             ' and ssb.store_id=''%s'' and (ssb.quantity-ssb.bookedquantity)>0 and sb.X_Excluded=''N'' order by sb.ExpirationDate$Date, sb.name ',[ARow.GetFieldValueAsString('StoreCard_ID'),ARow.GetFieldValueAsString('Store_ID')]),mSBList);
          if mSBList.Count>0 then begin
           for i:=0 to mSBlist.count-1 do begin
             if mRestQuantity>0 then begin
                   mSB_ID:=mOS.SQLSelectFirstAsString(format('select id from storesubbatches where storebatch_id=''%s'' and store_id=''%s'' ',[mSBList.strings[i],ARow.GetFieldValueAsString('Store_ID')]));
                   mStoreSubBatchBO:=mOS.CreateObject(Class_StoreSubBatch);
                   mStoreSubBatchBO.load(mSB_ID,nil);
                   // doplnit mnoižství ve výdeji
                   if mRestQuantity>=(mStoreSubBatchBO.GetFieldValueAsFloat('Quantity')-mStoreSubBatchBO.GetFieldValueAsFloat('BookedQuantity')) then mQuantity:=(mStoreSubBatchBO.GetFieldValueAsFloat('Quantity')-mStoreSubBatchBO.GetFieldValueAsFloat('BookedQuantity'))
                    else mQuantity:=mRestQuantity;
                    mDRBBO:=mCollDRB.AddNewObject;
                    mDRBBO.SetFieldValueAsBoolean('NewBatch',false);
                    mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreSubBatchBO.GetFieldValueAsString('StoreBatch_ID'));
                    mdrbbo.SetFieldValueAsFloat('Quantity',mQuantity);
                    mDRBBO.SetFieldValueAsString('Qunit',arow.GetFieldValueAsString('Qunit'));
                    mRestQuantity:=mRestQuantity-mQuantity;
                   //mStoreSubBatchBO.SetFieldValueAsFloat('BookedQuantity',mStoreSubBatchBO.GetFieldValueAsFloat('BookedQuantity')+mQuantity);
                   //mStoreSubBatchBO.save;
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
  if (AHeader.GetFieldValueAsString('DocQueue_ID.Code')='DLCT') then begin
    for i:=0 to AHeader.Rows.Count-1 do
      MyValidate_Hook(AHeader.Rows.BusinessObject[i]);
  end;
end;


begin
end.