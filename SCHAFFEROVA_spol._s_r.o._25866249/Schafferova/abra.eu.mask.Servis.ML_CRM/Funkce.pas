uses 'abra.eu.mask.Servis.ML_CRM.const';

function NxCRM(State:integer;Self: TNxCustomBusinessObject;mTechnik_ID:string;mF_start:Date;mF_konec:Date) : boolean;
var
  MSum:integer;
  mhodnota:double;
  mr:tstringlist;
  mheaderBO:TNxCustomBusinessObject;
  zapis:Boolean;
  I:integer;
begin
 zapis:=false;
 mr:=TStringList.Create;
               mheaderBO:= self.ObjectSpace.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');

               try
                   self.ObjectSpace.SQLSelect('select id from CRMActivities where x_HeadParent_ID=' + quotedstr(self.GetFieldValueAsString('Parent_ID.id')) +
                                         ' and SolverRole_ID=' + quotedstr(self.GetFieldValueAsString('WorkerRole_ID')),mr);
                    if mr.count>1 then begin
                       for i := 0 to mR.Count - 1 do begin
                            mheaderBO.load(mr.Strings[0],nil);
                            mHeaderBO.Delete;
                            if ladit then NxShowSimpleMessage('Více crm mazání',nil);
                       end;
                    end;
                    if mr.count=1 then begin
                      mheaderBO.load(mr.Strings[0],nil);
                      //mHeaderBO.SetFieldValueAsInteger('Status', 1);
                      if ladit then NxShowSimpleMessage('oprava jednoho Jeden crm',nil);
                    end;


                 if mr.count<>1 then begin
                        mHeaderBO.New;
                        if ladit then NxShowSimpleMessage('Nový CRM',nil);
                        mHeaderBO.Prefill;
                        zapis:=true;
                        mHeaderBO.SetFieldValueAsString('ActivityArea_ID', mActivityArea_ID);
                        mHeaderBO.SetFieldValueAsString('ActivityType_ID', mActivityType_ID);
                            mHeaderBO.SetFieldValueAsString('X_Parent_id', self.OID);
                            mHeaderBO.SetFieldValueAsString('X_HeadParent_ID', self.GetFieldValueAsString('parent_id.id'));
                            mHeaderBO.SetFieldValueAsString('ActQueue_ID', self.GetFieldValueAsString('parent_id.ServiceDocument_ID.DocQueue_id.X_ActDocQueue_ID'));
                            mHeaderBO.SetFieldValueAsString('Firm_ID', self.GetFieldValueAsString('parent_id.ServiceDocument_ID.Firm_id'));
                            mHeaderBO.SetFieldValueAsString('Person_ID', self.GetFieldValueAsString('parent_id.ServiceDocument_ID.Person_ID'));
                            mHeaderBO.SetFieldValueAsString('Division_ID', self.GetFieldValueAsString('parent_id.ServiceDocument_ID.Division_ID'));
                            mHeaderBO.SetFieldValueAsString('Subject', self.GetFieldValueAsString('parent_id.ServiceDocument_ID.ServicedObject_ID.Code') +' - ' +

                                                         self.GetFieldValueAsString('parent_id.ServiceDocument_ID.ServicedObject_ID.Name') +', ' +
                                                         self.GetFieldValueAsString('parent_id.ServiceDocument_ID.Firm_ID.Name') +' - ' +




                                                        );

                        mHeaderBO.SetFieldValueAsString('ActivityProcess_ID',mActivityProcess_ID); // zkontrolovat
                        mHeaderBO.SetFieldValueAsInteger('Status', 1);
                        mHeaderBO.SetFieldValueAsDateTime('SheduledStart$Date',mF_start);
                        mHeaderBO.SetFieldValueAsDateTime('SheduledEnd$Date', mF_konec);
                        mHeaderBO.SetFieldValueAsDateTime('RealStart$Date',mF_start);
                        mHeaderBO.SetFieldValueAsDateTime('RealEnd$Date', mF_konec);
                        zapis:=true;

                  end ;
                    if mHeaderBO.getFieldValueAsString('SolverRole_ID')<>mTechnik_ID then begin
                       zapis:=true;
                       mHeaderBO.SetFieldValueAsString('SolverRole_ID', mTechnik_ID);
                       mHeaderBO.SetFieldValueAsDateTime('SheduledStart$Date',mF_start);
                        mHeaderBO.SetFieldValueAsDateTime('SheduledEnd$Date', mF_konec);
                    end;
                    if mHeaderBO.getFieldValueAsDateTime('RealStart$Date')<>mF_start then begin
                       zapis:=true;
                       mHeaderBO.SetFieldValueAsDateTime('RealStart$Date', mF_start);
                       mHeaderBO.SetFieldValueAsDateTime('SheduledStart$Date',mF_start);
                        mHeaderBO.SetFieldValueAsDateTime('SheduledEnd$Date', mF_konec);
                    end;
                    if mHeaderBO.getFieldValueAsDateTime('RealEnd$Date')<>mF_konec then begin
                       zapis:=true;
                       mHeaderBO.SetFieldValueAsDateTime('RealEnd$Date', mF_konec);
                       mHeaderBO.SetFieldValueAsDateTime('SheduledStart$Date',mF_start);
                        mHeaderBO.SetFieldValueAsDateTime('SheduledEnd$Date', mF_konec);
                    end;


                    if zapis then begin
                       if ladit then NxShowSimpleMessage('Uložení CRM',nil);
                       mheaderBO.Save;
                       zapis:=false;
                    end;

              finally
                  mheaderBO.free;
              end ;
end;




begin
end.