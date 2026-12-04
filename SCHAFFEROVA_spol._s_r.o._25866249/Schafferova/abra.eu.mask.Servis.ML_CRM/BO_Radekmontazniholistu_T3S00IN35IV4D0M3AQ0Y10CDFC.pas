  uses 'abra.eu.mask.Servis.ML_CRM.const',
       'abra.eu.mask.Servis.ML_CRM.funkce';



procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
mresult:boolean;
mr,mr1:TStringList;
MBO:TNxCustomBusinessObject;
mMon:TNxCustomBusinessMonikerCollection;
zapis:Boolean;
begin
     if self.GetFieldValueAsInteger('itemtype')=0 then begin
     zapis:=false;
           mr:=TStringList.Create;
              self.ObjectSpace.SQLSelect('select id from CRMActivities where x_HeadParent_ID=' + quotedstr(self.GetFieldValueAsString('parent_id.id')) +
                                         ' and SolverRole_ID=' + quotedstr(self.GetFieldValueAsString('WorkerRole_ID')),mr);
              if mr.Count>0 then begin
                                //NxShowSimpleMessage('existuje',nil);

                 try
                    mbo:=self.ObjectSpace.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
                    mbo.Load(mr.Strings[0],nil);
                    if mbo.GetFieldValueAsString('SolverRole_ID')<>self.GetFieldValueAsString('WorkerRole_ID') then begin
                        zapis:=true;
                    end;
                    if mbo.GetFieldValueAsDateTime('Realend$Date')<> self.GetFieldValueAsDateTime('parent_id.EndDate$DATE') then begin
                        zapis:=true;
                    end;
                    if mbo.GetFieldValueAsDateTime('RealStart$Date')<> self.GetFieldValueAsDateTime('parent_id.StartDate$DATE') then begin
                        zapis:=true;
                    end;

                    if mbo.GetFieldValueAsDateTime('Sheduledend$Date')<> self.GetFieldValueAsDateTime('parent_id.EndDate$DATE') then begin
                        zapis:=true;
                    end;
                    if mbo.GetFieldValueAsDateTime('SheduledStart$Date')<> self.GetFieldValueAsDateTime('parent_id.StartDate$DATE') then begin
                        zapis:=true;
                    end;

                    if zapis then begin

                    end;
                 finally
                      mbo.free;

                  end;
              end;
              mresult:=NxCRM(0,Self,self.GetFieldValueAsString('WorkerRole_ID'),
                                  self.GetFieldValueAsDateTime('parent_id.StartDate$DATE'),
                                  self.GetFieldValueAsDateTime('parent_id.EndDate$DATE'));
end;
end;


begin
end.

