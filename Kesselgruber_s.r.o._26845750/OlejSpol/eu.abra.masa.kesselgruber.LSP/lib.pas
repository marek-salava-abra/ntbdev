procedure CreatePZ (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
  mList:TStringList;
  i,j:integer;
  mImportMan:TNxDocumentImportManager;
  mAbraOLE,mObject:Variant;
  mPosRows: TNxCustomBusinessMonikerCollection;
  mInputParams : TNxParameters;
  mParam: TNxParameter;
  mPosRow:TNxCustomBusinessObject;
  mMessage:string;
begin
  mList:=TStringList.create;
  OS.SQLSelect('SELECT a.id FROM StoreDocuments A LEFT JOIN SYS$StoreDocuments3 SD3 ON SD3.StoreDocument_ID=A.ID '+
               'WHERE  A.DocumentType='+Quotedstr('27')+' AND ((EXISTS  (SELECT SD2.Parent_ID   FROM StoreDocuments2 SD2 JOIN Stores S ON SD2.Store_ID = S.ID '+
               'WHERE SD2.Parent_ID = A.ID and S.IsLogistic = '+Quotedstr('A')+' and ( (NOT Quantity = '+
               '( SELECT Sum(Quantity) FROM LogStoredocuments2 LSD2 WHERE LSD2.StoreDocRow_ID = SD2.ID)) '+
               ' OR (NOT EXISTS ( SELECT LSD2.ID FROM LogStoredocuments2 LSD2 WHERE LSD2.StoreDocRow_ID = SD2.ID)))))) ',mList);
  if mlist.count>0 then begin
   for j:=0 to mList.count-1 do begin
         Try
            mInputParams := TNxParameters.Create;
            mParam := mInputParams.GetOrCreateParam(dtString, 'StoreGateWay_ID');
            mParam.AsString := '1010000101';
            mParam := mInputParams.GetOrCreateParam(dtString,'DocQueue_ID');
            mParam.AsString := 'H200000101';
            mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
            mParam.AsString := mList.strings[j];
            mParam := mInputParams.GetOrCreateParam(dtBoolean, 'AutoPrefillPosition');
            mParam.AsBoolean := False;

            mImportMan := NxCreateDocumentImportManager(OS, Class_MaterialDistribution, Class_LogStoreOutput);
            mImportMan.AddInputDocument(mList.strings[j]);
            mImportMan.LoadParams(mInputParams);
            mImportMan.Execute;
            OutputDebugString('After importmanager execute');
            mPosRows := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            OutputDebugString('RowsCount: '+inttostr(mPosRows.Count));
            for i:=0 to mPosRows.Count-1 do begin
              mPosRow:= mPosRows.BusinessObject(i);
              OutputDebugString('řádek: '+IntToStr(i+1)+' | ' + mPosRow.GetFieldValueAsString('StoreCard_ID.Name'));
              mPosRow.SetFieldValueAsString('StorePosition_ID', '1080000101');
              mPosRow.SetFieldValueAsFloat('InPositionQuantity', mPosRow.GetFieldValueAsFloat('RestQuantity'));
            end;
            mImportMan.OutputDocument.Save;
            OutputDebugString('After save: '+ mImportMan.OutputDocument.OID);

            mAbraOLE := GetAbraOLEApplication;
            mObject := mAbraOLE.CreateObject(Class_LogStoreOutput);
            try
              mObject.MakeExecuted(mImportMan.OutputDocument.OID);
            finally
              mObject := nil;
            end;
          Except
            mMessage:=mMessage+#13#10+ExceptionMessage;
          end;

   end;
  end;
  mList.Clear;
  OS.SQLSelect('SELECT a.id FROM StoreDocuments A LEFT JOIN SYS$StoreDocuments3 SD3 ON SD3.StoreDocument_ID=A.ID '+
               'WHERE  A.DocumentType='+Quotedstr('28')+' AND ((EXISTS  (SELECT SD2.Parent_ID   FROM StoreDocuments2 SD2 JOIN Stores S ON SD2.Store_ID = S.ID '+
               'WHERE SD2.Parent_ID = A.ID and S.IsLogistic = '+Quotedstr('A')+' and ( (NOT Quantity = '+
               '( SELECT Sum(Quantity) FROM LogStoredocuments2 LSD2 WHERE LSD2.StoreDocRow_ID = SD2.ID)) '+
               ' OR (NOT EXISTS ( SELECT LSD2.ID FROM LogStoredocuments2 LSD2 WHERE LSD2.StoreDocRow_ID = SD2.ID)))))) ',mList);
  if mlist.count>0 then begin
   for j:=0 to mList.count-1 do begin
         Try
            mInputParams := TNxParameters.Create;
            mParam := mInputParams.GetOrCreateParam(dtString, 'StoreGateWay_ID');
            mParam.AsString := '1010000101';
            mParam := mInputParams.GetOrCreateParam(dtString,'DocQueue_ID');
            mParam.AsString := 'G200000101';
            mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
            mParam.AsString := mList.strings[j];
            mParam := mInputParams.GetOrCreateParam(dtBoolean, 'AutoPrefillPosition');
            mParam.AsBoolean := False;

            mImportMan := NxCreateDocumentImportManager(OS, Class_ProductReception, Class_LogStoreInput);
            mImportMan.AddInputDocument(mList.strings[j]);
            mImportMan.LoadParams(mInputParams);
            mImportMan.Execute;
            OutputDebugString('After importmanager execute');
            mPosRows := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            OutputDebugString('RowsCount: '+inttostr(mPosRows.Count));
            for i:=0 to mPosRows.Count-1 do begin
              mPosRow:= mPosRows.BusinessObject(i);
              OutputDebugString('řádek: '+IntToStr(i+1)+' | ' + mPosRow.GetFieldValueAsString('StoreCard_ID.Name'));
              mPosRow.SetFieldValueAsString('StorePosition_ID', '2080000101');
              mPosRow.SetFieldValueAsFloat('InPositionQuantity', mPosRow.GetFieldValueAsFloat('RestQuantity'));
            end;
            mImportMan.OutputDocument.Save;
            OutputDebugString('After save: '+ mImportMan.OutputDocument.OID);

            mAbraOLE := GetAbraOLEApplication;
            mObject := mAbraOLE.CreateObject(Class_LogStoreInput);
            try
              mObject.MakeExecuted(mImportMan.OutputDocument.OID);
            finally
              mObject := nil;
            end;
          Except
            mMessage:=mMessage+#13#10+ExceptionMessage;
          end;

   end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

begin
end.