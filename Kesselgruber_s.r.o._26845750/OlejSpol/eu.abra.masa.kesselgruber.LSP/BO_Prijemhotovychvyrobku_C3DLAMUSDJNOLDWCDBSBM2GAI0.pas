
{
Vyvolává se po uložení vlastních dat objektu do databáze.

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  i,j:integer;
  mImportMan:TNxDocumentImportManager;
  mAbraOLE,mObject:Variant;
  mPosRows: TNxCustomBusinessMonikerCollection;
  mInputParams : TNxParameters;
  mParam: TNxParameter;
  mPosRow:TNxCustomBusinessObject;
begin
   if not(CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe) then begin
        Try
            mInputParams := TNxParameters.Create;
            mParam := mInputParams.GetOrCreateParam(dtString, 'StoreGateWay_ID');
            mParam.AsString := '1010000101';
            mParam := mInputParams.GetOrCreateParam(dtString,'DocQueue_ID');
            mParam.AsString := 'G200000101';
            mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
            mParam.AsString := self.OID;
            mParam := mInputParams.GetOrCreateParam(dtBoolean, 'AutoPrefillPosition');
            mParam.AsBoolean := False;

            mImportMan := NxCreateDocumentImportManager(self.ObjectSpace, Class_MaterialDistribution, Class_LogStoreOutput);
            mImportMan.AddInputDocument(self.OID);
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

          end;
    end;
end; }

begin
end.