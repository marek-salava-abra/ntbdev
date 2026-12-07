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
       mDestStore_ID:=self.ObjectSpace.SQLSelectFirstAsString('Select id from stores where id='+QuotedStr(self.GetFieldValueAsString('U_DestinationStore')),'');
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
                      self.ObjectSpace.SQLExecute('update storedocuments set pmstate_id='+QuotedStr('2000000001')+' where id='+QuotedStr(mImportMan.OutputDocument.OID));
                      mImportMan.free;
       end;
    except

    end;
   end;
  end;
  if (self.GetFieldValueAsString('DocQueue_ID')='X000000101') then begin
   if self.GetFieldValueAsString('PMState_ID')='SDDEF00000' then begin
    try
       mDestStore_ID:=self.ObjectSpace.SQLSelectFirstAsString('Select id from stores where id='+QuotedStr(self.GetFieldValueAsString('U_DestinationStore')),'');
       if not(NxIsEmptyOID(mDestStore_ID)) then begin
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := '5FE0000101';
                      mParam := mInputParams.GetOrCreateParam(dtString, 'Store_ID');
                      mParam.AsString := mDestStore_ID;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                      mParam.AsString := self.OID;
                      mImportMan:=NxCreateDocumentImportManager(self.ObjectSpace,Class_OutgoingTransfer,Class_IncomingTransfer);
                      mImportMan.AddInputDocument(Self.OID);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '5FE0000101');
                      mImportMan.OutputDocument.save;
                      self.ObjectSpace.SQLExecute('update storedocuments set pmstate_id='+QuotedStr('2000000001')+' where id='+QuotedStr(mImportMan.OutputDocument.OID));
                      mImportMan.free;
       end;
    except

    end;
   end;
  end;
end;

begin
end.