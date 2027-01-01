{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO, mVypBO:TNxCustomBusinessObject;
 mVYP_ID:string;
begin
  if osNew in self.state then begin
   mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
   for i:=0 to mRows.CountOfNotDeleted-1 do begin
     mRowBO:=mRows.BusinessObject[i];
     mVYP_ID:=Self.ObjectSpace.SQLSelectFirstAsString('Select id from plmjoborders where productiontask_id='+QuotedStr(mRowBO.GetFieldValueAsString('ProductionTask_ID')),'');
     if not(NxIsEmptyOID(mVYP_ID)) then begin
     mVypBO:=self.ObjectSpace.CreateObject(Class_PLMJobOrder);
     mVypBO.Load(mVYP_ID,nil);
     try
          mInputParams := TNxParameters.Create;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'I100000101';
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
          mParam.AsString := mVYPBO.GetFieldValueAsString('Firm_ID');
          mParam := mInputParams.GetOrCreateParam(dtInteger, 'MethodOfMD');
          mParam.AsInteger := 0;
          mParam := mInputParams.GetOrCreateParam(dtList,'JOQuantities').AsList;
          mParam.AsList.GetOrCreateParam(dtfloat,mVYPBO.GetFieldValueAsString('ID')).AsFloat:= mRowBO.GetFieldValueAsFloat('MainUnitQuantity'); //opravit počet otestovat na VYP-1505/2024
          mImportMan := NxCreateDocumentImportManager(mVYPBO.ObjectSpace, Class_PLMJobOrder, Class_MaterialDistribution);
          mImportMan.AddInputDocument(mVYPBO.OID);
          mImportMan.LoadParams(mInputParams);
          mImportMan.Execute;
          mImportMan.OutputDocument.SetFieldValueAsDateTime('DocDate$Date',Self.GetFieldValueAsDateTime('DocDate$DATE'));
          mImportMan.OutputDocument.SetFieldValueAsString('Description',mVYPBO.DisplayName);
          mImportMan.OutputDocument.save;
          mImportMan.free;
       Except
         NxShowSimpleMessage(ExceptionMessage,nil);
       end;
       if mVYPBO.NeedSave then mvypbo.save;
      end;
   end;
  end;
end;

begin
end.