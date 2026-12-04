{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mIDs, mPrintList:TStringList;
 mOriginalValue:string;
 mDestStore_ID, mDocQueue_ID, mBusProject_ID:string;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mLog:TNxCustomBusinessObject;
begin
  mids:=TStringList.create;
  self.GetOriginalValue('PMState_ID',mOriginalValue);
  self.ObjectSpace.SQLSelect('Select distinct(parent_id) from storedocuments2 where parent_id='+QuotedStr(self.oid)+' and busproject_id is not Null',mIDs);

  if not (mOriginalValue = Self.GetFieldValueAsString('PMState_ID')) and (mIDS.count>0) and (Self.GetFieldValueAsString('PMState_ID') = 'SDDEF00000') then begin
    mBusProject_ID:=self.ObjectSpace.SQLSelectFirstAsString('select busproject_id from storedocuments2 where parent_id='+Quotedstr(mIDs.strings[0]),'');
    cFxReportManager.PrintByIDs(NxCreateContext_1(self), mIDs, GetDynSource(self.ObjectSpace,'2E20000101'), '2E20000101', rtoPrint,pekPDF, 'SKLAD VÝDEJ', '', 1);
    //CreateTransferIN
               mDestStore_ID:=self.ObjectSpace.SQLSelectFirstAsString('select distinct(sa2.store_id) from serviceassemblyforms sa '+
                                                                      'left join servicedocuments sd on sd.id=sa.servicedocument_id '+
                                                                      'left join serviceassemblyforms2 sa2 on sa2.parent_id=sa.id where sd.busproject_id='+QuotedStr(mBusProject_ID)+' and sa2.store_id is not null and sa2.itemtype=1','');
                 if not(NxIsEmptyOID(mDestStore_ID)) then begin
                      try
                        mDocQueue_ID:='AD10000101';
                        mInputParams := TNxParameters.Create;
                        mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                        mParam.AsString := mDocQueue_ID;
                        mParam := mInputParams.GetOrCreateParam(dtString, 'Store_ID');
                        mParam.AsString := mDestStore_ID;
                        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                        mParam.AsString := Self.OID;
                        mImportMan:=NxCreateDocumentImportManager(Self.ObjectSpace,Class_OutgoingTransfer,Class_IncomingTransfer);
                        mImportMan.AddInputDocument(self.OID);
                        mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', mDocQueue_ID);
                        mImportMan.OutputDocument.save;
                        mPrintList:=TStringList.Create;
                        mPrintList.Add(mImportMan.OutputDocument.OID); // kontrola skladů
                        cFxReportManager.PrintByIDs(NxCreateContext_1(self), mPrintList, GetDynSource(self.ObjectSpace,'4YT1000101'), '4YT1000101', rtoPrint,pekPDF, 'SKLAD VÝDEJ', '', 1);
                        //4YT1000101
                      except
                        mLog:=self.ObjectSpace.CreateObject(Class_PRFLog);
                        mLog.new;
                        mlog.prefill;
                        mLog.SetFieldValueAsString('DocQueue_ID','BFS0000101');
                        mLog.SetFieldValueAsString('Code', 'TvorbaIT');
                        mLog.SetFieldValueAsString('Note', 'Položka' + nxCrLf + ExceptionMessage);
                        mlog.save;
                      end;
              end;
    //konec CreateTransferIN
  end;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.