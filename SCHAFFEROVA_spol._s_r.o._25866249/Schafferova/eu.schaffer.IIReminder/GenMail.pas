uses '.fce', '.const';

procedure SendService(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mSQL,fName:string;
 mCorrectDate:Boolean;
 mLogs, mList:TStringList;
 mStartDate, mEndDate:Extended;
 mOffset:integer;
 mPrintParams:TNxParameters;
begin
  mCorrectDate:=false;
  mLogs:=TStringList.Create;
  mLogs.Add('jsem ve dni '+IntToStr(DayOfTheMonth(date))+', v dalším kroku posoudíme, jestli je to první den měsíce');
  mOffSet:=2;
  if DayOfTheMonth(date)=1 then mCorrectDate:=True;
  if mCorrectDate then begin
     mPrintParams:=GlobParams;
     mStartDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet);
     mEndDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet+1);
     mPrintParams.GetOrCreateParam(dtInteger,'mStartDate').AsDateTime:=mStartDate;
     mPrintParams.GetOrCreateParam(dtInteger,'mEndDate').AsDateTime:=mEndDate;
     mSQL :=
      '  select b.id from servicedobjects b where ' +
      '  ( ' +
      '    (((B.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (B.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+')) and (B.Hidden = ''N'') and (B.X_BTKType in (''1'', ''2'', ''9'', ''13'', ''14'')) and (B.X_OutOfOrder = ''N'')) or ' +
      '    (((B.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (B.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+')) and (B.Hidden = ''N'') and not (B.X_BTKType in (''1'', ''2'', ''9'', ''13'', ''14'')) and (B.X_OutOfOrder = ''N'')) or ' +
      '    (((B.NextContactDate2$DATE >= '+NxFloatToIBStr(mStartDate)+') and (B.NextContactDate2$DATE < '+NxFloatToIBStr(mEndDate)+')) and (B.Hidden = ''N'') and (B.X_BTKType in (''1'', ''2'', ''6'', ''9'', ''13'', ''14'')) and (B.X_OutOfOrder = ''N'')) or ' +
      '    (((B.X_NextContactDate3$DATE >= '+NxFloatToIBStr(mStartDate)+') and (B.X_NextContactDate3$DATE < '+NxFloatToIBStr(mEndDate)+')) and (B.Hidden = ''N'') and (B.X_OutOfOrder = ''N'')) ' +
      '  ) ' +
      '  and b.payerfirm_id in ( ' +
      '    SELECT a.payerfirm_id FROM ServicedObjects A ' +
      '    WHERE ' +
      '      (((A.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+')) and (A.Hidden = ''N'') and (A.X_BTKType in (''1'', ''2'', ''9'', ''13'', ''14'')) and (A.X_OutOfOrder = ''N'')) or ' +
      '      (((A.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+')) and (A.Hidden = ''N'') and not (A.X_BTKType in (''1'', ''2'', ''9'', ''13'', ''14'')) and (A.X_OutOfOrder = ''N'')) or ' +
      '      (((A.NextContactDate2$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate2$DATE < '+NxFloatToIBStr(mEndDate)+')) and (A.Hidden = ''N'') and (A.X_BTKType in (''1'', ''2'', ''6'', ''9'', ''13'', ''14'')) and (A.X_OutOfOrder = ''N'')) or ' +
      '      (((A.X_NextContactDate3$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.X_NextContactDate3$DATE < '+NxFloatToIBStr(mEndDate)+')) and (A.Hidden = ''N'') and (A.X_OutOfOrder = ''N'')) ' +
      '    group by a.payerfirm_id having count(*) > 0 ' +
      '  ) ';
     mList:=TStringList.Create;
     OS.SQLSelect(mSQL,mList);
     if mList.count>0 then begin
           fname:='servis_'+NxRemoveDiacritics(FormatDateTime('mmmm', mStartDate))+'_'+FormatDateTime('YYYY', mStartDate)+'.pdf';
           CFxReportManager.PrintByIDs(NxCreateContext(OS),mList,GetDynSource(os,'CYT1000101'),'CYT1000101',rtoFile,pekPDF,NxGetTempDir,fName);
           SendInternalMail(OS, 'servis@odonto.cz','dokoupil@odonto.cz','schaffer@odonto.cz',
                               'Servisy na '+FormatDateTime('mmmm', mStartDate)+'_'+FormatDateTime('YYYY', mStartDate),'',
                               NxGetTempdir+'\'+fName,'F011000000','1000000102','', '','','','','',0);
           DeleteFile(NxGetTempdir+'\'+fName);

     end;
     mPrintParams.GetOrCreateParam(dtInteger,'mStartDate').AsDateTime:=0;
     mPrintParams.GetOrCreateParam(dtInteger,'mEndDate').AsDateTime:=0;
  end;
  Success := True;
  LogInfoStr := '';
end;

procedure GenMail00 (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);

var
 mIIList:TStringList;
 mFirmMail,mDivisionMail, mDateString, mReplyTo, mReminderEmail:String;
 mSQL:String;
 mIIBO, mTextBO:TNxCustomBusinessObject;
 mIIRow:TNxCustomBusinessMonikerCollection;
 mBusOrder_id, mDivision_ID,mBusTransaction_ID:String;
 i,j,k :Integer;
 fName, mText_ID:String;
 mIDList, mTextList:TStringList;
 mMailText, mMena:string;
begin
  mTextList:=TStringList.Create;
  OS.SQLSelect('Select id from DefRollData where clsid=''DCHDUXZ0S3RO1DVWDVB0PD51U0'' and hidden=''N'' and X_Typ=0 ',mTextList);
  for k:=0 to mTextList.Count-1 do begin

  mTextBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
  mTextBO.Load(mTextList.Strings[k],nil);
  mDateString:=IntToStr(trunc(Now-mTextBO.GetFieldValueAsInteger('X_DayAfter')));   //Počet dní po splatnosti
  mIIList:=TStringList.Create;
  try
      if (mTextBO.GetFieldValueAsString('X_COUNTRY_ID')='00000CZ000') then
      mSQL:='Select i.id from issuedinvoices i left join firms f on f.id=i.firm_id where i.amount-i.paidamount>10 and i.creditamount=0 and f.X_ExcludeReminder=''N'' and i.x_excluded=''N'' and i.duedate$date=''%s'' and (i.tradetype=1 or i.country_id=''00000SK000'') ' else
      mSQL:='Select i.id from issuedinvoices i left join firms f on f.id=i.firm_id where i.amount-i.paidamount>10 and i.creditamount=0 and f.X_ExcludeReminder=''N'' and i.x_excluded=''N'' and i.duedate$date=''%s'' and not(i.tradetype=1) and not( i.country_id=''00000SK000'') ';
      OS.SQLSelect(Format(mSQL, [mDateString]), mIIList);
      if mIIList.Count>0 then begin
      for i:=0 to mIIList.count-1 do begin
         mIDList:=TStringList.Create;
         mDivision_ID:='';
         mDivisionMail:='';
         mBusOrder_id:='';
         mReminderEmail:='Prázdný';
         mIIBO:= OS.CreateObject(Class_IssuedInvoice);
         mMailText:=mTextBO.GetFieldValueAsString('X_note');
         mIIBO.Load(mIIList.Strings[i],nil);
           if (mIIBO.GetFieldValueAsFloat('Amount')-mIIBO.GetFieldValueAsFloat('PaidAmount'))>0 then begin
               if mIIBO.GetFieldValueAsString('Currency_ID.Code')='CZK' then mMena:='Kč' else mMena:=mIIBO.GetFieldValueAsString('Currency_ID.Code');
               mMailText:=NxSearchReplace(mMailText,'#CISLOFAKTURY#',mIIBO.DisplayName,[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#VARSYMBOL#',mIIBO.GetFieldValueAsString('VarSymbol'),[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#DATUMVYSTAVENI#',DateToStr(mIIBO.GetFieldValueAsDateTime('DocDate$Date')),[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#DATUMSPLATNOSTI#',DateToStr(mIIBO.GetFieldValueAsDateTime('DueDate$Date')),[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#CASTKA_MENA#',NxFormatNumeric('0.00,',mIIBO.GetFieldValueAsFloat('Amount'))+' '+mMena,[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#NEHRAZENACASTKA#',NxFormatNumeric('0.00,',mIIBO.GetFieldValueAsFloat('Amount')-mIIBO.GetFieldValueAsFloat('PaidAmount'))+' '+mMena,[srAll]);
               mIDList.Append(mIIBO.OID);
               mReplyTo:='';
               mFirmMail:=mIIBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
               if NxIsBlank(mFirmMail) then mFirmMail:='upobezemailu@odonto.cz';
               fname:=NxSearchReplace(mIIBO.DisplayName,'/','-',[srall])+'.pdf';
               CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO),mIDList,'S4STXJVRM3DL35J301C0CX3F40',mTextBO.GetFieldValueAsString('X_Form_ID'),rtoFile,pekPDF,NxGetTempDir,fName);
               mIIRow:=mIIBO.GetLoadedCollectionMonikerForFieldCode(miibo.GetFieldCode('Rows'));
               for j:=0 to mIIRow.Count-1 do begin

                 if NxIsEmptyOID(mDivision_ID) then mDivision_ID := mIIRow.BusinessObject[j].GetFieldValueAsString('Division_id');
                 if NxIsEmptyOID(mBusOrder_id) then mBusOrder_id:= mIIRow.BusinessObject[j].GetFieldValueAsString('BusOrder_ID');
                 if NxIsEmptyOID(mBusTransaction_ID) then mBusTransaction_ID:=mIIRow.BusinessObject[j].GetFieldValueAsString('BusTransaction_ID');
               end;
               SendInternalMail(OS, mFirmMail,'ol@odonto.cz','bogusova@odonto.cz',
                               mTextBO.GetFieldValueAsString('X_Subject')+' '+miibo.DisplayName,mMailText,
                               NxGetTempdir+'\'+fName,mIIBO.GetFieldValueAsString('Firm_ID'),mDivision_ID,mBusOrder_id, mReplyTo,'schaffer@odonto.cz','bogusova@odonto.cz', mBusTransaction_ID, mIIBO.OID,1);
               DeleteFile(NxGetTempdir+'\'+fName);
               LogInfoStr:=LogInfoStr+'Doklad '+Miibo.DisplayName+' '+ mIIBO.GetFieldValueAsString('Firm_ID.name')+' email pro upomínky '+mFirmMail+Chr(10)+Chr(13);
           end;
         mIIBO.free;
         mIDList.free;
      end;
      end;
  finally
   mIIList.Free;
  end;
  end;
  Success := True;
  //LogInfoStr := '';
end;

procedure GenMailServiceSW (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mServiceList:TStringList;
 mFirmMail,mDivisionMail, mDateString, mDateString1, mReplyTo, mReminderEmail, mMessage:String;
 mSQL:String;
 mSOBO, mTextBO, mROBO, mRORowBO, mUserXLink:TNxCustomBusinessObject;
 mRORows:TNxCustomBusinessMonikerCollection;
 mBusOrder_id, mDivision_ID, mReceivedOrder_ID, mZLV_ID, mSubject:String;
 i,j,k :Integer;
 fName, mText_ID:String;
 mIDList, mTextList:TStringList;
 mMailText, mMena, mFileName:string;
 mAmount:Extended;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
begin
  mTextList:=TStringList.Create;
  OS.SQLSelect('Select id from DefRollData where clsid=''DCHDUXZ0S3RO1DVWDVB0PD51U0'' and hidden=''N'' and X_Typ=4 ',mTextList);
  mMessage:='';
  mMessage:=mMessage+#13#10+'Počet textů '+IntToStr(mTextList.count);
  for k:=0 to mTextList.Count-1 do begin
   mTextBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
   mTextBO.Load(mTextList.Strings[k],nil);
   mDateString:=IntToStr(trunc(Now+mTextBO.GetFieldValueAsInteger('X_DayAfter')));   //Počet dní do konce
   mDateString1:=IntToStr(1+trunc(Now+mTextBO.GetFieldValueAsInteger('X_DayAfter')));
   mServiceList:=TStringList.Create;
   mSQL:='Select id from servicedobjects where X_OutOfOrder=''N'' and X_BasicSoftwareSC_ID is not null and (X_BasicSWValidTill$Date>=%s and X_BasicSWValidTill$Date<%s)';
   OS.SQLSelect(Format(mSQL, [mDateString, mDateSTring1]), mServiceList);
   if mServiceList.count>0 then begin
     for i:=0 to mServiceList.count-1 do begin
       mReceivedOrder_ID:='';
       mZLV_ID:='';
       mReplyTo:='baron@odonto.cz';
       mMailText:=mTextBO.GetFieldValueAsString('X_note');
       mSubject:=mTextBO.GetFieldValueAsString('X_Subject');
       mSOBO:=OS.CreateObject(Class_ServicedObject);
       mSOBO.load(mServiceList.Strings[i],nil);
       mROBO:=OS.CreateObject(Class_ReceivedOrder);
       mROBO.new;
       mROBO.Prefill;
       mROBO.SetFieldValueAsString('DocQueue_ID','CFT0000101');
       mROBO.SetFieldValueAsString('Firm_ID', mSOBO.GetFieldValueAsString('Firm_ID'));
       mRORows:=mROBO.GetLoadedCollectionMonikerForFieldCode(mROBO.GetFieldCode('Rows'));
       mRORowBO:=mRORows.AddNewObject;
       mRORowBO.prefill;
       mRORowBO.SetFieldValueAsInteger('RowType',3);
       mROROwbo.SetFieldValueAsString('Store_ID','6510000101');
       mRORowBO.SetFieldValueAsString('StoreCard_ID',mSOBO.GetFieldValueAsString('X_BasicSoftwareSC_ID'));
       mRORowBO.SetFieldValueAsFloat('Quantity',1);
       mRORowBO.SetFieldValueAsString('Division_ID','1000000102');
       if not(NxIsEmptyOID(mSOBO.GetFieldValueAsString('BusOrder_ID'))) then
        mRORowBO.SetFieldValueAsString('BusOrder_ID', mSOBO.GetFieldValueAsString('BusOrder_ID'));
       if not(NxIsEmptyOID(mSOBO.GetFieldValueAsString('BusTransaction_ID'))) then
        mRORowBO.SetFieldValueAsString('BusTransaction_ID', mSOBO.GetFieldValueAsString('BusTransaction_ID'));
       mAmount:=mRORowBO.GetFieldValueAsFloat('TAmount');
       if not(NxIsEmptyOID(mSOBO.GetFieldValueAsString('X_BasicSoftwareSC_ID'))) then begin
         mRORowBO:=mRORows.AddNewObject;
         mRORowBO.prefill;
         mRORowBO.SetFieldValueAsInteger('RowType',3);
         mROROwbo.SetFieldValueAsString('Store_ID','6510000101');
         mRORowBO.SetFieldValueAsString('StoreCard_ID',mSOBO.GetFieldValueAsString('X_AdditionalSoftwareSC_ID'));
         mRORowBO.SetFieldValueAsFloat('Quantity',1);
         mRORowBO.SetFieldValueAsString('Division_ID','1000000102');
         if not(NxIsEmptyOID(mSOBO.GetFieldValueAsString('BusOrder_ID'))) then
          mRORowBO.SetFieldValueAsString('BusOrder_ID', mSOBO.GetFieldValueAsString('BusOrder_ID'));
         if not(NxIsEmptyOID(mSOBO.GetFieldValueAsString('BusTransaction_ID'))) then
          mRORowBO.SetFieldValueAsString('BusTransaction_ID', mSOBO.GetFieldValueAsString('BusTransaction_ID'));
       end;
       mROBO.save;
       mReceivedOrder_ID:=mROBO.OID;
        mInputParams := TNxParameters.Create;
        mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
        mParam.AsString := 'BFT0000101';
        mImportMan := NxCreateDocumentImportManager(OS, Class_ReceivedOrder, Class_IssuedDepositInvoice);
        mImportMan.LoadParams(mInputParams);
        mImportMan.AddInputDocument(mReceivedOrder_ID);
        mImportMan.Execute;
        mImportMan.OutputDocument.SetFieldValueAsString('ReceivedOrder_ID', mReceivedOrder_ID);
        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','BFT0000101');
        mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mrobo.GetFieldValueAsString('Firm_ID'));
        mImportMan.OutputDocument.SetFieldValueAsString('PaymentType_ID',mrobo.GetFieldValueAsString('PaymentType_ID'));
        mImportMan.OutputDocument.SetFieldValueAsString('Currency_ID',mrobo.GetFieldValueAsString('Currency_ID'));
        mImportMan.OutputDocument.SetFieldValueAsString('BankAccount_ID',mrobo.GetFieldValueAsString('BankAccount_ID'));
        mImportMan.OutputDocument.SetFieldValueAsFloat('U_BasicSWAmount',mAmount);
        mImportMan.OutputDocument.save;
        mZLV_ID:=mImportMan.OutputDocument.OID;
        mIDList:=TStringList.Create;
        mIDList.Add(mZLV_ID);
        mFileName:=NxSearchReplace(mImportMan.OutputDocument.DisplayName,'/','-',[srAll])+'.pdf';
        mImportMan.free;
       mrobo.free;


       if not(NxIsEmptyOID(mReceivedOrder_ID)) then begin
          mUserXLink := OS.CreateObject(Class_UserXLink);
          mUserXLink.New;
          mUserXLink.Prefill;
          mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ReceivedOrder);
          mUserXLink.SetFieldValueAsString('Source_ID', mReceivedOrder_ID);
          mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_ServicedObject);
          mUserXLink.SetFieldValueAsString('Destination_ID', msobo.OID);
          mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
          mUserXLink.SetFieldValueAsString('Description','Objednávka SW z data '+DateToStr(Date));
          mUserXLink.Save;
          mUserXLink.free;
       end;
       mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
       mDivision_ID:='1000000102';
       if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
       try
       CFxReportManager.PrintByIDs(NxCreateContext(OS),mIDList,GetDynSource(OS,'5YX1000101'),'5YX1000101',rtoFile,pekPDF,NxGetTempDir,mFileName);
       SendInternalMail(OS, mFirmMail,'','',  //'servis@odonto.cz','menousek@odonto.cz',
                       mTextBO.GetFieldValueAsString('X_Subject')+' '+mSOBO.DisplayName,mMailText,
                       NxGetTempDir+'\'+mFileName,mSOBO.GetFieldValueAsString('Firm_ID'),mDivision_ID,mSOBO.GetFieldValueAsString('BusOrder_ID'),
                       mReplyTo,'','', mSOBO.GetFieldValueAsString('BusTransaction_ID'),mSOBO.oid,2);
       DeleteFile(NxGetTempdir+'\'+mFileName);
       mIDList.free;
       except

       end;
       msobo.free;

     end;
   end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage+nxCrLf+mReceivedOrder_ID+'    '+NxFloatToIBStr(mAmount);
end;

procedure GenMailService1 (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);

var
 mServiceList:TStringList;
 mFirmMail,mDivisionMail, mDateString, mDateString1, mReplyTo, mReminderEmail, mMessage:String;
 mSQL:String;
 mSOBO, mTextBO:TNxCustomBusinessObject;
 mIIRow:TNxCustomBusinessMonikerCollection;
 mBusOrder_id, mDivision_ID:String;
 i,j,k :Integer;
 fName, mText_ID:String;
 mIDList, mTextList:TStringList;
 mMailText, mMena:string;
begin
  mTextList:=TStringList.Create;
  OS.SQLSelect('Select id from DefRollData where clsid=''DCHDUXZ0S3RO1DVWDVB0PD51U0'' and hidden=''N'' and X_Typ=1 ',mTextList);
  mMessage:='';
  mMessage:=mMessage+#13#10+'Počet textů '+IntToStr(mTextList.count);
  for k:=0 to mTextList.Count-1 do begin
  mTextBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
  mTextBO.Load(mTextList.Strings[k],nil);
  mDateString:=IntToStr(trunc(Now+mTextBO.GetFieldValueAsInteger('X_DayAfter')));   //Počet dní po splatnosti
  mDateString1:=IntToStr(1+trunc(Now+mTextBO.GetFieldValueAsInteger('X_DayAfter')));
  mServiceList:=TStringList.Create;
  try

      mSQL:='Select id from servicedobjects where X_OutOfOrder=''N'' and X_Email1Text_ID=''%s'' and Nextcontactdate1$date>=%s and Nextcontactdate1$date<%s AND X_DateFromMassMail=0';
      OS.SQLSelect(Format(mSQL, [mtextbo.oid,mDateString, mDateSTring1]), mServiceList);
      mMessage:=mMessage+#13#10+Format(mSQL, [mtextbo.oid,mDateString, mDateSTring1]);
      if mServiceList.Count>0 then begin
      for i:=0 to mServiceList.count-1 do begin
         mDivision_ID:='';
         mDivisionMail:='';
         mBusOrder_id:='';
         mReminderEmail:='Prázdný';
         mSOBO:= OS.CreateObject(Class_ServicedObject);
         mMailText:=mTextBO.GetFieldValueAsString('X_note');
         mSOBO.Load(mServiceList.Strings[i],nil);
               mMailText:=NxSearchReplace(mMailText,'#NAZEV#',mSOBO.DisplayName,[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#DATUM1#',DateToStr(mSOBO.GetFieldValueAsDateTime('Nextcontactdate1$date')),[srAll]);
               mReplyTo:='';
               mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
               mDivision_ID:='1000000102';
               if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
               try
               SendInternalMail(OS, mFirmMail,'servis@odonto.cz','menousek@odonto.cz',
                               mTextBO.GetFieldValueAsString('X_Subject')+' '+mSOBO.DisplayName,mMailText,
                               '',mSOBO.GetFieldValueAsString('Firm_ID'),mDivision_ID,mSOBO.GetFieldValueAsString('BusOrder_ID'), mReplyTo,'schaffer@odonto.cz','menousek@odonto.cz', mSOBO.GetFieldValueAsString('BusTransaction_ID'),mSOBO.oid,2);
               except
                 mMessage:=mMessage+#13#10+ExceptionMessage;
               end;
               mMessage:=mMessage+#13#10+'Doklad '+mSOBO.DisplayName+' email pro upomínky '+mFirmMail+Chr(10)+Chr(13);

         mSOBO.free;
      end;
      end;
  finally
   mServiceList.Free;
  end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure GenMailService2 (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);

var
 mServiceList:TStringList;
 mFirmMail,mDivisionMail, mDateString, mDateString1, mReplyTo, mReminderEmail:String;
 mSQL:String;
 mSOBO, mTextBO:TNxCustomBusinessObject;
 mIIRow:TNxCustomBusinessMonikerCollection;
 mBusOrder_id, mDivision_ID:String;
 i,j,k :Integer;
 fName, mText_ID:String;
 mIDList, mTextList:TStringList;
 mMailText, mMena, mMessage:string;
begin
  mTextList:=TStringList.Create;
  OS.SQLSelect('Select id from DefRollData where clsid=''DCHDUXZ0S3RO1DVWDVB0PD51U0'' and hidden=''N'' and X_Typ=1 ',mTextList);
  mMessage:='';
  mMessage:=mMessage+#13#10+'Počet textů '+IntToStr(mTextList.count);
  for k:=0 to mTextList.Count-1 do begin

  mTextBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
  mTextBO.Load(mTextList.Strings[k],nil);
  mDateString:=IntToStr(trunc(Now+mTextBO.GetFieldValueAsInteger('X_DayAfter')));   //Počet dní po splatnosti
  mDateString1:=IntToStr(1+trunc(Now+mTextBO.GetFieldValueAsInteger('X_DayAfter')));
  mServiceList:=TStringList.Create;
  try

      mSQL:='Select id from servicedobjects where X_OutOfOrder=''N'' and X_Email2Text_ID=''%s'' and Nextcontactdate2$date>=%s and Nextcontactdate2$date<%s AND X_DateFromMassMail=0';
      OS.SQLSelect(Format(mSQL, [mtextbo.oid,mDateString,mDateString1]), mServiceList);
      if mServiceList.Count>0 then begin
      for i:=0 to mServiceList.count-1 do begin
         mDivision_ID:='';
         mDivisionMail:='';
         mBusOrder_id:='';
         mReminderEmail:='Prázdný';
         mSOBO:= OS.CreateObject(Class_ServicedObject);
         mMailText:=mTextBO.GetFieldValueAsString('X_note');
         mSOBO.Load(mServiceList.Strings[i],nil);
               mMailText:=NxSearchReplace(mMailText,'#NAZEV#',mSOBO.DisplayName,[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#DATUM2#',DateToStr(mSOBO.GetFieldValueAsDateTime('Nextcontactdate2$date')),[srAll]);
               mReplyTo:='';
               mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
               mDivision_ID:='1000000102';
               if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
               try
               SendInternalMail(OS, mFirmMail,'servis@odonto.cz','',
                               mTextBO.GetFieldValueAsString('X_Subject')+' '+mSOBO.DisplayName,mMailText,
                               '',mSOBO.GetFieldValueAsString('Firm_ID'),mDivision_ID,mSOBO.GetFieldValueAsString('BusOrder_ID'), mReplyTo,'schaffer@odonto.cz','menousek@odonto.cz', mSOBO.GetFieldValueAsString('BusTransaction_ID'),mSOBO.OID,2);
               except
                 mMessage:=mMessage+#13#10+ExceptionMessage;
               end;
               mMessage:=mMessage+#13#10+'Doklad '+mSOBO.DisplayName+' email pro upomínky '+mFirmMail+Chr(10)+Chr(13);

         mSOBO.free;
      end;
      end;
  finally
   mServiceList.Free;
  end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;


procedure GenMailService3(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mServiceList:TStringList;
  mFirmMail,mDivisionMail, mDateString,mDateSTring1, mReplyTo, mReminderEmail:String;
  mSQL:String;
  mSOBO, mTextBO:TNxCustomBusinessObject;
  mIIRow:TNxCustomBusinessMonikerCollection;
  mBusOrder_id, mDivision_ID:String;
  i,j,k :Integer;
  fName, mText_ID:String;
  mIDList, mTextList:TStringList;
  mMailText, mMena:string;
begin
  mTextList:= TStringList.Create;
  OS.SQLSelect('SELECT ID FROM DefRollData WHERE CLSID=''DCHDUXZ0S3RO1DVWDVB0PD51U0'' AND Hidden= ''N'' AND X_Typ= 1 ',mTextList);
  for k:= 0 to mTextList.Count-1 do begin
    mTextBO:= OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0'); //texty emailů
    mTextBO.Load(mTextList.Strings[k],nil);
    mDateString:= IntToStr(Trunc(Now + mTextBO.GetFieldValueAsInteger('X_DayAfter')));   //Počet dní před servisem
    mDateString1:= IntToStr(1+Trunc(Now + mTextBO.GetFieldValueAsInteger('X_DayAfter')));
    mServiceList:=TStringList.Create;
    try
      OS.SQLSelect('SELECT ID FROM ServicedObjects WHERE X_OutOfOrder=''N'' and X_Email3Text_ID=' +QuotedStr(mTextBO.OID)+' AND X_DateFromMassMail=0 AND X_NextContactDate3$DATE= '+mDateString, mServiceList);
      for i:=0 to mServiceList.count -1 do begin
        mDivision_ID:= '';
        mDivisionMail:= '';
        mBusOrder_id:= '';
        mReminderEmail:= 'Prázdný';
        mMailText:=mTextBO.GetFieldValueAsString('X_note');
        mSOBO:= OS.CreateObject(Class_ServicedObject);
        try
          mSOBO.Load(mServiceList.Strings[i], nil);
          mMailText:=NxSearchReplace(mMailText, '#NAZEV#', mSOBO.DisplayName, [srAll]);
          mMailText:=NxSearchReplace(mMailText, '#DATUM3#', DateToStr(mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE')), [srAll]);
          mReplyTo:='';
          mFirmMail:= mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
          mDivision_ID:='1000000102';
          if NxIsBlank(mFirmMail) then mFirmMail:= 'servbezemailu@odonto.cz';
          SendInternalMail(
            OS, mFirmMail,'servis@odonto.cz','',
            mTextBO.GetFieldValueAsString('X_Subject')+' '+mSOBO.DisplayName,mMailText, '',
            mSOBO.GetFieldValueAsString('Firm_ID'), mDivision_ID, mSOBO.GetFieldValueAsString('BusOrder_ID'),
            mReplyTo, 'schaffer@odonto.cz', 'menousek@odonto.cz', mSOBO.GetFieldValueAsString('BusTransaction_ID'),
            mSOBO.OID, 2);
          LogInfoStr:=LogInfoStr + 'Doklad ' + mSOBO.DisplayName + ' email pro upomínky ' + mFirmMail+Chr(10)+Chr(13);
        finally
          mSOBO.free;
        end;
      end;
    finally
      mServiceList.Free;
    end;
  end;
  Success := True;
  //LogInfoStr := '';
end;

{Email výzva k blížící se BTK
		Pondělí každé 2 týdny na dispečerku chodí seznam plánovaných BTK
		a nově na zákazníka souhrnný email
			i.	1. den v měsíci / kontrola k datu 1 BTK hromadný / , 2, 3,  plánovaný servis za
			ii.	15. den v měsící
			iii.	4 nové těla emailu na hromadné texty pro
				1.	Servisovaný Předmět splňuje Datum 1) a typ tisku
					a.	Kompresor
					b.	Kompresor a sací agregát
					c.	Sací agregát
					d.	Stomatologická souprava
					e.	Sací jednotka s odlučovačem
					Pak text Emailu: BTK Hromadné

				2.	Servisovaný předmět splňuje Datum 1) a tisku NENÍ a, b, c, d, e
					Pak text Emailu BTK s Údržbou HROMADNÉ

				3.	Splňuje datum 2) a typ tisku:
					a.	Kompresor
					b.	Kompresor a sací agregát
					c.	Sací agregát
					d.	Stomatologická souprava
					e.	Sací jednotka s odlučovačem
					Pak text Emailu: Servisní údržba HROMADNÁ

				4.	Splňuje datum 3)
					Pak text emailu: Elektrická revize HROMADNÁ
}
procedure GenMailServiceMassBTK(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList,mLogs, mServicedObjectsList, mBodyList, mTempList, mTempList2:TStringList;
 mCorrectDate:Boolean;
 mStartDate, mEndDate:Extended;
 i, j, mOffSet, mIndex, mLen:Integer;
 mMessage, mTableRows, mRowString, mBody:string;
 mSQLFirm, mSQLServicedObjects, mFirmMail, mReplyTo:String;
 mSOBO, mTextBO:TNxCustomBusinessObject;
 mDivision_ID, mFirm_ID, mBusOrder_ID, mBusTransaction_ID:string;
begin
  mRowString:='<tr><td style="font-family:Arial, Helvetica, sans-serif; font-size: 14px; color: #37373e; border:1px solid #dce2e6; padding:7px 7px;"><span style="font-size:16px;color:#0bbec4;"><strong>#NAZEV#</strong></span></td>'+
              '<td style="font-family: Arial, Helvetica, sans-serif; font-size: 14px; color: rgb(55, 55, 62); border: 1px solid rgb(220, 226, 230); padding: 7px; width: 30%; text-align: right;"><span style="font-size:16px;color:#0bbec4;"><strong>#DATUM1#</strong></span></td></tr>';
  mCorrectDate:=false;
  mLogs:=TStringList.Create;
  mLogs.Add('jsem ve dni '+IntToStr(DayOfTheMonth(date))+', v dalším kroku posoudíme, jestli je to první den měsíce');
  mOffSet:=2;
  if DayOfTheMonth(date)=1 then mCorrectDate:=True;
  if mCorrectDate then begin
     mStartDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet);
     mEndDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet+1);
     mFirmList:=TStringList.Create;
     mLogs.Add('jsem ve správném dni, start '+DateToStr(mStartDate)+' konec '+DateToStr(mEndDate));
     mSQLFirm:='SELECT a.payerfirm_id FROM ServicedObjects A WHERE ((A.NextContactDate1$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
               ' AND (A.Hidden = ''N'') and (A.X_OutOfOrder=''N'') AND (A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'')) group by a.payerfirm_id having count(a.payerfirm_id)>1 ';
     mLogs.Add(mSQLFirm);
     OS.SQLSelect(mSQLFirm,mFirmList);
     if mFirmList.Count>0 then begin
       mLogs.Add('Zjištěný počet firem: '+IntToStr(mFirmList.Count));
       for i:=0 to mFirmList.Count-1 do begin
         mSQLServicedObjects:='SELECT a.id FROM ServicedObjects A WHERE ((A.NextContactDate1$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
                              ' AND (A.Hidden = ''N'' ) and (A.X_OutOfOrder=''N'') AND (A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'')) and a.PayerFirm_ID='+QuotedStr(mFirmList.Strings[i])+' order by a.Name';
         mLogs.Add(mSQLServicedObjects);
         mServicedObjectsList:=TStringList.Create;
         mServicedObjectsList.Clear;
         OS.SQLSelect(mSQLServicedObjects,mServicedObjectsList);
         if mServicedObjectsList.Count>0 then begin
           mLogs.add('Zjištěný počet předmětů :'+IntToStr(mServicedObjectsList.Count));
           mTableRows:='';
           mFirm_ID:='';
           mFirmMail:='';
           mBusOrder_ID:='';
           mReplyTo:='';
           mBusTransaction_ID:='';
           for j:=0 to mServicedObjectsList.count-1 do begin
              mSOBO:=OS.CreateObject(Class_ServicedObject);
              mSOBO.load(mServicedObjectsList.Strings[j],nil);
              mLogs.add(mSOBO.GetFieldValueAsString('PayerFirm_ID.Name')+#9#9+mSOBO.GetFieldValueAsString('Name')+#9#9+DateToStr(mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')));
              mTableRows:=mTableRows+NxSearchReplace(NxSearchReplace(mRowString,'#NAZEV#',mSOBO.GetFieldValueAsString('Name'),[srAll]),'#DATUM1#',DateToStr(mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')),[srAll]);
              mSOBO.SetFieldValueAsDateTime('X_DateFromMassMail',Date);
              if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=mSOBO.GetFieldValueAsString('Firm_ID');
              if NxIsBlank(mFirmMail) then mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
              if NxIsEmptyOID(mBusOrder_ID) then mBusOrder_ID:=mSOBO.GetFieldValueAsString('BusOrder_ID');
              if NxIsEmptyOID(mBusTransaction_ID) then mBusTransaction_ID:=mSOBO.GetFieldValueAsString('BusTransaction_ID');
              mSOBO.save;
              mSOBO.free;
           end;
           mTextBO:=OS.CreateObject(Class_BO_MailText);
           mTextBO.Load('4EC4000101',nil);
           mBody:=mTextBO.GetFieldValueAsString('X_note');
           mLen:=Length(mBody);
           mDivision_ID:='1000000102';
           mIndex:=NxSearch(mBody,'#a#',[srAll],0);
           mLogs.Add('délka těla: '+inttostr(mLen));
           mBodyList:=TStringList.Create;
           mBodylist.Clear;
           {mTempList:=TStringList.create;
           mTempList2:=TStringList.create;
           mTempList.Add(Copy(mBody,0,mIndex-30));
           mTempList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.txt');
           mTempList2.Add(Copy(mBody,mIndex+70, mLen+20));
           mTempList2.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'2.txt');}
           mBody:=Copy(mBody,0,mIndex-30)+mTableRows+Copy(mBody,mIndex+70, mLen+20);
           //mBodyList.Add(mBody);
           //mBodyList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.html');
           if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
           SendInternalMail(OS, mFirmMail,'servis@odonto.cz','schaffer@odonto.cz',
                               mTextBO.GetFieldValueAsString('X_Subject'),mBody,
                               '',mFirm_ID,mDivision_ID,mBusOrder_ID, mReplyTo,'','', mBusTransaction_ID,'',2, mServicedObjectsList);
         end;
       end;
     end;
  end;
  for i:=0 to mLogs.Count-1 do mMessage:=mMessage+#13#10+mLogs.Strings[i];
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure GenMailServiceMassBTKWithService(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList,mLogs, mServicedObjectsList, mBodyList, mTempList, mTempList2:TStringList;
 mCorrectDate:Boolean;
 mStartDate, mEndDate:Extended;
 i, j, mOffSet, mIndex, mLen:Integer;
 mMessage, mTableRows, mRowString, mBody:string;
 mSQLFirm, mSQLServicedObjects, mFirmMail, mReplyTo:String;
 mSOBO, mTextBO:TNxCustomBusinessObject;
 mDivision_ID, mFirm_ID, mBusOrder_ID, mBusTransaction_ID:string;
begin
  mRowString:='<tr><td style="font-family:Arial, Helvetica, sans-serif; font-size: 14px; color: #37373e; border:1px solid #dce2e6; padding:7px 7px;"><span style="font-size:16px;color:#0bbec4;"><strong>#NAZEV#</strong></span></td>'+
              '<td style="font-family: Arial, Helvetica, sans-serif; font-size: 14px; color: rgb(55, 55, 62); border: 1px solid rgb(220, 226, 230); padding: 7px; width: 30%; text-align: right;"><span style="font-size:16px;color:#0bbec4;"><strong>#DATUM1#</strong></span></td></tr>';
  mCorrectDate:=false;
  mLogs:=TStringList.Create;
  mLogs.Add('jsem ve dni '+IntToStr(DayOfTheMonth(date))+', v dalším kroku posoudíme, jestli je to první den měsíce');
  mOffSet:=2;
  if DayOfTheMonth(date)=1 then mCorrectDate:=True;
  if mCorrectDate then begin
     mStartDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet);
     mEndDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet+1);
     mFirmList:=TStringList.Create;
     mLogs.Add('jsem ve správném dni, start '+DateToStr(mStartDate)+' konec '+DateToStr(mEndDate));
     mSQLFirm:='SELECT a.payerfirm_id FROM ServicedObjects A WHERE ((A.NextContactDate1$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
               ' AND (A.Hidden = ''N'') and (A.X_OutOfOrder=''N'') AND not(A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'')) group by a.payerfirm_id having count(a.payerfirm_id)>1 ';
     mLogs.Add(mSQLFirm);
     OS.SQLSelect(mSQLFirm,mFirmList);
     if mFirmList.Count>0 then begin
       mLogs.Add('Zjištěný počet firem: '+IntToStr(mFirmList.Count));
       for i:=0 to mFirmList.Count-1 do begin
         mSQLServicedObjects:='SELECT a.id FROM ServicedObjects A WHERE ((A.NextContactDate1$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
                              ' AND (A.Hidden = ''N'' ) and (A.X_OutOfOrder=''N'') AND not(A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'')) and a.PayerFirm_ID='+QuotedStr(mFirmList.Strings[i])+' order by a.Name';
         mLogs.Add(mSQLServicedObjects);
         mServicedObjectsList:=TStringList.Create;
         mServicedObjectsList.Clear;
         OS.SQLSelect(mSQLServicedObjects,mServicedObjectsList);
         if mServicedObjectsList.Count>0 then begin
           mLogs.add('Zjištěný počet předmětů :'+IntToStr(mServicedObjectsList.Count));
           mTableRows:='';
           mFirm_ID:='';
           mFirmMail:='';
           mBusOrder_ID:='';
           mReplyTo:='';
           mBusTransaction_ID:='';
           for j:=0 to mServicedObjectsList.count-1 do begin
              mSOBO:=OS.CreateObject(Class_ServicedObject);
              mSOBO.load(mServicedObjectsList.Strings[j],nil);
              mLogs.add(mSOBO.GetFieldValueAsString('PayerFirm_ID.Name')+#9#9+mSOBO.GetFieldValueAsString('Name')+#9#9+DateToStr(mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')));
              mTableRows:=mTableRows+NxSearchReplace(NxSearchReplace(mRowString,'#NAZEV#',mSOBO.GetFieldValueAsString('Name'),[srAll]),'#DATUM1#',DateToStr(mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')),[srAll]);
              mSOBO.SetFieldValueAsDateTime('X_DateFromMassMail',Date);
              if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=mSOBO.GetFieldValueAsString('Firm_ID');
              if NxIsBlank(mFirmMail) then mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
              if NxIsEmptyOID(mBusOrder_ID) then mBusOrder_ID:=mSOBO.GetFieldValueAsString('BusOrder_ID');
              if NxIsEmptyOID(mBusTransaction_ID) then mBusTransaction_ID:=mSOBO.GetFieldValueAsString('BusTransaction_ID');
              mSOBO.save;
              mSOBO.free;
           end;
           mTextBO:=OS.CreateObject(Class_BO_MailText);
           mTextBO.Load('5EC4000101',nil);
           mBody:=mTextBO.GetFieldValueAsString('X_note');
           mLen:=Length(mBody);
           mDivision_ID:='1000000102';
           mIndex:=NxSearch(mBody,'#a#',[srAll],0);
           mLogs.Add('délka těla: '+inttostr(mLen));
           mBodyList:=TStringList.Create;
           {mBodylist.Clear;
           mTempList:=TStringList.create;
           mTempList2:=TStringList.create;
           mTempList.Add(Copy(mBody,0,mIndex-30));
           mTempList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.txt');
           mTempList2.Add(Copy(mBody,mIndex+70, mLen+20));
           mTempList2.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'2.txt');  }
           mBody:=Copy(mBody,0,mIndex-30)+mTableRows+Copy(mBody,mIndex+70, mLen+20);
           //mBodyList.Add(mBody);
           //mBodyList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.html');}
           if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
           SendInternalMail(OS, mFirmMail,'servis@odonto.cz','schaffer@odonto.cz',
                               mTextBO.GetFieldValueAsString('X_Subject'),mBody,
                               '',mFirm_ID,mDivision_ID,mBusOrder_ID, mReplyTo,'','', mBusTransaction_ID,'',2, mServicedObjectsList);
         end;
       end;
     end;
  end;
  for i:=0 to mLogs.Count-1 do mMessage:=mMessage+#13#10+mLogs.Strings[i];
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure GenMailServiceMassService(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList,mLogs, mServicedObjectsList, mBodyList, mTempList, mTempList2:TStringList;
 mCorrectDate:Boolean;
 mStartDate, mEndDate:Extended;
 i, j, mOffSet, mIndex, mLen:Integer;
 mMessage, mTableRows, mRowString, mBody:string;
 mSQLFirm, mSQLServicedObjects, mFirmMail, mReplyTo:String;
 mSOBO, mTextBO:TNxCustomBusinessObject;
 mDivision_ID, mFirm_ID, mBusOrder_ID, mBusTransaction_ID:string;
begin
  mRowString:='<tr><td style="font-family:Arial, Helvetica, sans-serif; font-size: 14px; color: #37373e; border:1px solid #dce2e6; padding:7px 7px;"><span style="font-size:16px;color:#0bbec4;"><strong>#NAZEV#</strong></span></td>'+
              '<td style="font-family: Arial, Helvetica, sans-serif; font-size: 14px; color: rgb(55, 55, 62); border: 1px solid rgb(220, 226, 230); padding: 7px; width: 30%; text-align: right;"><span style="font-size:16px;color:#0bbec4;"><strong>#DATUM2#</strong></span></td></tr>';
  mCorrectDate:=false;
  mLogs:=TStringList.Create;
  mLogs.Add('jsem ve dni '+IntToStr(DayOfTheMonth(date))+', v dalším kroku posoudíme, jestli je to první den měsíce');
  mOffSet:=2;
  if DayOfTheMonth(date)=1 then mCorrectDate:=True;
  if mCorrectDate then begin
     mStartDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet);
     mEndDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet+1);
     mFirmList:=TStringList.Create;
     mLogs.Add('jsem ve správném dni, start '+DateToStr(mStartDate)+' konec '+DateToStr(mEndDate));
     mSQLFirm:='SELECT a.payerfirm_id FROM ServicedObjects A WHERE ((A.NextContactDate2$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate2$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
               ' AND (A.Hidden = ''N'') and (A.X_OutOfOrder=''N'') AND (A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'')) group by a.payerfirm_id having count(a.payerfirm_id)>1 ';
     mLogs.Add(mSQLFirm);
     OS.SQLSelect(mSQLFirm,mFirmList);
     if mFirmList.Count>0 then begin
       mLogs.Add('Zjištěný počet firem: '+IntToStr(mFirmList.Count));
       for i:=0 to mFirmList.Count-1 do begin
         mSQLServicedObjects:='SELECT a.id FROM ServicedObjects A WHERE ((A.NextContactDate2$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate2$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
                              ' AND (A.Hidden = ''N'' ) and (A.X_OutOfOrder=''N'') AND (A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'')) and a.PayerFirm_ID='+QuotedStr(mFirmList.Strings[i])+' order by a.Name';
         mLogs.Add(mSQLServicedObjects);
         mServicedObjectsList:=TStringList.Create;
         mServicedObjectsList.Clear;
         OS.SQLSelect(mSQLServicedObjects,mServicedObjectsList);
         if mServicedObjectsList.Count>0 then begin
           mLogs.add('Zjištěný počet předmětů :'+IntToStr(mServicedObjectsList.Count));
           mTableRows:='';
           mFirm_ID:='';
           mFirmMail:='';
           mBusOrder_ID:='';
           mReplyTo:='';
           mBusTransaction_ID:='';
           for j:=0 to mServicedObjectsList.count-1 do begin
              mSOBO:=OS.CreateObject(Class_ServicedObject);
              mSOBO.load(mServicedObjectsList.Strings[j],nil);
              mLogs.add(mSOBO.GetFieldValueAsString('PayerFirm_ID.Name')+#9#9+mSOBO.GetFieldValueAsString('Name')+#9#9+DateToStr(mSOBO.GetFieldValueAsDateTime('NextContactDate2$DATE')));
              mTableRows:=mTableRows+NxSearchReplace(NxSearchReplace(mRowString,'#NAZEV#',mSOBO.GetFieldValueAsString('Name'),[srAll]),'#DATUM2#',DateToStr(mSOBO.GetFieldValueAsDateTime('NextContactDate2$DATE')),[srAll]);
              mSOBO.SetFieldValueAsDateTime('X_DateFromMassMail',Date);
              if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=mSOBO.GetFieldValueAsString('Firm_ID');
              if NxIsBlank(mFirmMail) then mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
              if NxIsEmptyOID(mBusOrder_ID) then mBusOrder_ID:=mSOBO.GetFieldValueAsString('BusOrder_ID');
              if NxIsEmptyOID(mBusTransaction_ID) then mBusTransaction_ID:=mSOBO.GetFieldValueAsString('BusTransaction_ID');
              mSOBO.save;
              mSOBO.free;
           end;
           mTextBO:=OS.CreateObject(Class_BO_MailText);
           mTextBO.Load('7EC4000101',nil);
           mBody:=mTextBO.GetFieldValueAsString('X_note');
           mLen:=Length(mBody);
           mDivision_ID:='1000000102';
           mIndex:=NxSearch(mBody,'#a#',[srAll],0);
           mLogs.Add('délka těla: '+inttostr(mLen));
           {mBodyList:=TStringList.Create;
           mBodylist.Clear;
           mTempList:=TStringList.create;
           mTempList2:=TStringList.create;
           mTempList.Add(Copy(mBody,0,mIndex-30));
           mTempList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.txt');
           mTempList2.Add(Copy(mBody,mIndex+70, mLen+20));
           mTempList2.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'2.txt');}
           mBody:=Copy(mBody,0,mIndex-30)+mTableRows+Copy(mBody,mIndex+70, mLen+20);
           {mBodyList.Add(mBody);
           mBodyList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.html');}
           if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
           SendInternalMail(OS, mFirmMail,'servis@odonto.cz','schaffer@odonto.cz',
                               mTextBO.GetFieldValueAsString('X_Subject'),mBody,
                               '',mFirm_ID,mDivision_ID,mBusOrder_ID, mReplyTo,'','', mBusTransaction_ID,'',2, mServicedObjectsList);
         end;
       end;
     end;
  end;
  for i:=0 to mLogs.Count-1 do mMessage:=mMessage+#13#10+mLogs.Strings[i];
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure GenMailServiceMassElectro(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList,mLogs, mServicedObjectsList, mBodyList, mTempList, mTempList2:TStringList;
 mCorrectDate:Boolean;
 mStartDate, mEndDate:Extended;
 i, j, mOffSet, mIndex, mLen:Integer;
 mMessage, mTableRows, mRowString, mBody:string;
 mSQLFirm, mSQLServicedObjects, mFirmMail, mReplyTo:String;
 mSOBO, mTextBO:TNxCustomBusinessObject;
 mDivision_ID, mFirm_ID, mBusOrder_ID, mBusTransaction_ID:string;
begin
  mRowString:='<tr><td style="font-family:Arial, Helvetica, sans-serif; font-size: 14px; color: #37373e; border:1px solid #dce2e6; padding:7px 7px;"><span style="font-size:16px;color:#0bbec4;"><strong>#NAZEV#</strong></span></td>'+
              '<td style="font-family: Arial, Helvetica, sans-serif; font-size: 14px; color: rgb(55, 55, 62); border: 1px solid rgb(220, 226, 230); padding: 7px; width: 30%; text-align: right;"><span style="font-size:16px;color:#0bbec4;"><strong>#DATUM3#</strong></span></td></tr>';
  mCorrectDate:=false;
  mLogs:=TStringList.Create;
  mLogs.Add('jsem ve dni '+IntToStr(DayOfTheMonth(date))+', v dalším kroku posoudíme, jestli je to první den měsíce');
  mOffSet:=2;
  if DayOfTheMonth(date)=1 then mCorrectDate:=True;
  if mCorrectDate then begin
     mStartDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet);
     mEndDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet+1);
     mFirmList:=TStringList.Create;
     mLogs.Add('jsem ve správném dni, start '+DateToStr(mStartDate)+' konec '+DateToStr(mEndDate));
     mSQLFirm:='SELECT a.payerfirm_id FROM ServicedObjects A WHERE ((A.X_NextContactDate3$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.X_NextContactDate3$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
               ' AND (A.Hidden = ''N'') and (A.X_OutOfOrder=''N'') group by a.payerfirm_id having count(a.payerfirm_id)>1 ';
     mLogs.Add(mSQLFirm);
     OS.SQLSelect(mSQLFirm,mFirmList);
     if mFirmList.Count>0 then begin
       mLogs.Add('Zjištěný počet firem: '+IntToStr(mFirmList.Count));
       for i:=0 to mFirmList.Count-1 do begin
         mSQLServicedObjects:='SELECT a.id FROM ServicedObjects A WHERE ((A.X_NextContactDate3$DATE >='+NxFloatToIBStr(mStartDate)+') and (A.X_NextContactDate3$DATE <'+NxFloatToIBStr(mEndDate)+')) '+
                              ' AND (A.Hidden = ''N'' ) and (A.X_OutOfOrder=''N'') and a.PayerFirm_ID='+QuotedStr(mFirmList.Strings[i])+' order by a.Name';
         mLogs.Add(mSQLServicedObjects);
         mServicedObjectsList:=TStringList.Create;
         mServicedObjectsList.Clear;
         OS.SQLSelect(mSQLServicedObjects,mServicedObjectsList);
         if mServicedObjectsList.Count>0 then begin
           mLogs.add('Zjištěný počet předmětů :'+IntToStr(mServicedObjectsList.Count));
           mTableRows:='';
           mFirm_ID:='';
           mFirmMail:='';
           mBusOrder_ID:='';
           mReplyTo:='';
           mBusTransaction_ID:='';
           for j:=0 to mServicedObjectsList.count-1 do begin
              mSOBO:=OS.CreateObject(Class_ServicedObject);
              mSOBO.load(mServicedObjectsList.Strings[j],nil);
              mLogs.add(mSOBO.GetFieldValueAsString('PayerFirm_ID.Name')+#9#9+mSOBO.GetFieldValueAsString('Name')+#9#9+DateToStr(mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE')));
              mTableRows:=mTableRows+NxSearchReplace(NxSearchReplace(mRowString,'#NAZEV#',mSOBO.GetFieldValueAsString('Name'),[srAll]),'#DATUM3#',DateToStr(mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE')),[srAll]);
              mSOBO.SetFieldValueAsDateTime('X_DateFromMassMail',Date);
              if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=mSOBO.GetFieldValueAsString('Firm_ID');
              if NxIsBlank(mFirmMail) then mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
              if NxIsEmptyOID(mBusOrder_ID) then mBusOrder_ID:=mSOBO.GetFieldValueAsString('BusOrder_ID');
              if NxIsEmptyOID(mBusTransaction_ID) then mBusTransaction_ID:=mSOBO.GetFieldValueAsString('BusTransaction_ID');
              mSOBO.save;
              mSOBO.free;
           end;
           mTextBO:=OS.CreateObject(Class_BO_MailText);
           mTextBO.Load('6EC4000101',nil);
           mBody:=mTextBO.GetFieldValueAsString('X_note');
           mLen:=Length(mBody);
           mDivision_ID:='1000000102';
           mIndex:=NxSearch(mBody,'#a#',[srAll],0);
           mLogs.Add('délka těla: '+inttostr(mLen));
           {mBodyList:=TStringList.Create;
           mBodylist.Clear;
           mTempList:=TStringList.create;
           mTempList2:=TStringList.create;
           mTempList.Add(Copy(mBody,0,mIndex-30));
           mTempList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.txt');
           mTempList2.Add(Copy(mBody,mIndex+70, mLen+20));
           mTempList2.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'2.txt'); }
           mBody:=Copy(mBody,0,mIndex-30)+mTableRows+Copy(mBody,mIndex+70, mLen+20);
           //mBodyList.Add(mBody);
           //mBodyList.SaveToFile('C:\AbraGen\_maily\'+mFirmList.Strings[i]+'.html');
           if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
           SendInternalMail(OS, mFirmMail,'servis@odonto.cz','schaffer@odonto.cz',
                               mTextBO.GetFieldValueAsString('X_Subject'),mBody,
                               '',mFirm_ID,mDivision_ID,mBusOrder_ID, mReplyTo,'','', mBusTransaction_ID,'',2, mServicedObjectsList);
         end;
       end;
     end;
  end;
  for i:=0 to mLogs.Count-1 do mMessage:=mMessage+#13#10+mLogs.Strings[i];
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure GenMailLP (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);

var
 mMailList, mPrintList, mLogs:TStringList;
 mFirmMail,mDivisionMail, mDateString, mReplyTo, mReminderEmail:String;
 mSQL:String;
 mIIBO,mPDMBO, mTextBO, mTextCHDBO:TNxCustomBusinessObject;
 mIIRow:TNxCustomBusinessMonikerCollection;
 mBusOrder_id, mDivision_ID:String;
 i,j,k :Integer;
 fName, mText_ID:String;
 mIDList, mTextList:TStringList;
 mMailText, mMena, mForm_ID, mSubject:string;
begin
  mTextList:=TStringList.Create;
  mLogs:=TStringList.create;
  OS.SQLSelect('Select id from DefRollData where clsid=''DCHDUXZ0S3RO1DVWDVB0PD51U0'' and hidden=''N'' and X_Typ=2 ',mTextList);
  for k:=0 to mTextList.Count-1 do begin
      mTextBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
      mTextBO.Load(mTextList.Strings[k],nil);
      mLogs.Add('_______________________________________________');
      mLogs.Add(DateTimeToStr(Now)+' - začátek pro text '+mTextBO.DisplayName);
      if not(NxIsEmptyOID(mTextBO.GetFieldValueAsString('X_Form_ID'))) then begin
        mIDList:=TStringList.Create;
        OS.SQLSelect(format('SELECT A.ID FROM PDMIssuedDocs A '+
                            'left join PDMPostProviders B on b.id=a.PostProvider_ID '+
                            'WHERE a.X_MailSent='+Quotedstr('N')+' and A.X_LP_State_ID = '+QuotedStr('5331000101')+
                            ' and (b.code=''%s'' or b.code=''ChytraDist'') and a.X_LP_IsInClosingDay=''A'' and a.X_LP_SourceCLSID='+
                            QuotedStr('O3BDOKTWEFD13ACM03KIU0CLP4'),[AnsiLeftStr(mTextBO.GetFieldValueAsString('Code'),3)]),mIDList);
        mLogs.Add(DateTimeToStr(Now)+' - počet záznamů pro neprázdný X_Form_ID '+IntToStr(mIDList.count));
        for i:=0 to mIDList.count-1 do begin
           mPrintList:=TStringList.Create;
           mDivision_ID:='';
           mDivisionMail:='';
           mBusOrder_id:='';
           mReminderEmail:='Prázdný';
           mPDMBO:= OS.CreateObject(Class_PDMIssuedDoc);
           mMailText:=mTextBO.GetFieldValueAsString('X_note');
           mSubject:=mTextBO.GetFieldValueAsString('X_Subject');
           mPDMBO.Load(mIDList.Strings[i],nil);
           mLogs.Add(DateTimeToStr(Now)+' - zpracování odeslané pošty '+mPDMBO.DisplayName);
           mForm_ID:=mTextBO.GetFieldValueAsString('X_Form_ID');
           if mPDMBO.GetFieldValueAsString('PostProvider_ID.code')='ChytraDist' then begin
             mTextCHDBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
             mTextCHDBO.Load('HFA3000101',nil);
             mMailText:=mTextCHDBO.GetFieldValueAsString('X_note');
             mSubject:=mTextCHDBO.GetFieldValueAsString('X_Subject');
           end;
           mIIBO:=os.CreateObject(Class_IssuedInvoice);
           mIIBO.Load(mPDMBO.GetFieldValueAsString('X_LP_Source_ID'),nil);
           if not(NxIsEmptyOID(mIIBO.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID'))) then mForm_ID:=mIIBO.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID');
           mPrintList.Add(mIIBO.OID);
               if mIIBO.GetFieldValueAsString('Currency_ID.Code')='CZK' then mMena:='Kč' else mMena:=mIIBO.GetFieldValueAsString('Currency_ID.Code');
               mMailText:=NxSearchReplace(mMailText,'#NUMBER#',mPDMBO.GetFieldValueAsString('X_LP_Barcode'),[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#LINK#',mPDMBO.GetFieldValueAsString('X_LP_Tracking_URL'),[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#CASTKA_MENA#',NxFormatNumeric('0.00,',mIIBO.GetFieldValueAsFloat('Amount'))+' '+mMena,[srAll]);
           mFirmMail:=mPDMBO.GetFieldValueAsString('TargetAddress_ID.Email');
           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=mPDMBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:='bezemailu@odonto.cz';
           fname:=NxSearchReplace(mIIBO.DisplayName,'/','-',[srall])+'.pdf';
           CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO),mPrintList,GetDynSource(os,mTextBO.GetFieldValueAsString('X_Form_ID')),mForm_ID,rtoFile,pekPDF,NxGetTempDir,fName);
           mLogs.Add(DateTimeToStr(Now)+' - cílový email '+mFirmMail);
           SendInternalMail(OS, mFirmMail,'','koval@odonto.cz;'+mpdmbo.GetFieldValueAsString('BusTransaction_ID.U_Email'),
                               mSubject,mMailText,
                               NxGetTempdir+'\'+fName,mPDMBO.GetFieldValueAsString('Firm_ID'),mPDMBO.GetFieldValueAsString('Division_ID'),mPDMBO.GetFieldValueAsString('BusOrder_ID'), mReplyTo,'','',mPDMBO.GetFieldValueAsString('BusTransaction_ID'),miibo.OID,1);
           DeleteFile(NxGetTempdir+'\'+fName);
           //LogInfoStr:=LogInfoStr+'Doklad '+Miibo.DisplayName+' '+ mIIBO.GetFieldValueAsString('Firm_ID.name')+' email pro upomínky '+mFirmMail+Chr(10)+Chr(13);


           mPDMBO.SetFieldValueAsBoolean('X_MailSent',True);
           mPDMBO.save;
           mLogs.Add(DateTimeToStr(Now)+' - konec zpracování odeslané pošty '+mPDMBO.DisplayName);
           mPDMBO.free;
           mIIBO.Free;
           mPrintList.free;
        end;
        mIDList.free;
      end;
      if not(NxIsEmptyOID(mTextBO.GetFieldValueAsString('X_FormDL_ID'))) then begin
        mIDList:=TStringList.Create;
        OS.SQLSelect(format('SELECT A.ID FROM PDMIssuedDocs A '+
                            'left join PDMPostProviders B on b.id=a.PostProvider_ID '+
                            'WHERE a.X_MailSent='+Quotedstr('N')+' and A.X_LP_State_ID = '+QuotedStr('5331000101')+
                            ' AND A.X_LP_PrintedAt >= %s and (b.code=''%s'' or b.code=''ChytraDist'') and a.X_LP_SourceCLSID='+
                            QuotedStr('050I5SAOS3DL3ACU03KIU0CLP4'),[IntToStr(Trunc(Date)),AnsiLeftStr(mTextBO.GetFieldValueAsString('Code'),3)]),mIDList);
        mLogs.Add(DateTimeToStr(Now)+' - počet záznamů pro neprázdný X_FormDL_ID '+IntToStr(mIDList.count));
        for i:=0 to mIDList.count-1 do begin
           mPrintList:=TStringList.Create;
           mDivision_ID:='';
           mDivisionMail:='';
           mBusOrder_id:='';
           mReminderEmail:='Prázdný';
           mPDMBO:= OS.CreateObject(Class_PDMIssuedDoc);
           mMailText:=mTextBO.GetFieldValueAsString('X_note');
           mSubject:=mTextBO.GetFieldValueAsString('X_Subject');
           mPDMBO.Load(mIDList.Strings[i],nil);
           mLogs.Add(DateTimeToStr(Now)+' - zpracování odeslané pošty '+mPDMBO.DisplayName);
           if mPDMBO.GetFieldValueAsString('PostProvider_ID.code')='ChytraDist' then begin
             mTextCHDBO:=OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
             mTextCHDBO.Load('IFA3000101',nil);
             mMailText:=mTextCHDBO.GetFieldValueAsString('X_note');
             mSubject:=mTextCHDBO.GetFieldValueAsString('X_Subject');
           end;
           mIIBO:=os.CreateObject(Class_BillOfDelivery);
           mIIBO.Load(mPDMBO.GetFieldValueAsString('X_LP_Source_ID'),nil);
           mForm_ID:=mTextBO.GetFieldValueAsString('X_Form_ID');
           if not(NxIsEmptyOID(mIIBO.GetFieldValueAsString('Firm_ID.U_BODForm_ID'))) then mForm_ID:=mIIBO.GetFieldValueAsString('Firm_ID.U_BODForm_ID');
           mPrintList.Add(mIIBO.OID);
               if mIIBO.GetFieldValueAsString('Currency_ID.Code')='CZK' then mMena:='Kč' else mMena:=mIIBO.GetFieldValueAsString('Currency_ID.Code');
               mMailText:=NxSearchReplace(mMailText,'#NUMBER#',mPDMBO.GetFieldValueAsString('X_LP_Barcode'),[srAll]);
               mMailText:=NxSearchReplace(mMailText,'#LINK#',mPDMBO.GetFieldValueAsString('X_LP_Tracking_URL'),[srAll]);
               //mMailText:=NxSearchReplace(mMailText,'#CASTKA_MENA#',NxFormatNumeric('0.00,',mIIBO.GetFieldValueAsFloat('Amount'))+' '+mMena,[srAll]);
           mFirmMail:=mPDMBO.GetFieldValueAsString('TargetAddress_ID.Email');
           if NxIsBlank(mFirmMail) then mFirmMail:='bezemailu@odonto.cz';
           fname:=NxSearchReplace(mIIBO.DisplayName,'/','-',[srall])+'.pdf';
           CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO),mPrintList,GetDynSource(os,mTextBO.GetFieldValueAsString('X_FormDL_ID')),mForm_ID,rtoFile,pekPDF,NxGetTempDir,fName);
           mLogs.Add(DateTimeToStr(Now)+' - cílový email '+mFirmMail);
           SendInternalMail(OS, mFirmMail,'','koval@odonto.cz;'+mpdmbo.GetFieldValueAsString('BusTransaction_ID.U_Email'),
                               mSubject,mMailText,
                               NxGetTempdir+'\'+fName,mPDMBO.GetFieldValueAsString('Firm_ID'),mPDMBO.GetFieldValueAsString('Division_ID'),mPDMBO.GetFieldValueAsString('BusOrder_ID'), mReplyTo,'','',mPDMBO.GetFieldValueAsString('BusTransaction_ID'),mIIBO.OID,3);
           DeleteFile(NxGetTempdir+'\'+fName);
           //LogInfoStr:=LogInfoStr+'Doklad '+Miibo.DisplayName+' '+ mIIBO.GetFieldValueAsString('Firm_ID.name')+' email pro upomínky '+mFirmMail+Chr(10)+Chr(13);


           mPDMBO.SetFieldValueAsBoolean('X_MailSent',True);
           mPDMBO.save;
           mLogs.Add(DateTimeToStr(Now)+' - konec zpracování odeslané pošty '+mPDMBO.DisplayName);
           mPDMBO.free;
           mIIBO.Free;
           mPrintList.free;
        end;
        mIDList.free;
      end;
  end;
  Success := True;
  LogInfoStr := ''+mLogs.Text;
end;

procedure GenMailMassAll(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList, mServicedObjectList, mLogs:TStringList;
 i,j, mOffset :integer;
 mCorrectDate:Boolean;
 mStartDate,mEndDate, mServiceDate:extended;
 mFirmSQL, mServicedObjectSQL, mFirmTable,mTableRow, mType, mFirmName:string;
 mSOBO, mTextBO:TNxCustomBusinessObject;
 mFirm_ID, mFirmMail, mDivision_ID, mBusOrder_ID, mBusTransaction_ID, mBody, mSubject, mReplyTo:string;
begin
  mCorrectDate:=false;
  mLogs:=TStringList.Create;
  mLogs.Add('jsem ve dni '+IntToStr(DayOfTheMonth(date))+', v dalším kroku posoudíme, jestli je to první den měsíce');
  mOffSet:=2;
  if DayOfTheMonth(date)=1 then mCorrectDate:=True;
  if mCorrectDate then begin
     mStartDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet);
     mEndDate:=NxIncMonth(StartOfAMonth(YearOf(Date),MonthOf(Date)),mOffSet+1);
     mFirmList:=TStringList.Create;
     mLogs.Add('jsem ve správném dni, start '+DateToStr(mStartDate)+' konec '+DateToStr(mEndDate));
     mFirmSQL:='SELECT (a.payerfirm_id) FROM ServicedObjects A WHERE '+
               '(((A.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+') ) AND (A.Hidden = ''N'' ) '+
               'AND ( A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'' )) and (A.X_OutOfOrder=''N'')) or '+
               '(((A.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+') ) AND (A.Hidden = ''N'' ) '+
               'AND not( A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'' )) and (A.X_OutOfOrder=''N'')) or '+
               '(((A.NextContactDate2$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate2$DATE < '+NxFloatToIBStr(mEndDate)+') ) AND (A.Hidden = ''N'' ) '+
               'AND ( A.X_BTKType in (''1'', ''2'',''6'',''9'',''11'',''12'',''13'',''14'' )) and (A.X_OutOfOrder=''N'')) or '+
               '(((A.X_NextContactDate3$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.X_NextContactDate3$DATE < '+NxFloatToIBStr(mEndDate)+')) AND (A.Hidden = ''N'' ) '+
               'and (A.X_OutOfOrder=''N'')) group by a.payerfirm_id having count(*)>0';
     mLogs.Add(mFirmSQL);
     OS.SQLSelect(mFirmSQL,mFirmList);
     if mFirmList.Count>0 then begin
       mLogs.Add('Zjištěný počet firem: '+IntToStr(mFirmList.Count));
       for i:=0 to mFirmList.Count-1 do begin
         mLogs.add('Pořadí: '+IntToStr(i)+' id firmy '+mFirmList.Strings[i]);
         mFirmTable:='';
         mFirm_ID:='';
         mFirmMail:='';
         mBusOrder_ID:='';
         mReplyTo:='servis@odonto.cz';
         mBusTransaction_ID:='';
         mFirmName:='';
         mServicedObjectList:=TStringList.create;
         mServicedObjectSQL:='SELECT a.ID FROM ServicedObjects A WHERE ('+
               '(((A.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+') ) AND (A.Hidden = ''N'' ) '+
               'AND ( A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'' )) and (A.X_OutOfOrder=''N'')) or '+
               '(((A.NextContactDate1$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate1$DATE < '+NxFloatToIBStr(mEndDate)+') ) AND (A.Hidden = ''N'' ) '+
               'AND not( A.X_BTKType in (''1'', ''2'',''9'',''11'',''12'',''13'',''14'' )) and (A.X_OutOfOrder=''N'')) or '+
               '(((A.NextContactDate2$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.NextContactDate2$DATE < '+NxFloatToIBStr(mEndDate)+') ) AND (A.Hidden = ''N'' ) '+
               'AND ( A.X_BTKType in (''1'', ''2'',''6'',''9'',''11'',''12'',''13'',''14'' )) and (A.X_OutOfOrder=''N'')) or '+
               '(((A.X_NextContactDate3$DATE >= '+NxFloatToIBStr(mStartDate)+') and (A.X_NextContactDate3$DATE < '+NxFloatToIBStr(mEndDate)+')) AND (A.Hidden = ''N'' ) '+
               'and (A.X_OutOfOrder=''N''))) and a.X_ExcludeEmailNotify=''N'' and a.payerfirm_id='+QuotedStr(mFirmList.Strings[i])+' order by a.name';
        // mLogs.Add(mServicedObjectSQL);
         os.SQLSelect(mServicedObjectSQL,mServicedObjectList);
         if mServicedObjectList.Count>0 then begin
             for j:=0 to mServicedObjectList.count-1 do begin
                 mSOBO:=OS.CreateObject(Class_ServicedObject);
                 mSOBO.load(mServicedObjectList.Strings[j],nil);
                 if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=mSOBO.GetFieldValueAsString('Firm_ID');
                 if NxIsBlank(mFirmMail) then mFirmMail:=mSOBO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email');
                 if NxIsBlank(mFirmName) then mFirmName:=mSOBO.GetFieldValueAsString('Firm_ID.Name');
                 if NxIsEmptyOID(mBusOrder_ID) then mBusOrder_ID:=mSOBO.GetFieldValueAsString('BusOrder_ID');
                 if NxIsEmptyOID(mBusTransaction_ID) then mBusTransaction_ID:=mSOBO.GetFieldValueAsString('BusTransaction_ID');
                 if (mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')>=mStartDate) and (mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')<mEndDate) then begin
                  mServiceDate:=mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE');
                  mType:='BTK';
                  if mSOBO.GetFieldValueAsInteger('X_BTKTYPE') in [1,2,9,11,12,13,14] then
                   mType:='BTK s údržbou';
                 end;
                 if (mSOBO.GetFieldValueAsDateTime('NextContactDate2$DATE')>=mStartDate) and (mSOBO.GetFieldValueAsDateTime('NextContactDate2$DATE')<mEndDate) then begin
                  mServiceDate:=mSOBO.GetFieldValueAsDateTime('NextContactDate2$DATE');
                  mType:='Servisní údržba';
                  if mSOBO.GetFieldValueAsInteger('X_BTKTYPE')=6 then mType:='Kalibrace';
                 end;
                 if (mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE')>=mStartDate) and (mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE')<mEndDate) then begin
                  mServiceDate:=mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE');
                  mType:='Elektrická revize';
                 end;
                 mLogs.add(mSOBO.GetFieldValueAsString('PayerFirm_ID.Name')+#9#9+mSOBO.GetFieldValueAsString('Name')+#9#9+DateToStr(mServiceDate)+#9#9+mType);
                 mTableRow:=cTableRow;
                 mTableRow:=NxSearchReplace(mTableRow, '#Name#',mSOBO.GetFieldValueAsString('Name'),[srAll]);
                 mTableRow:=NxSearchReplace(mTableRow, '#Type#',mType,[srAll]);
                 mTableRow:=NxSearchReplace(mTableRow, '#Date#',DateToStr(mServiceDate),[srAll]);
                 mTableRow:=NxSearchReplace(mTableRow, '#SerialNumber#',mSOBO.GetFieldValueAsString('Code'),[srAll]);
                 mSOBO.free;
                 mFirmTable:=mFirmTable+mTableRow;
             end;
              mTextBO:=OS.CreateObject(Class_BO_MailText);
              mTextBO.Load('AQV4000101',nil);
              mBody:=mTextBO.GetFieldValueAsString('X_note');
              mDivision_ID:='1000000102';
              mbody:=NxSearchReplace(mBody,'<!-- nahradit -->',mFirmTable,[srAll]);
              if NxIsBlank(mFirmMail) then mFirmMail:='servbezemailu@odonto.cz';
              SendInternalMail(OS, mFirmMail,'servis@odonto.cz','schaffer@odonto.cz',
              //SendInternalMail(OS, 'schaffer@odonto.cz','','',
                                   mTextBO.GetFieldValueAsString('X_Subject'),mBody,
                                   '',mFirm_ID,mDivision_ID,mBusOrder_ID, mReplyTo,'','', mBusTransaction_ID,'',2, mServicedObjectList);
        end;
       end;
     end;
  end;
  Success := True;
  LogInfoStr := ''+mLogs.text;
end;



begin
end.