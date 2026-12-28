{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}


{
Vyvolává se před fyzickým vymazáním vlastního objektu z databáze.
}
procedure BeforeDelete_Hook(Self: TNxCustomBusinessObject);
var
 mSToreSubBatch:TNxCustomBusinessObject;
 mSQL2:String;
 mSubBatch_ID:TStringList;
begin
  if self.GetFieldValueAsBytes('X_scripted') then begin
        mSQL2:='SELECT id FROM storesubbatches where storebatch_id=''%s'' and store_id=''%s'' ';
        mSubBatch_ID:=Tstringlist.create;
        self.ObjectSpace.SQLSelect(Format(mSQL2,[self.GetFieldValueAsString('StoreBatch_ID'),self.GetFieldValueAsString('Store_ID')]),mSubBatch_ID);
        mSToreSubBatch:=self.ObjectSpace.CreateObject(Class_StoreSubBatch);
        mSToreSubBatch.Load(mSubBatch_ID.Strings[0],nil);
        mSToreSubBatch.SetFieldValueAsFloat('Quantity',mSToreSubBatch.GetFieldValueAsFloat('Quantity')+Self.GetFieldValueAsFloat('Quantity'));
        mSToreSubBatch.save;
        mSToreSubBatch.free;
  end;
end;

begin
end.