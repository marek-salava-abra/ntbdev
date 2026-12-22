uses 'eu.abra.prohlidky.const', 'eu.abra.prohlidky.fce';

procedure CheckRevisions (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mActivityBO, mBO:TNxCustomBusinessObject;
 i:integer;
 mString, mTO:String;
begin
  mList:=TStringList.Create;
  OS.SQLSelect(Format('select a.ID from defrolldata A '+
                      'left join defrolldata d on d.id=a.X_RevisionType_ID '+
                      'WHERE A.CLSID = ''ARTV4LHETHOOZ0OAN4IM2CYGQS'' AND '+
                      'D.CLSID=''2AYTITELSLWO50TBRM2XMVFC1O'' and '+
                      '(CAST((A.X_NextRevisionDate-d.X_daysbefore) AS NUMERIC(18,10)) >= %s AND CAST((A.X_NextRevisionDate-d.X_daysbefore) AS NUMERIC(18,10)) < %s) '+
                      'and a.X_GenerateNext=''A'' and not(a.X_RevisionType_ID is null)',[inttostr(trunc(date)),inttostr(trunc(date+1))]),mlist);
  if mList.Count>0 then begin
    for i:=0 to mList.Count-1 do begin
       mBO:=OS.CreateObject('ARTV4LHETHOOZ0OAN4IM2CYGQS');
       mBO.Load(mlist.Strings[i],nil);
       {mActivityBO:=OS.CreateObject(Class_CRMActivity);
       mActivityBO.new;
       mActivityBO.prefill;
       mActivityBO.SetFieldValueAsString('ActivityArea_ID',cActivityArea_ID);
       mActivityBO.SetFieldValueAsString('ActivityType_ID',cActivityType_ID);
       mActivityBO.SetFieldValueAsString('ActQueue_ID',cActQueue_ID);
       mActivityBO.SetFieldValueAsString('X_Revision_ID', mBO.OID);
       mActivityBO.SetFieldValueAsString('X_RevisionType_ID', mBO.GetFieldValueAsString('X_RevisionType_ID'));
       mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', mbo.GetFieldValueAsDateTime('X_NextRevisionDate')-mActivityBO.GetFieldValueAsInteger('X_RevisionType_ID.X_DaysBefore'));
       mActivityBO.SetFieldValueAsDateTime('SheduledEnd$DATE', mbo.GetFieldValueAsDateTime('X_NextRevisionDate'));
       mActivityBO.SetFieldValueAsString('Subject',mbo.GetFieldValueAsString('Code')+' '+mbo.GetFieldValueAsString('Name'));
       mActivityBO.SetFieldValueAsDateTime('X_LastRevDate',mbo.GetFieldValueAsDateTime('X_LastRevisionDate'));
       mActivityBO.SetFieldValueAsInteger('Status',1);
       mActivityBO.save; }
       //mail odpovědná osoba
       mTO:=mbo.GetFieldValueAsString('X_RevisionType_ID.X_Person_ID.Address_ID.Email');
       SendInternalMail(OS,mTO,'','',
                        'Nová aktivita ','Pro '+mbo.DisplayName+' vznikla nová prohlídka/revize typu '+Mbo.GetFieldValueAsString('X_RevisionType_ID.Name')+
                        ' s plánovaným datem ukončení '+FormatDateTime('d.m.yyyy',mbo.GetFieldValueAsDateTime('X_NextRevisionDate'))+#13#10+mbo.GetFieldValueAsString('X_Note'),'',
                        '',cDivision_ID,'',1);
       mActivityBO.free;
       mBO.free;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.