uses 'eu.abra.prohlidky.const', 'eu.abra.prohlidky.fce';
{
Umožňuje ovlivnit validaci.
}


{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
{begin

end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);   }
var
 mActivityBO:TNxCustomBusinessObject;
 mList:TStringList;
begin
  if (self.GetFieldValueAsInteger('X_SelectedType')=1) and NxIsEmptyOID(self.GetFieldValueAsString('X_Person_ID')) then begin
    self.SetFieldValueAsString('X_Person_ID',self.GetFieldValueAsString('X_Selected_ID'));

  end;
  if (self.GetFieldValueAsDateTime('X_NextRevisionDate')>0) and (self.GetFieldValueAsDateTime('X_NextRevisionDate')>date) and not(NxIsEmptyOID(self.GetFieldValueAsString('X_RevisionType_ID'))) and self.GetFieldValueAsBoolean('X_GenerateNext') then begin
   mList:=TStringList.create;
   self.ObjectSpace.SQLSelect(format('select id from crmactivities where status=1 and X_Revision_ID=''%s'' ',[self.OID]),mList);
   if mlist.count=0 then begin
       mActivityBO:=self.ObjectSpace.CreateObject(Class_CRMActivity);
       mActivityBO.new;
       mActivityBO.prefill;
       mActivityBO.SetFieldValueAsString('ActivityArea_ID',cActivityArea_ID);
       mActivityBO.SetFieldValueAsString('ActivityType_ID',cActivityType_ID);
       mActivityBO.SetFieldValueAsString('ActQueue_ID',cActQueue_ID);
       mActivityBO.SetFieldValueAsString('X_Revision_ID', self.OID);
       mActivityBO.SetFieldValueAsString('X_RevisionType_ID', self.GetFieldValueAsString('X_RevisionType_ID'));
       if self.GetFieldValueAsDateTime('X_LastRevisionDate')>0 then
       mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', self.GetFieldValueAsDateTime('X_LastRevisionDate')) else
       mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', trunc(Now));
       if self.GetFieldValueAsDateTime('X_LastRevisionDate')>0 then
       mActivityBO.SetFieldValueAsDateTime('RealStart$DATE', self.GetFieldValueAsDateTime('X_LastRevisionDate')) else
       mActivityBO.SetFieldValueAsDateTime('RealStart$DATE', trunc(Now));
       mActivityBO.SetFieldValueAsDateTime('SheduledEnd$DATE', self.GetFieldValueAsDateTime('X_NextRevisionDate'));
       mActivityBO.SetFieldValueAsString('Subject',self.GetFieldValueAsString('Code')+' '+self.GetFieldValueAsString('Name'));
       mActivityBO.SetFieldValueAsDateTime('X_LastRevDate',self.GetFieldValueAsDateTime('X_LastRevisionDate'));
       mActivityBO.SetFieldValueAsInteger('Status',1);
       mActivityBO.SetFieldValueAsString('X_reklamace_poznamka','a');
       mActivityBO.save;
   end;
   mlist.Free;
 end;
end;

begin
end.