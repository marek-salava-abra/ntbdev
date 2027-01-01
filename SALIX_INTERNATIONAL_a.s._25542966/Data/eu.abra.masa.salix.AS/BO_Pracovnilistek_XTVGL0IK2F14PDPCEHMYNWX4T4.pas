{procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mVYPBO, mInputBO, mVMVHeadBO, mVMVRowBO,mJoMIPLMD,mJoMIPL,mObjRow:TNxCustomBusinessObject;
 mInputItems, mRows,mJoMIPLMDMon, mObjRowsMon:TNxCustomBusinessMonikerCollection;
 i,y, z:integer;
 mImport:Boolean;
 mAvailableQuantity,mVMVRowQuantity:Extended;
   mID_SB, mSQL, mSQL2: string;
  mList_ID, mSubBatch_ID, mDateList:TstringList;
  mSToreSubBatch, mBatchRow:TNxCustomBusinessObject;
  mCollDRB: TNxCustomBusinessMonikerCollection; // DocRowBatch
  l: integer;
  mRestQuantity:Extended;
  mTotalquantity, mTestDate, mKoeficient, mKoeficient2, mKoeficient3 :Extended;
  mImportMan: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mRowBO:TNxCustomBusinessObject;
begin

 // doplnit X_field a ten plnit p VMV, toto pak vyloučit
 if not(self.GetFieldValueAsBoolean('U_VMVGenerated')) and (Self.GetFieldvalueasfloat('quantity')>0) and self.GetFieldValueAsBoolean('OperationResult') and
    self.GetFieldValueAsBoolean('JobOrdersRoutines_ID.finished') and NxIsEmptyOID(Self.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Master_ID')) then begin
   NxScriptingLog.EnterSection('CreateVMV',logInfo);
     mVYPBO:=self.ObjectSpace.CreateObject(Class_PLMJobOrder);
     mVYPBO.load(self.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID'),nil);
     //mKoeficient:=self.GetFieldValueAsFloat('Quantity')/mVYPBO.GetFieldValueAsFloat('Quantity');

      try
          mInputParams := TNxParameters.Create;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'I100000101';
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
          mParam.AsString := mVYPBO.GetFieldValueAsString('Firm_ID');
          mParam := mInputParams.GetOrCreateParam(dtInteger, 'MethodOfMD');
          mParam.AsInteger := 0;
          mParam := mInputParams.GetOrCreateParam(dtList,'JOQuantities').AsList;
          mParam.AsList.GetOrCreateParam(dtfloat,mVYPBO.GetFieldValueAsString('ID')).AsFloat:= self.GetFieldValueAsFloat('Quantity');
          mImportMan := NxCreateDocumentImportManager(mVYPBO.ObjectSpace, Class_PLMJobOrder, Class_MaterialDistribution);
          mImportMan.AddInputDocument(mVYPBO.OID);
          mImportMan.LoadParams(mInputParams);
          mImportMan.Execute;
          mImportMan.OutputDocument.SetFieldValueAsDateTime('DocDate$Date',trunc(self.GetFieldValueAsDateTime('FinishedAt$DATE')));
          mImportMan.OutputDocument.SetFieldValueAsString('Description',mVYPBO.DisplayName);
          mImportMan.OutputDocument.SetFieldValueAsString('U_PL_ID',self.OID);
          mImportMan.OutputDocument.save;
          mImportMan.free;
       Except
         NxShowSimpleMessage(ExceptionMessage,nil);
       end;
     if mVYPBO.NeedSave then mvypbo.save;
   NxScriptingLog.LeaveSection('CreateVMV',loginfo);
 end;
end;
             }

function GetAvailableQuantity(var AOS : TNxCustomObjectSpace;var aStoreCard_ID, aStore_ID:string): extended;
const
  cSQL = 'SELECT Quantity FROM StoreSubCards WHERE StoreCard_ID=''%s'' and Store_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aStore_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

function GetPeriodID(AOS: TNxCustomObjectSpace; ADate: TDate): string;
var
  laPeriods: TStrings;
begin
  Result:='';
  laPeriods:=TStringList.Create;
  AOS.SQLSelect('Select P.ID from Periods P '+
                        'where '+FloatToStr(DateOf(ADate))+' between P.DateFrom$DATE and P.DateTo$DATE', laPeriods);
  if laPeriods.Count>0 then begin
    Result:=laPeriods.Strings(0);
  end;;
end;

begin
end.