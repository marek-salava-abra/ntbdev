{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mOS:TNxCustomObjectSpace;
 mActivity_ID, mSolverRole_ID:string;
 mActivityBO, mUserXLink, mOutputBO, mRoutineBO:TNxCustomBusinessObject;
 mOutputs, mPLMJobOrdersRoutines:TNxCustomBusinessMonikerCollection;
 i, j:Integer;
 mDuration, mTotalTime, mMaxTimeDay:Extended;
begin
 try
  if ((GlobParams.ParamByName('CalledByAct').AsBoolean = false) or (not GlobParams.ParamExist('CalledByAct'))) then begin
    mOS := Self.ObjectSpace;
    GlobParams.GetOrCreateParam(dtBoolean, 'CalledByJO').AsBoolean := True; // ošetření zacyklení
        mActivity_ID:=mOS.SQLSelectFirstAsString(
            'select destination_id from userxlinks where destinationclsid = '+QuotedStr(Class_CRMActivity)+' '+
            'and source_id = '+QuotedStr(Self.OID)+' and sourceclsid = '+QuotedStr(self.CLSID)
          ,'');
        if NxIsEmptyOID(mActivity_ID) and (self.GetFieldValueAsDateTime('PlanedStartAt$DATE')>0) then begin
          mDuration:=0;
          mOutputs:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Outputs'));
          for i:=0 to mOutputs.count-1 do begin
            mOutputBO:=mOutputs.BusinessObject[i];
            mPLMJobOrdersRoutines:=mOutputBO.GetLoadedCollectionMonikerForFieldCode(mOutputBO.GetFieldCode('PLMJobOrdersRoutines'));
            for j:=0 to mPLMJobOrdersRoutines.count-1 do begin
              mRoutineBO:=mPLMJobOrdersRoutines.BusinessObject[j];
              mDuration:=mDuration+mRoutineBO.GetFieldValueAsFloat('TAC');
            end;
          end;
          mTotalTime:=NxRoundByValue(self.GetFieldValueAsFloat('Quantity')*mDuration/3600,ctUp,0.25);
          mMaxTimeDay:=mOS.SQLSelectFirstAsExtended('Select max(SheduledEnd$DATE) from crmactivities where ActQueue_ID = '+QuotedStr('1200000101')+' and SheduledStart$DATE >= '+
                                  IntToStr(Trunc(self.GetFieldValueAsDateTime('PlanedStartAt$DATE')))+' and SheduledStart$DATE < '+
                                  IntToStr(Trunc(1+self.GetFieldValueAsDateTime('PlanedStartAt$DATE'))),0);
          if mMaxTimeDay=0 then mMaxTimeDay:=0.25+Trunc(self.GetFieldValueAsDateTime('PlanedStartAt$DATE'));
          mSolverRole_ID:=mOS.SQLSelectFirstAsString('Select id from securityroles where hidden=''N'' and X_Workplace_ID='+QuotedStr(self.GetFieldValueAsString('X_WorkPlace_ID')),'');
          if not(NxIsEmptyOID(mSolverRole_ID)) then begin
            mActivityBO:=mOS.CreateObject(Class_CRMActivity);
            mActivityBO.New;
            mActivityBO.Prefill;
            mActivityBO.SetFieldValueAsString('ActivityArea_ID', '1200000101');
            mActivityBO.SetFieldValueAsString('ActivityType_ID', '1400000101');
            mActivityBO.SetFieldValueAsString('ActQueue_ID', '1200000101');
            mActivityBO.SetFieldValueAsString('SolverRole_ID',mSolverRole_ID);
            mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE',mMaxTimeDay);
            mOS.SQLExecute('Update plmjoborders set PlanedStartAt$Date='+NxFloatToIBStr(mMaxTimeDay)+' where id='+QuotedStr(self.OID));
            mActivityBO.SetFieldValueAsDateTime('SheduledDuration$DATE',mTotalTime/24);
            mActivityBO.SetFieldValueAsString('Subject',self.DisplayName+ '   '+self.GetFieldValueAsString('StoreCard_ID.code')+' '+self.GetFieldValueAsString('StoreCard_ID.Name'));
            mActivityBO.save;
              mUserXLink := mOS.CreateObject(Class_UserXLink);
              mUserXLink.New;
              mUserXLink.Prefill;
              mUserXLink.SetFieldValueAsString('SourceCLSID', Self.CLSID);
              mUserXLink.SetFieldValueAsString('Source_ID', Self.OID);
              mUserXLink.SetFieldValueAsString('DestinationCLSID', mActivityBO.CLSID);
              mUserXLink.SetFieldValueAsString('Destination_ID', mActivityBO.OID);
              mUserXLink.Save;
              mUserXLink.Free;
              mActivityBO.free;
          end;
        end;
        if not(NxIsEmptyOID(mActivity_ID)) and (self.GetFieldValueAsDateTime('PlanedStartAt$DATE')<10) then begin
          mActivityBO:=mOS.CreateObject(Class_CRMActivity);
          mActivityBO.Load(mActivity_ID,nil);
          mActivityBO.Delete;
        end;
  end;
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByJO').AsBoolean := False;
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByAct').AsBoolean := False;
  //GlobParams.DeleteByName('XLINK_'+Self.OID);
 except
  //NxShowSimpleMessage(ExceptionMessage,nil);
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByJO').AsBoolean := False;
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByAct').AsBoolean := False;
 end;
end;

begin
end.