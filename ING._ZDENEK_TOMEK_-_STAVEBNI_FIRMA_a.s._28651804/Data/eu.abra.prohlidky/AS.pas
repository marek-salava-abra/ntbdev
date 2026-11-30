uses 'eu.abra.prohlidky.const', 'eu.abra.prohlidky.fce';

procedure CheckRevisions (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mActivityBO, mBO:TNxCustomBusinessObject;
 i:integer;
 mString, mTO:String;
 mMessage, mProvadi,mFirma, mSubject, mSPZ:string;
begin
  mMessage:='';
  mList:=TStringList.Create;
  OS.SQLSelect(Format('select a.ID from defrolldata A '+
                      'left join defrolldata d on d.id=a.X_RevisionType_ID '+
                      'WHERE A.CLSID = ''ARTV4LHETHOOZ0OAN4IM2CYGQS'' AND '+
                      'D.CLSID=''2AYTITELSLWO50TBRM2XMVFC1O'' and '+
                      '(CAST((A.X_NextRevisionDate-d.X_daysbefore) AS NUMERIC(18,10)) >= %s AND CAST((A.X_NextRevisionDate-d.X_daysbefore) AS NUMERIC(18,10)) < %s) '+
                      'and a.X_GenerateNext=''A'' and not(a.X_RevisionType_ID is null)',[inttostr(trunc(date)),inttostr(trunc(date+1))]),mlist);
  if mList.Count>0 then begin
    for i:=0 to mList.Count-1 do begin
      try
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
       mProvadi:='';
       mSubject:='';
       mSPZ:='';
       if not(NxIsEmptyOID(mbo.GetFieldValueAsString('X_RevisionType_ID.X_ProvideBy_ID'))) then begin
         mFirma:=OS.SQLSelectFirstAsString('Select f.name from firmpersons fp left join firms f on f.id=fp.parent_id where fp.person_id='+Quotedstr(mbo.GetFieldValueAsString('X_RevisionType_ID.X_ProvideBy_ID')),'');
         mProvadi:=Trim(mbo.GetFieldValueAsString('X_RevisionType_ID.X_ProvideBy_ID.Title')+' '+mbo.GetFieldValueAsString('X_RevisionType_ID.X_ProvideBy_ID.FirstName')+' '+
                   mbo.GetFieldValueAsString('X_RevisionType_ID.X_ProvideBy_ID.LastName'))+#13#10+
                   ';telefon '+mbo.GetFieldValueAsString('X_RevisionType_ID.X_ProvideBy_ID.Address_ID.PhoneNumber1')+#13#10+
                   ';firma '+mFirma;

       end;
       // doplnit do těla mailu kdo provádí, titul, jméno, telefon email, firma
       mSubject:=mbo.GetFieldValueAsString('Name')+';'+mBO.GetFieldValueAsString('X_RevisionType_ID.Name')+';termín '+FormatDateTime('d.m.yyyy',mbo.GetFieldValueAsDateTime('X_NextRevisionDate'));
       if mBO.GetFieldValueAsInteger('X_SelectedType')=2 then begin
        mSPZ:=OS.SQLSelectFirstAsString('select ean from assetcards where id='+QuotedStr(mbo.GetFieldValueAsString('X_Selected_ID')),'');
        mSubject:=mbo.GetFieldValueAsString('Name')+';'+mSPZ+';'+mBO.GetFieldValueAsString('X_RevisionType_ID.Name')+';termín '+FormatDateTime('d.m.yyyy',mbo.GetFieldValueAsDateTime('X_NextRevisionDate'));
       end;
       mTO:=mbo.GetFieldValueAsString('X_RevisionType_ID.X_Person_ID.Address_ID.Email');
       if NxIsValidEMail(mTO,false) then
        SendInternalMail(OS,mTO,'','',
                        {mBO.GetFieldValueAsString('X_RevisionType_ID.Name')} mSubject,'Pro '+mbo.DisplayName+' vznikla nová prohlídka/revize typu '+Mbo.GetFieldValueAsString('X_RevisionType_ID.Name')+
                        ' s plánovaným datem ukončení '+FormatDateTime('d.m.yyyy',mbo.GetFieldValueAsDateTime('X_NextRevisionDate'))+';'+#13#10+#13#10+mProvadi,'',
                        '',cDivision_ID,'',1);
       mMessage:=mMessage+#13#10+'Aktivita '+mBO.DisplayName+' cílový email '+mTO;
       mActivityBO.free;
       mBO.free;
      except
        mMessage:=mMessage+#13#10+' id aktivity '+mList.Strings[i]+#13#10+ExceptionMessage;
      end;
    end;
  end;
  Success := True;
  LogInfoStr := 'Počet záznamů ke zpracování '+IntToStr(mlist.Count)+#13#10+mMessage;
end;

begin
end.