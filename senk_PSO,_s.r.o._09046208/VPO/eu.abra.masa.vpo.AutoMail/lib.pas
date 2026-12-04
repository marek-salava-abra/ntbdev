procedure CreateMailForReclamation(OS: TNxCustomObjectSpace;   var Success: Boolean; var LogInfoStr: String);
var
 mDivisionMailList,mActivityList:TStringList;
 i,j:integer;
 mActivityBO, mTextBO:TNxCustomBusinessObject;
 mMailBody, mSubject, mTO, mCCTo, mTemp, mStatus, mMessage:string;
begin
  {úloha zjistí dnes zavedené aktivity do řady dokladů 1100000101 seskupit za středisko
   číslo aktivity, zakázka, název zakázníka, popis v aktivitě, odpověď
   první email notofikace zakázky když prázdný tak address_id.Email
   scrEmailBusOrderState vždy


SendInternalMail(AOS, 'marek.salava@abra.eu',mTO,'',
                         'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' obsahuje nulové množstí',
                         'Zakázka obsahuje nulové množství',
                         'Přílohy',mROHead.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
  }
  mMessage:='';
  mDivisionMailList:=TStringList.Create;
  OS.SQLSelect('Select distinct division_id from crmactivities where ((actqueue_id=''1100000101'') or (actqueue_id=''1500000101'')) and CreatedAt$Date>'+IntToStr(Trunc(date)),mDivisionMailList);
  if mDivisionMailList.count=0 then mMessage:='Dnes není co odesílat';
  if mDivisionMailList.Count>0 then begin
    for i:=0 to mDivisionMailList.Count-1 do begin
      mMailBody:='';
      mActivityList:=TStringList.Create;
      mActivityList.Clear;
      OS.SQLSelect('Select id from crmactivities where ((actqueue_id=''1100000101'') or (actqueue_id=''1500000101'')) and ((status=0) or (status=1)) and CreatedAt$Date>='+IntToStr(Trunc(date))+
                   ' and division_id='+QuotedStr(mDivisionMailList.Strings[i]),mActivityList);
      for j:=0 to mActivityList.count-1 do begin
         mActivityBO:=OS.CreateObject(Class_CRMActivity);
         mActivityBO.Load(mActivityList.Strings[j],nil);
         mTo:=mActivityBO.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak');
         if not(NxIsValidEMail(mto,False)) then mTO:=mActivityBO.GetFieldValueAsString('Division_ID.Address_ID.Email');
         mCCTo:=scrEmailBusOrderState(OS);
         mMessage:=mMessage+#13#10+mActivityBO.DisplayName;
         mTextBO:=OS.CreateObject(Class_BO_MailText);
         mTextBO.Load('~0000056LQ',nil);
         mSubject:=mTextBO.GetFieldValueAsString('X_Mail_Subject');
         mMailBody:=mTextBO.GetFieldValueAsString('X_Note');
         if mActivityBO.GetFieldValueAsInteger('Status')=0 then mStatus:='Neřešeno';
         if mActivityBO.GetFieldValueAsInteger('Status')=1 then mStatus:='V procesu';
         if mActivityBO.GetFieldValueAsInteger('Status')=2 then mStatus:='Dokončeno';
         mSubject:=NxSearchReplace(mSubject,'#BusOrderCode#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Code'),[srAll]);
         mSubject:=NxSearchReplace(mSubject,'#ActNumber#',mActivityBO.DisplayName,[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#BusOrderCode#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Code'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#BusOrderName#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Name'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#FirmOfficeName#',mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.Street')+', '+
                                                                 mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.PostCode')+' '+
                                                                 mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.City'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Subject#',mActivityBO.GetFieldValueAsString('Subject'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Description#',mActivityBO.GetFieldValueAsString('Description'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Answer#',mActivityBO.GetFieldValueAsString('Answer'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#EndDate#',FormatDateTime('d.m.yyyy',mActivityBO.GetFieldValueAsDateTime('Sheduledend$DATE')),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#ActNumber#',mActivityBO.DisplayName,[srAll]);
         if mActivityBO.GetFieldValueAsDateTime('RealEnd$DATE')>mActivityBO.GetFieldValueAsDateTime('Sheduledend$DATE') then
          mMailBody:=NxSearchReplace(mMailBody,'#RealEndDate#',FormatDateTime('d.m.yyyy',mActivityBO.GetFieldValueAsDateTime('RealEnd$DATE')),[srAll])
           else
          mMailBody:=NxSearchReplace(mMailBody,'#RealEndDate#','',[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Status#',mStatus,[srAll]);
         SendInternalMail(OS,mTO,'',mCCTo,mSubject,mMailBody,'','',mActivityBO.GetFieldValueAsString('Division_ID'),'','');
         mTextBO.free;
         mActivityBO.free;
      end;

    end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure CreateMailForEndOfReclamation(OS: TNxCustomObjectSpace;   var Success: Boolean; var LogInfoStr: String);
var
 mDivisionMailList,mActivityList:TStringList;
 i,j:integer;
 mActivityBO, mTextBO:TNxCustomBusinessObject;
 mMailBody, mSubject, mTO, mCCTo, mTemp, mStatus, mMessage:string;
begin
  mMessage:='';
  mDivisionMailList:=TStringList.Create;
  OS.SQLSelect('Select distinct division_id from crmactivities where ((actqueue_id=''1100000101'') or (actqueue_id=''1500000101'')) and Status=2 and RealEnd$DATE>'+IntToStr(Trunc(date))+' and RealEnd$DATE<'+IntToStr(Trunc(date+1)),mDivisionMailList);
  //mMessage:=mMessage+#13#10+'Select distinct division_id from crmactivities where ((actqueue_id=''1100000101'') or (actqueue_id=''1500000101'')) and Status=2 and RealEnd$DATE>'+IntToStr(Trunc(date));
  if mDivisionMailList.count=0 then mMessage:='Dnes není co odesílat';
  if mDivisionMailList.Count>0 then begin
    for i:=0 to mDivisionMailList.Count-1 do begin
      mMailBody:='';
      mActivityList:=TStringList.Create;
      mActivityList.Clear;
      OS.SQLSelect('Select id from crmactivities where ((actqueue_id=''1100000101'') or (actqueue_id=''1500000101'')) and Status=2 and RealEnd$DATE>'+IntToStr(Trunc(date))+' and RealEnd$DATE<'+IntToStr(Trunc(date+1))+
                   ' and division_id='+QuotedStr(mDivisionMailList.Strings[i]),mActivityList);
      //mMessage:=mMessage+#13#10+'Select id from crmactivities where ((actqueue_id=''1100000101'') or (actqueue_id=''1500000101'')) and Status=2 and RealEnd$DATE>'+IntToStr(Trunc(date))+
      //             ' and division_id='+QuotedStr(mDivisionMailList.Strings[i]);
      for j:=0 to mActivityList.count-1 do begin
         mActivityBO:=OS.CreateObject(Class_CRMActivity);
         mActivityBO.Load(mActivityList.Strings[j],nil);
         mTo:=mActivityBO.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak');
         if not(NxIsValidEMail(mto,False)) then mTO:=mActivityBO.GetFieldValueAsString('Division_ID.Address_ID.Email');
         mCCTo:=scrEmailBusOrderState(OS);
         mMessage:=mMessage+#13#10+mActivityBO.DisplayName;
         mTextBO:=OS.CreateObject(Class_BO_MailText);
         mTextBO.Load('~0000056LQ',nil);
         mSubject:=mTextBO.GetFieldValueAsString('X_Mail_Subject');
         mMailBody:=mTextBO.GetFieldValueAsString('X_Note');
         if mActivityBO.GetFieldValueAsInteger('Status')=0 then mStatus:='Neřešeno';
         if mActivityBO.GetFieldValueAsInteger('Status')=1 then mStatus:='V procesu';
         if mActivityBO.GetFieldValueAsInteger('Status')=2 then mStatus:='Dokončeno';
         mSubject:=NxSearchReplace(mSubject,'#BusOrderCode#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Code'),[srAll]);
         mSubject:=NxSearchReplace(mSubject,'#ActNumber#',mActivityBO.DisplayName,[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#BusOrderCode#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Code'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#BusOrderName#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Name'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#FirmOfficeName#',mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.Street')+', '+
                                                                 mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.PostCode')+' '+
                                                                 mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.City'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Subject#',mActivityBO.GetFieldValueAsString('Subject'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Description#',mActivityBO.GetFieldValueAsString('Description'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Answer#',mActivityBO.GetFieldValueAsString('Answer'),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#EndDate#',FormatDateTime('d.m.yyyy',mActivityBO.GetFieldValueAsDateTime('Sheduledend$DATE')),[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#ActNumber#',mActivityBO.DisplayName,[srAll]);
         if mActivityBO.GetFieldValueAsDateTime('RealEnd$DATE')>mActivityBO.GetFieldValueAsDateTime('Sheduledend$DATE') then
          mMailBody:=NxSearchReplace(mMailBody,'#RealEndDate#',FormatDateTime('d.m.yyyy',mActivityBO.GetFieldValueAsDateTime('RealEnd$DATE')),[srAll])
           else
          mMailBody:=NxSearchReplace(mMailBody,'#RealEndDate#','',[srAll]);
         mMailBody:=NxSearchReplace(mMailBody,'#Status#',mStatus,[srAll]);
         SendInternalMail(OS,mTO,'',mCCTo,mSubject,mMailBody,'','',mActivityBO.GetFieldValueAsString('Division_ID'),'','');
         mTextBO.free;
         mActivityBO.free;

      end;
     // SendInternalMail(OS,mTO,'',mCCTo,mSubject,mMailBody,'','',mActivityBO.GetFieldValueAsString('Division_ID'),'','');
    end;
  end;

  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure CreateMailMontaz(OS: TNxCustomObjectSpace;   var Success: Boolean; var LogInfoStr: String);
var
 mSolverRoleList,mActivityList:TStringList;
 i,j:integer;
 mActivityBO, mTextBO:TNxCustomBusinessObject;
 mMailBody, mSubject, mTO, mCCTo, mFname, mReport_ID, mMessage, mHTMLBODY:string;
 mPondeli:Extended;
begin
  {řada aktivit M a MR, plan termín následující pondělí až +7, rozdělit po SolverRole_ID odeslat na X_mail_mont_skupiny
   scrEmailBusOrderState vždy
   doklad, zakázka, firma, adresa, plán datum
  }
  mPondeli:=GetNextMonday(date)+1;
  mReport_ID:='1PE1000101';
  mSolverRoleList:=TStringList.Create;
  mTextBO:=OS.CreateObject(Class_BO_MailText);
  mTextBO.Load('~00000509H',nil);
  OS.SQLSelect('Select distinct solverrole_id from crmactivities where actqueue_id in (''1000000101'',''1910000101'') and (SheduledStart$DATE >= '+
               IntToStr(Trunc(mPondeli))+ ' and SheduledStart$DATE < '+IntToStr(Trunc(mPondeli+7))+')', mSolverRoleList);
  if mSolverRoleList.Count>0 then begin
   mMessage:=''+#13#10+'_________________________________________________';
   //aktivita v procesu, vyloučit role MR-V a MR-O přes ID
    for i:=0 to mSolverRoleList.Count-1 do begin
     if not(mSolverRoleList.Strings[i] in ['1N00000101','2N00000101']) then begin
        mHTMLBODY:=mTextBO.GetFieldValueAsString('X_Note');
        mMailBody:='<table border="1" style="border-collapse: separate; border-spacing: 5px;"><thead><tr>'+
                   '<th>Aktivita</th><th>Zakázka</th><th>Datum</th><th>Firma</th><th style="width: 400px;">Místo</th><th>Telefon stavba</th><th>Telefon zákazník</th>'+
                   '</tr></thead><tbody>';
        mActivityList:=TStringList.Create;
        mActivityList.Clear;
        OS.SQLSelect('Select id from crmactivities where actqueue_id in (''1000000101'',''1910000101'') and (SheduledStart$DATE >= '+
                     IntToStr(Trunc(mPondeli))+ ' and SheduledStart$DATE < '+IntToStr(Trunc(mPondeli+7))+') '+
                     ' and status=1 and SolverRole_ID='+QuotedStr(mSolverRoleList.Strings[i])+' order by SheduledStart$DATE',mActivityList);
        for j:=0 to mActivityList.count-1 do begin
           mActivityBO:=OS.CreateObject(Class_CRMActivity);
           mActivityBO.Load(mActivityList.Strings[j],nil);
           if j=0 then begin
            mSubject:=mTextBO.GetFieldValueAsString('X_Mail_Subject');
            mSubject:=NxSearchReplace(mSubject,'#NAME#',mActivityBO.GetFieldValueAsString('SolverRole_ID.ShortName'),[srAll]);
            mSubject:=NxSearchReplace(mSubject,'#DATEFROM#',DateToStr(mPondeli),[srAll]);
            mSubject:=NxSearchReplace(mSubject,'#DATETO#',DateToStr(mPondeli+6),[srAll]);
            mTo:=mActivityBO.GetFieldValueAsString('SolverRole_ID.X_mail_mont_skupiny');
            mCCTo:=scrEmailBusOrderState(OS);
           end;
           mMailBody:=mMailBody+'<tr>'+
                      '<td>'+mActivityBO.DisplayName+'</td>'+
                      '<td>'+mActivityBO.GetFieldValueAsString('BusOrder_ID.Code')+'</td>'+
                      '<td>'+FormatDateTime('d.m.yyyy hh:nn', mActivityBO.GetFieldValueAsDateTime('SheduledStart$DATE'))+'</td>'+
                      '<td>'+mActivityBO.GetFieldValueAsString('Firm_ID.Name')+'</td>'+
                      '<td>'+mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.Street')+', '+
                      mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.City')+'</td>'+
                      '<td>'+mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.PhoneNumber1')+'</td>'+
                      '<td>'+mActivityBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PhoneNumber1')+'</td>'+
                      '</tr>';
        end;
        mMailBody:=mMailBody+'</tbody></table>';
        mHTMLBODY:=NxSearchReplace(mHTMLBODY,'#TABULKA#',mMailBody,[srall]);
        mFname:='Plan_skupina_'+mActivityBO.GetFieldValueAsString('SolverRole_ID.ShortName')+'.pdf';
        mMessage:=mMessage+#13#10+mActivityBO.GetFieldValueAsString('SolverRole_ID.ShortName')+'  '+
                                  mActivityBO.GetFieldValueAsString('SolverRole_ID.Name')+' počet aktivit: '+inttostr(mActivityList.count);
        CFxReportManager.PrintByIDs(NxCreateContext_1(mActivityBO),mActivityList,GetdynSource(OS,mReport_ID),mReport_ID,rtoFile,pekPDF,NxGetTempDir,mfName);
        SendInternalMail(OS,mTO,'',mCCTo,mSubject,mHTMLBODY,NxGetTempDir+mFname,'',mActivityBO.GetFieldValueAsString('Division_ID'),'','montaz@vpo.cz');
        DeleteFile(NxGetTempDir+mfName);
       end;
    end;
  end;
  Success := True;
  LogInfoStr := 'Odeslal jsem email pro skupiny: '+mMessage+#13#10+'_________________________________________________';
end;

procedure CreateMailForNotifyCustomer(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mActivityList:TStringList;
 i,j:integer;
 mActivityBO, mTextBO:TNxCustomBusinessObject;
 mMessage:String;
 mSubject, mBody, mTo, mCCTo, mDispVPO, mDispBrno, mReplyTO:string;
begin
  mActivityList:=TStringList.Create;
  mMessage:='';
  mDispVPO:='Jitka Vlachová<br>telefon: +420 737 263 021<br>e-mail: vlachova@vpo.cz';
  mDispBrno:='Tomáš Janáček<br>telefon: +420 739 033 809<br>e-mail: janacek@senk-realizace.cz';
  OS.SQLSelect('Select a.id from crmactivities a left join busorders b on b.id=a.busorder_id where a.status=1 and a.actqueue_id in (''1000000101'',''1910000101'') '+
               ' and a.correctedat$date>='+IntToStr(Trunc(date))+' and a.correctedat$date<'+IntToStr(Trunc(date+1))+
               ' and not((a.solverrole_id=''1N00000101'') or (a.solverrole_id=''2N00000101'') or (a.solverrole_id=''1CN0000101'')) and a.X_EmailSent=''N'' '+
               ' and a.SheduledStart$DATE>='+IntToStr(Trunc(date)),mActivityList);
  mMessage:=mMessage+#13#10+'Počet aktivit k odeslání: '+IntToStr(mActivityList.count);
  if mActivityList.count>0 then begin
   for i:=0 to mActivityList.count-1 do begin
     mActivityBO:=OS.CreateObject(Class_CRMActivity);
     mActivityBO.Load(mActivityList.Strings[i],nil);
     mTextBO:=OS.CreateObject(Class_BO_MailText);
     mTextBO.Load('~0000056K2',nil);
     mMessage:=mMessage+#13#10+mActivityBO.DisplayName;
     mSubject:=mTextBO.GetFieldValueAsString('X_Mail_Subject');
     mBody:=mTextBO.GetFieldValueAsString('X_Note');
     if NxIsValidEMail(mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.Email'),false) then
      mTo:=mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.Email') else
     mTO:=mActivityBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
     //mTO:='marek.salava@abra.eu';
     mCCTo:=scrEmailBusOrderState(OS);
     mSubject:=NxSearchReplace(mSubject,'#BusOrderCode#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Code'),[srAll]);
     mBody:=NxSearchReplace(mBody,'#BusOrderCode#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Code'),[srAll]);
     mBody:=NxSearchReplace(mBody,'#BusOrderName#',mActivityBO.GetFieldValueAsString('BusOrder_ID.Name'),[srAll]);
     mBody:=NxSearchReplace(mBody,'#FirmOfficeName#',mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.Street')+', '+
                                                                 mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.PostCode')+' '+
                                                                 mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.City'),[srAll]);
     mBody:=NxSearchReplace(mBody,'#ActNumber#',mActivityBO.DisplayName,[srAll]);
     mBody:=NxSearchReplace(mBody,'#DateFrom#',FormatDateTime('d.m.yyyy hh:nn',mActivityBO.GetFieldValueAsDateTime('SheduledStart$DATE')),[srAll]);
     mBody:=NxSearchReplace(mBody,'#DateTo#',FormatDateTime('d.m.yyyy hh:nn',mActivityBO.GetFieldValueAsDateTime('Sheduledend$DATE')),[srAll]);
     if mActivityBO.GetFieldValueAsInteger('X_Planovac')=3 then begin
       mBody:=NxSearchReplace(mBody,'#Dispecer#',mDispVPO,[srAll]);
       mReplyTO:='vlachova@vpo.cz';
      end else begin
       mBody:=NxSearchReplace(mBody,'#Dispecer#',mDispBrno,[srAll]);
       mReplyTO:='janacek@senk-realizace.cz';
      end;
     SendInternalMail(OS,mTO,'',mCCTo,mSubject,mBODY,'','',mActivityBO.GetFieldValueAsString('Division_ID'),'', mReplyTO);
     mTextBO.free;
     mActivityBO.SetFieldValueAsBoolean('X_EmailSent',true);
     mActivityBO.save;
     mActivityBO.free;
   end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure CreateMailForNotifyCustomer200(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mActivityList,mActivityListM, mBusOrderList, mLogs:TStringList;
 i,j:integer;
 mBusOrderBO, mTextBO,mActivityBO:TNxCustomBusinessObject;
 mBusOrderCode:String;
 mMaxDate:Extended;
 mSubject, mBody, mTo, mCCTo, mDispVPO, mDispBrno, mReplyTO:string;
begin

  mBusOrderList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Začátek úlohy.');
  mDispVPO:='Jitka Vlachová<br>telefon: +420 737 263 021<br>e-mail: vlachova@vpo.cz';
  mDispBrno:='Tomáš Janáček<br>telefon: +420 739 033 809<br>e-mail: janacek@senk-realizace.cz';
  OS.SQLSelect('Select id from BusOrders where X_stav = ''1Q10000101'' and X_typ_zakazky = ''1'' and hidden=''N'' order by code',mBusOrderList);
  mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Budeme kontrolovat '+IntToStr(mBusOrderList.count)+' obchodních zakázek');
  //zjistíme max datum naskladění u podzakázek
   for i:=0 to mBusOrderList.count-1 do begin
      mMaxDate:=OS.SQLSelectFirstAsExtended('Select max(X_PredpoklDatumNaskladneni) from busorders where X_typ_zakazky = ''2'' and hidden=''N'' and parent_id='
                                             +QuotedStr(mBusOrderList.Strings[i]),0);
      mBusOrderCode:=OS.SQLSelectFirstAsString('Select code from busorders where id='+QuotedStr(mBusOrderList.Strings[i]),'');
      if mMaxDate>0 then begin
        mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - zakázka '+mBusOrderCode+' má datum '+FormatDateTime('d.m.yyyy',mMaxDate)+' a rozdíl je '+FloatToStr(mMaxDate-date)+' dní');
        if ((mMaxDate-Date)=10) then begin
          mLogs.add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - rozdíl je deset dní, provedeme kontrolu na neshody.');
          mActivityList:=TStringList.Create;
          mActivityList.Clear;
          OS.SQLSelect('select a.id from crmactivities a left join busorders b on b.id=a.busorder_ID where (a.busorder_id='+
                        QuotedStr(mBusOrderList.Strings[i])+' or b.parent_id='+QuotedStr(mBusOrderList.Strings[i])+') and ((a.status=0) or (a.status=1)) and a.actqueue_id=''1500000101'' ',mActivityList);
          mActivityListM:=TStringList.Create;
          mActivityListM.Clear;
          OS.SQLSelect('select a.id from crmactivities a left join busorders b on b.id=a.busorder_ID where (a.busorder_id='+
                        QuotedStr(mBusOrderList.Strings[i])+' or b.parent_id='+QuotedStr(mBusOrderList.Strings[i])+') and ((a.actqueue_id=''1910000101'') or (a.actqueue_id=''1000000101'')) ',mActivityListM);
          if (mActivityList.count=0) and (mActivityListM.count>0) then begin
             mActivityBO:=OS.CreateObject(class_crmactivity);
             mActivityBO.load(mActivityListM.Strings[0],nil);
             mLogs.add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Počet neshod je nula, vytvoříme email');
             mBusOrderBO:=OS.CreateObject(Class_BusOrder);
             mBusOrderBO.load(mBusOrderList.Strings[i],nil);
             mTextBO:=OS.CreateObject(Class_BO_MailText);
             mTextBO.Load('~000005A51',nil);
             mSubject:=mTextBO.GetFieldValueAsString('X_Mail_Subject');
             mBody:=mTextBO.GetFieldValueAsString('X_Note');
             mTo:=OS.SQLSelectFirstAsString('Select a.email from addresses a join firmoffices fo on fo.address_id=a.id where fo.id='+QuotedStr(mBusOrderBO.GetFieldValueAsString('X_FirmOffice_ID')),'');
             if not(NxIsValidEMail(mTo,false)) then
              mTO:=mBusOrderBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
             mCCTo:=scrEmailBusOrderState(OS);
             mSubject:=NxSearchReplace(mSubject,'#BusOrderCode#',mBusOrderBO.GetFieldValueAsString('Code'),[srAll]);
             mBody:=NxSearchReplace(mBody,'#BusOrderCode#',mBusOrderBO.GetFieldValueAsString('Code'),[srAll]);
             mBody:=NxSearchReplace(mBody,'#BusOrderName#',mBusOrderBO.GetFieldValueAsString('Name'),[srAll]);
             mBody:=NxSearchReplace(mBody,'#FirmOfficeName#',mBusOrderBO.GetFieldValueAsString('X_FirmOffice_ID.Address_ID.Street')+', '+
                                                                 mBusOrderBO.GetFieldValueAsString('X_FirmOffice_ID.Address_ID.PostCode')+' '+
                                                                 mBusOrderBO.GetFieldValueAsString('X_FirmOffice_ID.Address_ID.City'),[srAll]);
             if mActivityBO.GetFieldValueAsInteger('X_Planovac')=3 then begin
               mBody:=NxSearchReplace(mBody,'#Dispecer#',mDispVPO,[srAll]);
               mReplyTO:='vlachova@vpo.cz';
              end else begin
               mBody:=NxSearchReplace(mBody,'#Dispecer#',mDispBrno,[srAll]);
               mReplyTO:='janacek@senk-realizace.cz';
              end;
             mActivityBO.free;
             SendInternalMail(OS,mTO,'',mCCTo,mSubject,mBODY,'','',mBusOrderBO.GetFieldValueAsString('Division_ID'),'', mReplyTO);
             mLogs.add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Email vytvořen');
          end;
        end;
      end else begin
        mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - zakázka '+mBusOrderCode+' nemá žádnou podzakázku s vyplněným datumem.');
      end;
   end;
  //
  mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Konec úlohy.');
  Success := True;
  LogInfoStr := ''+#13#10+mLogs.Text;
end;

function GetNextMonday(var aDate:TDate): TDate;
var
  Today: TDate;
  DaysToAdd: Integer;
begin
  Today := aDate;
  DaysToAdd := (8 - DayOfWeek(Today)) mod 7;
  if DaysToAdd = 0 then
    DaysToAdd := 7; // Pokud je dnes pondělí, posuneme na další týden
  Result := IncDay(Today, DaysToAdd);
end;


function scrEmailBusOrderState(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000013 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
  mEmail: string;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      mEmail:= (mList.Strings[0]);
      if NxIsValidEMail(mEmail,true) then Result:=mEmail;

  finally
    mList.Free;
  end;
end;


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID, aReplyTo:String);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1000000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     // mMailbo.SetFieldValueAsInteger('SentState',0);      //konecpt
     mMailbo.SetFieldValueAsInteger('SentState',1);    // k odeslání
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsInteger('BodySavedAs',1);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     if NxIsValidEMail(aReplyTo,false) then mMailBO.SetFieldValueAsString('ReplyTo',aReplyTo);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);
     end;
     mMailBO.Save;
     mMailBO.free;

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