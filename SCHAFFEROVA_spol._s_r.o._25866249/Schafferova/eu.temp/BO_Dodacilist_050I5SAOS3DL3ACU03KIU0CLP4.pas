{
Umožňuje ovlivnit validaci.
}
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows,mDocRowBatches:TNxCustomBusinessMonikerCollection;
 i,j,k:integer;
 mRowBO,mDocRowBO, mSSBBO:TNxCustomBusinessObject;
 mStoreSubBatch_ID:string;
 mOS:TNxCustomObjectSpace;
 mBookedQuantity:Extended;
begin
  if (self.GetFieldValueAsString('DocQueue_ID.Code')='DLLCT') and (self.GetFieldValueAsString('PMState_ID')='2000000001') then begin
    mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
    mOS:=self.ObjectSpace;
    for i:=0 to mrows.CountOfNotDeleted-1 do begin
       mRowBO:=mrows.BusinessObject[i];
       mDocRowBatches:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
       if mDocRowBatches.count>0 then begin
         for j:=0 to mDocRowBatches.CountOfNotDeleted-1 do begin
            mDocRowBO:=mDocRowBatches.BusinessObject[j];
            mStoreSubBatch_ID:=mDocRowBO.GetFieldValueAsString('StoreSubBatch_ID');
            //NxShowSimpleMessage(mStoreSubBatch_ID,nil);
            mBookedQuantity:=mOS.SQLSelectFirstAsExtended('select sum(drb.quantity) from storedocuments sd '+
                                                          'left join storedocuments2 sd2 on sd.id=sd2.parent_id '+
                                                          'left join docrowbatches drb on sd2.id=drb.parent_id '+
                                                          'left join storesubbatches ssb on ssb.storebatch_id=drb.storebatch_id '+
                                                          'where drb.storebatch_id='+Quotedstr(mDocRowBO.GetFieldValueAsString('StoreBatch_ID'))+
                                                          ' and ssb.store_id='+Quotedstr(mRowBO.GetFieldValueAsString('Store_ID'))+' and sd2.store_id='+Quotedstr(mRowBO.GetFieldValueAsString('Store_ID'))+' and sd.pmstate_id='+Quotedstr('2000000001'),0);
           //NxShowSimpleMessage(FloatToStr(mBookedQuantity),nil);
           {mSSBBO:=mOS.CreateObject(Class_StoreSubBatch);
           mSSBBO.load(mStoreSubBatch_ID,nil);
           mSSBBO.SetFieldValueAsFloat('BookedQuantity',mBookedQuantity);
           mSSBBO.save;
           mSSBBO.free; }
           mos.SQLExecute('update storesubbatches set bookedquantity='+NxFloatToIBStr(mBookedQuantity)+' where id='+QuotedStr(mStoreSubBatch_ID));
         end;
       end;
    end;
  end;
end;



begin
end.