procedure CreatePPZ(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mCount:integer;
 mSQL, mMessage:string;
 mResult:TDataSet;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mDLList:TStringList;
begin
  mMessage:='';
  mCount:=OS.SQLSelectFirstAsInteger('Select count(id) from logstoredocuments where documenttype='+Quotedstr('33')+' and executed='+QuotedStr('N'),0);
  mMessage:=mMessage+#1310+'PPZ '+IntToStr(mCount);
  if mCount=0 then begin
    mSQL:='select sd2.id as sd2_id, sd2.storecard_id as storecard_id, ls.code as code, lsp.parent_id as position_id,lsp.quantity as Q1,sd2.quantity as Q2, ls.X_Type as type, sd2.parent_id as parent_id from storedocuments2 sd2 '+
          ' left join logstorecontents lsp on lsp.storecard_id=sd2.storecard_id '+
          ' join logstorepositions ls on ls.id=lsp.Parent_ID '+
          ' where lsp.quantity>0 and lsp.quantity>=sd2.quantity and sd2.parent_id in (select first 10 id from storedocuments where pmstate_id='+
          QuotedStr('1000000001')+' and documenttype='+QuotedStr('21')+') order by 7 desc, 3 ';
     mResult := TMemoryDataSet.Create(nil);
     OS.SQLSelect2(mSQL, mResult);
     mMessage:=mMessage+#1310+mSQL;
     mMessage:=mMessage+#1310+'records '+IntToStr(mResult.RecordCount);
     if mResult.RecordCount>0 then begin
       mDLList:=TStringList.create;
       try
        mBO:=OS.CreateObject(Class_LogStoreTransfer);
        mBO.New;
        mBO.prefill;
        mbo.SetFieldValueAsString('DocQueue_ID','4010000101');
        mBO.SetFieldValueAsString('Firm_ID','AAA1000000');
        mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
        mResult.First;
        while not mResult.eof do begin
         mRowBO:=mRows.addnewobject;
         mRowBO.Prefill;
         mRowBO.SetFieldValueAsString('Store_ID','2010000101');
         MrowBO.SetFieldValueAsString('StoreCard_ID',mResult.FieldByName('storecard_id').AsString);
         mRowBO.SetFieldValueAsString('StorePosition_ID',mResult.FieldByName('position_id').AsString);
         mRowBO.SetFieldValueAsFloat('Quantity',mResult.FieldByName('q2').AsFloat);
         mRowBO.SetFieldValueAsString('IncomingStorePosition_ID','LZ40000101');
         mDLList.Add(mResult.FieldByName('parent_id').AsString);
         mResult.Next;
        end;
        mbo.save;
        if mDLList.count>0 then begin
         for i:=0 to mDLList.count-1 do begin
          try
           mBO:=OS.CreateObject(Class_BillOfDelivery);
           mBO.Load(mDLList.strings[i],nil);
           if (mBO.GetFieldValueAsString('PMState_ID')='1000000001') then mbo.PMChangeState('2000000001');
           mbo.free;
          except
            mMessage:=mMessage+#13#10+ExceptionMessage;
          end;
         end;
        end;
        except
         mMessage:=mMessage+#13#10+ExceptionMessage;
        end;
     end;
  end;

  Success := True;
  LogInfoStr := ''+mMessage;
end;

begin
end.