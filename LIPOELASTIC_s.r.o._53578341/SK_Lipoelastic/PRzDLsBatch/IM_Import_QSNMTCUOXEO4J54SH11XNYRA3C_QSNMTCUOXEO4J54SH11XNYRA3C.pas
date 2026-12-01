{
Vyvoláva sa po vyplnení výstupného riadku dokladu z vstupného riadka dokladu importovacím manažérom
}
procedure AfterFillOutputRowFromInputRow_Hook(Self: TNxDocumentImportManager; AInputRow: TNxCustomBusinessObject; aOutputRow: TNxCustomBusinessObject);
var
  i,ii, mPosIndex: integer;
  mMonInput,mMonOutput,mBO_MonikerInput,mBO_MonikerOutput: TNxCustomBusinessMonikerCollection;
  mdocrowbatches: TNxCustomBusinessObject;
  mList: TStringList;
  mText: string;

begin
   {
 if aOutputRow.getFieldValueAsInteger('StoreCard_ID.Category')=2 then begin
            mBO_MonikerInput:=AInputRow.GetLoadedCollectionMonikerForFieldCode(AInputRow.GetFieldCode('DocRowBatches'));
            mBO_MonikerOutput:=aOutputRow.GetLoadedCollectionMonikerForFieldCode(aOutputRow.GetFieldCode('DocRowBatches'));
                           for ii:=0 to mBO_MonikerInput.Count-1 do begin
                                             mdocrowbatches:=mBO_MonikerOutput.AddNewObject;

                                                                          mdocrowbatches.Prefill;
                                                                          mdocrowbatches.setFieldValueAsstring('QUnit',mBO_MonikerInput.BusinessObject[ii].getFieldValueAsString('QUnit'));
                                                                          mdocrowbatches.SetFieldValueAsFloat('Unitrate',mBO_MonikerInput.BusinessObject[ii].GetFieldValueAsFloat('unitrate'));
                                                                          mdocrowbatches.SetFieldValueAsFloat('Quantity',mBO_MonikerInput.BusinessObject[ii].GetFieldValueAsFloat('Quantity'));
                                                                          mdocrowbatches.setFieldValueAsstring('StoreBatch_ID',mBO_MonikerInput.BusinessObject[ii].GetFieldValueAsstring('StoreBatch_ID'));
                           end;
        end;
    }











end;

begin
end.