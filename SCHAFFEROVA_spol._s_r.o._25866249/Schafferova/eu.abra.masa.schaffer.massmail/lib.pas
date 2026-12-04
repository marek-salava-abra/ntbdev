procedure SendGroupMail (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:tstringlist;
 mTextBO, mFirmBO:TNxCustomBusinessObject;
 mFirm_ID:String;
 mR:TMemoryDataset;
 mMessage,mDateFrom, mDateTo, mDateFromSQL, mDateToSQL:String;
 mTotalAmount:Extended;
 mEmailBody, mEmailSubject, mTo, mBT_TO,mReplyTo, mNextYear:string;
begin
  mR:=TMemoryDataset.Create(nil);
  mMessage:='';
  mReplyTo:='';
  mDateFrom:='1.1.2025';
  mDateTo:='31.10.2025';
  mNextYear:='2026';
  mDateFromSQL:=IntToStr(Trunc(StrToDate(mDateFrom)));
  mDateToSQL:=IntToStr(1+Trunc(StrToDate(mDateTo)));
  OS.SQLSelect2('Select B.TotalAmountWithoutVAT as TotalAmountWithoutVAT, A.Code as Code,A.ID as Firm_ID, B.TotalAmount AS TotalAmount '+
               'from  SubscriberTurnovers2(0, 0, 0, ''A'', 0,  '+
               ' ''A'', '+mDateFromSQL+','+mDateToSQL+', '''', '+
               ' ''N'', 0, 0, '+
               ' ''N'', 0, 0, '+
               ' '''', '''', ''0'', '+
               ' '''', ''0'', '''', ''0'', '''', ''0'') B '+
               ' LEFT JOIN Firms A ON A.ID=B.ID WHERE (B.TotalAmount BETWEEN 25000 and 250000 ) and '+
               ' A.DealerCategory_id  in (''1200000101'',''4200000101'',''2200000101'',''5200000101'','+
               ' ''6200000101'',''4400000101'',''4300000101'',''4500000101'',''5600000101'') ', mR);
  if mR.RecordCount>0 then begin
    mTextBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
    mTextBO.Load('33T2000101',nil);
    mEmailBody:=mTextBO.GetFieldValueAsString('X_note');
    mR.First;
    While Not(mR.Eof) do begin
       mEmailBody:=mTextBO.GetFieldValueAsString('X_note');
       mFirm_ID:=mr.FieldByName('Firm_ID').AsString;
       mTotalAmount:=mR.FieldByName('TotalAmount').AsFloat;
       mFirmBO:=OS.CreateObject(Class_Firm);
       mFirmBO.Load(mFirm_ID,nil);
       mTO:=mFirmBO.GetFieldValueAsString('ElectronicAddress_ID.Email');
       mBT_TO:=mFirmBO.GetFieldValueAsString('X_BusTransaction_ID.U_Email');
       mEmailBody:=NxSearchReplace(mEmailBody,'#FIRMA#',mFirmBO.GetFieldValueAsString('Name'),[srAll]);
       mEmailBody:=NxSearchReplace(mEmailBody,'#ULICE#',mFirmBO.GetFieldValueAsString('ResidenceAddress_ID.Street'),[srAll]);
       mEmailBody:=NxSearchReplace(mEmailBody,'#MESTO#',mFirmBO.GetFieldValueAsString('ResidenceAddress_ID.City'),[srAll]);
       mEmailBody:=NxSearchReplace(mEmailBody,'#PSC#',mFirmBO.GetFieldValueAsString('ResidenceAddress_ID.PostCode'),[srAll]);
       mEmailBody:=NxSearchReplace(mEmailBody,'#CASTKA#',FloatToStrF(mTotalAmount,ffCurrency,12,2),[srAll]);
       mEmailBody:=NxSearchReplace(mEmailBody,'#PRISTIROK#',mNextYear,[srAll]);
       mEmailBody:=NxSearchReplace(mEmailBody,'#DATUMOD#',mDateFrom,[srAll]);
       mEmailBody:=NxSearchReplace(mEmailBody,'#DATUMDO#',mDateTo,[srAll]);
       if not(NxIsValidEMail(mto,false)) then mTO:='bezemailu@odonto.cz';
       {SendInternalMail(OS,'koval@odonto.cz;Muranyi@odonto.cz','','',
                               mTextBO.GetFieldValueAsString('X_Subject')+mFirmBO.GetFieldValueAsString('Name'),mEmailBody,
                               mFirm_ID,'1000000102','', mReplyTo, mFirmBO.GetFieldValueAsString('X_BusTransaction_ID')); }
       SendInternalMail(OS, mTo,mBT_TO,'koval@odonto.cz',
                               mTextBO.GetFieldValueAsString('X_Subject')+mFirmBO.GetFieldValueAsString('Name'),mEmailBody,
                               mFirm_ID,'1000000102','', mReplyTo, mFirmBO.GetFieldValueAsString('X_BusTransaction_ID'));
       mMessage:=mMessage+#13#10+'Firm_ID: '+mFirm_ID+' '+mFirmBO.DisplayName+' celkem '+FloatToStr(mTotalAmount)+'  '+mDateFromSQL+'   '+mDateToSQL;
       mFirmBO.free;
     mR.Next;
    end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
        ABody:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string; aBusTransaction_ID:string;);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','2110000101');
     if (aBusTransaction_ID='1200000101') then mMailBO.SetFieldValueAsString('EmailAccount_ID','2100000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsInteger('BodySavedAs',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMailBO.SetFieldValueAsString('ReplyTo',AReplyTo);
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

     mMailBO.Save;
     mMailBO.free;

  end;
end;

begin
end.