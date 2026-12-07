procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mDestStore_ID:String;
begin
  if (self.GetFieldValueAsString('DocQueue_ID')='3FE0000101') then begin
   if self.GetFieldValueAsString('PMState_ID')='SDDEF00000' then begin
    try
       mDestStore_ID:='1000000101';
       if not(NxIsEmptyOID(mDestStore_ID)) then begin
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := 'Z000000101';
                      mParam := mInputParams.GetOrCreateParam(dtString, 'Store_ID');
                      mParam.AsString := mDestStore_ID;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                      mParam.AsString := self.OID;
                      mImportMan:=NxCreateDocumentImportManager(self.ObjectSpace,Class_OutgoingTransfer,Class_IncomingTransfer);
                      mImportMan.AddInputDocument(Self.OID);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'Z000000101');
                      mImportMan.OutputDocument.save;
                      mImportMan.free;
       end;
    except

    end;
   end;
  end;
end;

begin
end.