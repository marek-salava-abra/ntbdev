{
Vyvolává se po změně každé položky. A to vždy.
}
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
Var
 mList:TStringList;
begin
  if AFieldCode=self.GetFieldCode('NewBatchName') then begin
     mList:=TstringList.Create;
     self.ObjectSpace.SQLSelect(format('Select id from storebatches where name=''%s'' and storecard_id=''%s'' and hidden=''N'' ',[self.GetFieldValueAsString('NewBatchName'),self.GetFieldValueAsString('Parent_ID.StoreCard_ID')]),mlist);
     if mList.count>0 then begin
         self.SetFieldValueAsString('StoreBatch_ID',mList.strings[0]);
         self.SetFieldValueAsBoolean('NewBatch',False);

     end;
  end;
end;

begin
end.