uses 'eu.abra.prohlidky.const';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
Var
 mBO,mActivityBO:TNxCustomBusinessObject;
 mList:TStringList;
begin
    if (self.GetFieldValueAsString('ActQueue_ID')=cActQueue_ID) and (self.GetFieldValueAsInteger('Status')=2) then begin
     mBO:=self.ObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
     mbo.load(self.GetFieldValueAsString('X_Revision_ID'),nil);
     if (mbo.GetFieldValueAsDateTime('X_NextRevisionDate')>0) and not(NxIsEmptyOID(mbo.GetFieldValueAsString('X_RevisionType_ID'))) and mbo.GetFieldValueAsBoolean('X_GenerateNext') then begin
       mList:=TStringList.create;
       self.ObjectSpace.SQLSelect(format('select id from crmactivities where status=1 and X_Revision_ID=''%s'' ',[mbo.OID]),mList);
       if mlist.count=0 then begin

           mActivityBO:=self.ObjectSpace.CreateObject(Class_CRMActivity);
           mActivityBO.new;
           mActivityBO.prefill;
           mActivityBO.SetFieldValueAsString('ActivityArea_ID',cActivityArea_ID);
           mActivityBO.SetFieldValueAsString('ActivityType_ID',cActivityType_ID);
           mActivityBO.SetFieldValueAsString('ActQueue_ID',cActQueue_ID);
           mActivityBO.SetFieldValueAsString('X_Revision_ID', mBO.OID);
           mActivityBO.SetFieldValueAsString('X_RevisionType_ID', mbo.GetFieldValueAsString('X_RevisionType_ID'));
           if mbo.GetFieldValueAsDateTime('X_LastRevisionDate')>0 then
           mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', mbo.GetFieldValueAsDateTime('X_LastRevisionDate')) else
           mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', trunc(Now));
           if mbo.GetFieldValueAsDateTime('X_LastRevisionDate')>0 then
           mActivityBO.SetFieldValueAsDateTime('RealStart$DATE', mbo.GetFieldValueAsDateTime('X_LastRevisionDate')) else
           mActivityBO.SetFieldValueAsDateTime('RealStart$DATE', trunc(Now));
           mActivityBO.SetFieldValueAsDateTime('SheduledEnd$DATE', mbo.GetFieldValueAsDateTime('X_NextRevisionDate'));
           mActivityBO.SetFieldValueAsString('Subject',mbo.GetFieldValueAsString('Code')+' '+mbo.GetFieldValueAsString('Name'));
           mActivityBO.SetFieldValueAsDateTime('X_LastRevDate',mbo.GetFieldValueAsDateTime('X_LastRevisionDate'));
           mActivityBO.SetFieldValueAsInteger('Status',1);
           mActivityBO.save;
       end;
       mlist.Free;
     end;
    mbo.free;
   end;
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mBO,mActivityBO:TNxCustomBusinessObject;
 mMonth, mDay:integer;
 mMonthCount,i,j:Integer;
 mDateS:Extended;
 mList:TStringList;
begin
  i:=0;
  j:=0;
  if (self.GetFieldValueAsString('ActQueue_ID')=cActQueue_ID) and (self.GetFieldValueAsInteger('Status')=2) then begin
     mBO:=self.ObjectSpace.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
     mbo.load(self.GetFieldValueAsString('X_Revision_ID'),nil);
     mbo.SetFieldValueAsDateTime('X_LastRevisionDate',self.GetFieldValueAsDateTime('RealEnd$DATE'));
     mMonthCount:=Trunc(mbo.GetFieldValueAsFloat('X_RevisionType_ID.X_PeriodInMonth'));
     mDateS:=IncMonth(mBO.GetFieldValueAsDateTime('X_LastRevisionDate'),mMonthCount);
     mbo.SetFieldValueAsDateTime('X_NextRevisionDate',mDateS);
     mbo.save;
     mbo.free;
  end;
end;



begin
end.