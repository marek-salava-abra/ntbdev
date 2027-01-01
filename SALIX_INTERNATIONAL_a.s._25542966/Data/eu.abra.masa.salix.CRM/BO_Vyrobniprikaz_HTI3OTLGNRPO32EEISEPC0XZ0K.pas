
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mActivity_ID:string;
 mActivityBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mSolverRole_ID:string;
begin
  if (self.GetFieldValueAsFloat('StoreCard_ID.X_norma')>0) then begin
     mOS:=self.ObjectSpace;
     mActivity_ID:=mOS.SQLSelectFirstAsString('Select id from crmactivities where actqueue_id='+QuotedStr('1200000101')+' and X_joborderID='+QuotedStr(self.OID),'');
     if NxIsEmptyOID(mActivity_ID) then begin
         mSolverRole_ID:=mOS.SQLSelectFirstAsString('Select id from securityroles where X_Workplace_ID='+QuotedStr(self.GetFieldValueAsString('X_Workplace_ID')),'');
         if not(NxIsEmptyOID(mSolverRole_ID)) then begin
            mActivityBO:=mOS.CreateObject(Class_CRMActivity);
            mActivityBO.new;
            mActivityBO.Prefill;
            mActivityBO.SetFieldValueAsString('ActivityArea_ID','1000000101');
            mActivityBO.SetFieldValueAsString('ActivityType_ID','1400000101');
            mActivityBO.SetFieldValueAsString('ActQueue_id','1200000101');
            mActivityBO.SetFieldValueAsString('SolverRole_ID',mSolverRole_ID);
            mActivityBO.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('Division_ID'));
            mActivityBO.SetFieldValueAsString('Firm_ID',self.GetFieldValueAsString('Firm_ID'));
            mActivityBO.SetFieldValueAsString('BusOrder_ID',self.GetFieldValueAsString('BusOrder_ID'));
            mActivityBO.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('BusTransaction_ID'));
            mActivityBO.SetFieldValueAsString('X_jobOrderID',self.OID);
            mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', self.GetFieldValueAsDateTime('ScheduledAt$DATE')-7+(8/24));
            mActivityBO.SetFieldValueAsDateTime('RealStart$DATE', mbusorder.GetFieldValueAsDateTime('ScheduledAt$DATE')-7+(8/24));
            mActivityBO
            mActivityBO.save;
            mActivityBO.free;
         end;
     end;
  end;
end;

begin
end.