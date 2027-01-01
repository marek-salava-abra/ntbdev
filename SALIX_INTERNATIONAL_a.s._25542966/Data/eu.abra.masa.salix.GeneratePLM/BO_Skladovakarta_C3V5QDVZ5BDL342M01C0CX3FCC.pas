{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mPLMPiecelistBO, mPLMRoutineBO, mPLRow, mRoutineRow:TNxCustomBusinessObject;
 mPLRows, mRoutineRows:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mList, mList2:TStringList;
begin
  if self.GetFieldValueAsBoolean('IsProduct') then begin
     mOS:=self.ObjectSpace;
     mList:=TStringList.Create;
     mList2:=TStringList.create;
     mos.SQLSelect(format('Select id from PLMPieceLists where storecard_id=''%s'' ',[self.OID]),mList);
     if mlist.count=0 then begin
        mPLMPiecelistBO:=mOS.CreateObject(Class_PLMPieceList);
        mPLMPiecelistBO.new;
        mPLMPiecelistBO.Prefill;
        mplmpiecelistbo.SetFieldValueAsString('StoreCard_ID',self.OID);
        mPLRows:=mPLMPiecelistBO.GetLoadedCollectionMonikerForFieldCode(mPLMPiecelistBO.GetFieldCode('Rows'));
        mPLRow:=mPLRows.AddNewObject;
        mPLRow.Prefill;
        mPLRow.SetFieldValueAsString('StoreCard_ID','IX23000101');
        mPLRow.SetFieldValueAsFloat('Quantity',1);
        mPLMPiecelistBO.save;
     end;
     mos.SQLSelect(format('Select id from PLMRoutines where storecard_id=''%s'' ',[self.OID]),mList2);
     if mlist2.count=0 then begin
        mPLMRoutineBO:=mOS.CreateObject(Class_PLMRoutine);
        mPLMRoutineBO.new;
        mPLMRoutineBO.Prefill;
        mPLMRoutineBO.SetFieldValueAsString('StoreCard_ID',self.OID);
        mRoutineRows:=mPLMRoutineBO.GetLoadedCollectionMonikerForFieldCode(mPLMRoutineBO.GetFieldCode('Rows'));
        mRoutineRow:=mRoutineRows.AddNewObject;
        mRoutineRow.Prefill;
        mRoutineRow.SetFieldValueAsString('Title','Vyrob');
        mroutineRow.SetFieldValueAsFloat('TAC',1);
        mRoutineRow.SetFieldValueAsBoolean('Finished',true);
        mRoutineRow.SetFieldValueAsBoolean('Batch',true);
        mRoutineRow.SetFieldValueAsString('Workplace_ID','1150000101');
        mRoutineRow.SetFieldValueAsString('SalaryClass_ID','1000000101');
        mPLMRoutineBO.save;
     end;

  end;
end;

begin
end.