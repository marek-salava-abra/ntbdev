const
 cURLGoPay = 'https://gate.gopay.cz/api';
 cMQ_RO_DocQueue_ID_OPDS = '~S00000F01';

procedure GetStatement(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mHorizontalSplitter, mToken, mFormat: string;
  mList, mLogs: TStringList;
  mPostJSON: TJSONSuperObject;
  mWinHTTP: Variant;
  mStream: TMemoryStream;
  mDateTo, mDateFrom:Extended;
  l:integer;
begin
  mHorizontalSplitter := GetHorizontalSplitter(50);
  mToken := GetToken(OS);
  mList := TStringList.Create;
  mLogs := TStringList.Create;
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now) + ' Start of action');
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(mToken);
  mFormat:='CSV_A';
   for l:=trunc(date-1) to trunc(date) do begin
      mDateFrom:=l;
      mDateTo:=l;
      mPostJSON := TJSONSuperObject.Create;
      try
        mPostJSON.S['date_from'] := FormatDateTime('YYYY-MM-DD', mDateFrom);
        mPostJSON.S['date_to'] := FormatDateTime('YYYY-MM-DD', mDateTo);
        mPostJSON.S['goid'] := '8050013686';
        mPostJSON.S['currency'] := 'CZK';
        mPostJSON.S['format'] := 'CSV_A';

        mWinHTTP := CreateOleObject('WinHttp.WinHttpRequest.5.1');
        mWinHTTP.Open('POST', cURLGoPay + '/accounts/account-statement');
        mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
        mWinHTTP.SetRequestHeader('Accept', 'application/octet-stream');
        mWinHTTP.SetRequestHeader('Authorization', 'Bearer ' + mToken);
        mWinHTTP.Send(mPostJSON.AsJson);

        mStream := TMemoryStream.Create;
        try
          mStream.SetBytes(mWinHTTP.ResponseBody);
          mStream.Position := 0;
          mList.LoadFromStream(mStream);
          mList.SaveToFile('c:\abra\bs\CZK_'+FormatDateTime('YYYYMMDD', mDateTo)+'_'+mFormat+'.csv');
          if mList.Count>1 then CreateStatement(OS, mList, mDateTo, '2050000101');
          mLogs.add('Zpracovávané datum: '+DateToStr(mDateTo)+' počet operací: '+IntToStr(mList.Count-1));
        finally
          mStream.Free;
        end;
      finally
        mPostJSON.Free;
      end;
    end;
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now) + ' End of action');
  mLogs.Add(mHorizontalSplitter);
  Success := True;
  LogInfoStr := '' + NxCrLf + mLogs.Text;
end;

procedure GetStatementHUF(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mHorizontalSplitter, mToken, mFormat: string;
  mList, mLogs: TStringList;
  mPostJSON: TJSONSuperObject;
  mWinHTTP: Variant;
  mStream: TMemoryStream;
  mDateTo, mDateFrom:Extended;
  l:integer;
begin
  mHorizontalSplitter := GetHorizontalSplitter(50);
  mToken := GetToken(OS);
  mList := TStringList.Create;
  mLogs := TStringList.Create;
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now) + ' Start of action');
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(mToken);
  mFormat:='CSV_A';
   for l:=trunc(date-1) to trunc(date) do begin
      mDateFrom:=l;
      mDateTo:=l;
      mPostJSON := TJSONSuperObject.Create;
      try
        mPostJSON.S['date_from'] := FormatDateTime('YYYY-MM-DD', mDateFrom);
        mPostJSON.S['date_to'] := FormatDateTime('YYYY-MM-DD', mDateTo);
        mPostJSON.S['goid'] := '8424279083';
        mPostJSON.S['currency'] := 'HUF';
        mPostJSON.S['format'] := 'CSV_A';

        mWinHTTP := CreateOleObject('WinHttp.WinHttpRequest.5.1');
        mWinHTTP.Open('POST', cURLGoPay + '/accounts/account-statement');
        mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
        mWinHTTP.SetRequestHeader('Accept', 'application/octet-stream');
        mWinHTTP.SetRequestHeader('Authorization', 'Bearer ' + mToken);
        mWinHTTP.Send(mPostJSON.AsJson);

        mStream := TMemoryStream.Create;
        try
          mStream.SetBytes(mWinHTTP.ResponseBody);
          mStream.Position := 0;
          mList.LoadFromStream(mStream);
          mList.SaveToFile('c:\abra\bs\HUF_'+FormatDateTime('YYYYMMDD', mDateTo)+'_'+mFormat+'.csv');
          if mList.Count>1 then CreateStatement(OS, mList, mDateTo, '60B0000101');
          mLogs.add('Zpracovávané datum: '+DateToStr(mDateTo)+' počet operací: '+IntToStr(mList.Count-1));
        finally
          mStream.Free;
        end;
      finally
        mPostJSON.Free;
      end;
    end;
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now) + ' End of action');
  mLogs.Add(mHorizontalSplitter);
  Success := True;
  LogInfoStr := '' + NxCrLf + mLogs.Text;
end;

procedure GetStatementEUR(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cArchiveDirectory = 'c:\abra\bs';
  cFormat = 'CSV_A';
  cGoID_SK = '8654252695';
  cGoID_DE = '8245081966';
  cGoID_HR = '8919745494';
var
  mHorizontalSplitter, mToken, mCountry, mGoID, mDateText, mFileName: string;
  mBankAccountEUR_ID: string;
  mList, mLogs: TStringList;
  mPostJSON: TJSONSuperObject;
  mWinHTTP: Variant;
  mStream: TMemoryStream;
  mDateTo: Extended;
  mDay, mAccountIndex: Integer;
begin
  Success := False;
  mBankAccountEUR_ID := '1060000101';
  mHorizontalSplitter := GetHorizontalSplitter(50);
  mToken := GetToken(OS);
  if NxIsBlank(mToken) then begin
    LogInfoStr := 'Nepodařilo se získat přístupový token GoPay pro EUR výpisy.';
    Exit;
  end;
  if not ForceDirectories(cArchiveDirectory) then begin
    LogInfoStr := 'Nepodařilo se vytvořit složku pro EUR výpisy ' + cArchiveDirectory;
    Exit;
  end;

  mLogs := TStringList.Create;
  try
    mLogs.Add(mHorizontalSplitter);
    mLogs.Add(DateTimeToStr(Now) + ' Start of action');
    mLogs.Add(mHorizontalSplitter);
    Success := True;
    for mDay := Trunc(Date)-1 to Trunc(Date) do begin
      mDateText := FormatDateTime('YYYY-MM-DD', mDay);
      for mAccountIndex := 0 to 2 do begin
        case mAccountIndex of
          0: begin mCountry := 'SK'; mGoID := cGoID_SK; end;
          1: begin mCountry := 'DE'; mGoID := cGoID_DE; end;
          2: begin mCountry := 'HR'; mGoID := cGoID_HR; end;
        end;
        mFileName := cArchiveDirectory + '\EUR_' + mCountry + '_' +
          FormatDateTime('YYYYMMDD', mDay) + '_' + cFormat + '.csv';
        try
          mPostJSON := TJSONSuperObject.Create;
          try
            mPostJSON.S['date_from'] := mDateText;
            mPostJSON.S['date_to'] := mDateText;
            mPostJSON.S['goid'] := mGoID;
            mPostJSON.S['currency'] := 'EUR';
            mPostJSON.S['format'] := cFormat;

            mWinHTTP := CreateOleObject('WinHttp.WinHttpRequest.5.1');
            mWinHTTP.Open('POST', cURLGoPay + '/accounts/account-statement');
            mWinHTTP.SetRequestHeader('Content-Type', 'application/json');
            mWinHTTP.SetRequestHeader('Accept', 'application/octet-stream');
            mWinHTTP.SetRequestHeader('Authorization', 'Bearer ' + mToken);
            mWinHTTP.Send(mPostJSON.AsJson);
            if mWinHTTP.Status <> 200 then
              RaiseException('GoPay vrátil HTTP ' + IntToStr(mWinHTTP.Status));

            mStream := TMemoryStream.Create;
            try
              mStream.SetBytes(mWinHTTP.ResponseBody);
              mStream.SaveToFile(mFileName);
              mLogs.Add('Uložen EUR výpis GoID ' + mGoID + ' do ' + mFileName);

              mList := TStringList.Create;
              try
                mStream.Position := 0;
                mList.LoadFromStream(mStream);
                mDateTo := mDay;
                if mList.Count > 1 then
                  CreateStatement(OS, mList, mDateTo, mBankAccountEUR_ID);
                mLogs.add('Zpracovávané datum: '+DateToStr(mDateTo)+' počet operací: '+IntToStr(mList.Count-1));  
              finally
                mList.Free;
              end;
            finally
              mStream.Free;
            end;
          finally
            mPostJSON.Free;
          end;
        except
          Success := False;
          mLogs.Add('Chyba EUR ' + mCountry + ' GoID ' + mGoID + ' ' + mDateText + ' – ' + ExceptionMessage);
        end;
      end;
    end;
    mLogs.Add(mHorizontalSplitter);
    mLogs.Add(DateTimeToStr(Now) + ' End of action');
    mLogs.Add(mHorizontalSplitter);
    LogInfoStr := NxCrLf + mLogs.Text;
  finally
    mLogs.Free;
  end;
end;

procedure AdjustGoPayOtherIncome(AOS: TNxCustomObjectSpace; AOtherIncome_ID: string;
  APaymentAmount: Extended; ALogs: TStringList);
const
  cAmountEpsilon = 0.000001;
var
  mOtherIncome: TNxCustomBusinessObject;
  mOriginalAmount, mDifference, mSavedAmount: Extended;
  mDeposit_ID: string;
begin
  mOtherIncome := AOS.CreateObject(Class_OtherIncome);
  try
    mOtherIncome.ExplicitTransaction := AOS.InTransaction;
    mOtherIncome.Load(AOtherIncome_ID, nil);
    if mOtherIncome.GetFieldValueAsString('Currency_ID.Code') <> 'CZK' then
      Exit;

    mOriginalAmount := mOtherIncome.GetFieldValueAsFloat('Amount');
    mDifference := APaymentAmount - mOriginalAmount;
    if (Abs(mDifference) < cAmountEpsilon) or (Abs(mDifference) > 1 + cAmountEpsilon) then
      Exit;

    // Ostatní příjem může být zároveň platbou již zúčtované zálohy.
    if mOtherIncome.GetFieldValueAsString('PDocumentType') = '10' then begin
      mDeposit_ID := AOS.SQLSelectFirstAsString(
        'SELECT z.ID FROM OtherIncomes oi' +
        ' JOIN IssuedDInvoices z ON z.ID = oi.PDocument_ID' +
        ' WHERE oi.ID = ' + QuotedStr(AOtherIncome_ID) +
        ' AND z.UsedAmount > 0 AND (z.Currency_ID <> oi.Currency_ID' +
        ' OR z.PaidAmount - oi.PAmount + ' + NxFloatToIBStr(APaymentAmount) + ' < z.UsedAmount)', '');
      if not NxIsEmptyOID(mDeposit_ID) then begin
        ALogs.Add(mOtherIncome.DisplayName + ' – haléřové vyrovnání vynecháno, nelze zaručit krytí' +
          ' zúčtované zálohy (ID ' + mDeposit_ID + '). Doklad ' + FloatToStr(mOriginalAmount) +
          ' Kč, GoPay ' + FloatToStr(APaymentAmount) + ' Kč, rozdíl ' + FloatToStr(mDifference) + ' Kč.');
        Exit;
      end;
    end;

    mOtherIncome.SetFieldValueAsFloat('RoundingAmount',
      mOtherIncome.GetFieldValueAsFloat('RoundingAmount') + mDifference);
    mOtherIncome.Save;

    mSavedAmount := AOS.SQLSelectFirstAsExtended(
      'SELECT Amount FROM OtherIncomes WHERE ID = ' + QuotedStr(AOtherIncome_ID), -1);
    if Abs(mSavedAmount - APaymentAmount) >= cAmountEpsilon then
      RaiseException('Haléřové vyrovnání dokladu ' + mOtherIncome.DisplayName +
        ' neodpovídá částce platby GoPay ' + FloatToStr(APaymentAmount) + ' Kč.');

    ALogs.Add(mOtherIncome.DisplayName + ' – celková částka upravena z ' +
      FloatToStr(mOriginalAmount) + ' na ' + FloatToStr(mSavedAmount) + ' Kč.');
  finally
    mOtherIncome.Free;
  end;
end;

function CreateStatement(Var aOS:TNxCustomObjectSpace; var aList:TStringList; var aDate:Extended; var aBankAccount_ID:string):boolean;
var
 i, j:integer;
 mBO, mRowBO, mExternalIDBO, mLogBO, mUserXLinkBO:TNxCustomBusinessObject;
 mLogContext:TNxContext;
 mRows, mExternalIDs:TNxCustomBusinessMonikerCollection;
 mRowList, mLogs:TStringList;
 mIDPohybu, mVarSymbol, mDefaultFirm_ID, mTyp, mAccountText, mBankStatement_ID, mBSRow_ID, mText, mZLV_ID, mLog_ID, mReference:String;
 mDate, mAmount:Extended;
 mCreditNoteVarSymbol, mOtherIncome_ID:string;
 mLogCode, mLogSQL, mUserXLink_ID:string;
 mStatementInCZK, mOwnTransaction: Boolean;
begin
 //mDefaultFirm_ID:=aOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and  firm_id is null and orgidentnumber='+Quotedstr('26730804'),'');
 mDefaultFirm_ID:='AAA1000000';
 mRowList:=TStringList.create;
 mRowList.Delimiter:=';';
 mLogs:=TStringList.Create;
 mBO:=aOS.CreateObject(Class_BankStatement);
 try
 mStatementInCZK := aOS.SQLSelectFirstAsString(
   'SELECT c.Code FROM BankAccounts ba JOIN Currencies c ON c.ID = ba.Currency_ID' +
   ' WHERE ba.ID = ' + QuotedStr(aBankAccount_ID), '') = 'CZK';
 mOwnTransaction := mStatementInCZK and not aOS.InTransaction;
 if mOwnTransaction then
   aOS.StartTransaction(taReadCommited);
 try
 mBO.ExplicitTransaction := mStatementInCZK and aOS.InTransaction;
 mBankStatement_ID:=aOS.SQLSelectFirstAsString('Select id from bankstatements where BankAccount_id='+QuotedStr(aBankAccount_ID)+' and docdate$date='+IntToStr(Trunc(aDate)),'');
 if NxIsEmptyOID(mBankStatement_ID) then begin
  mBO.new;
  mBO.Prefill;
  mBO.SetFieldValueAsString('BankAccount_ID',aBankAccount_ID);
  mBO.SetFieldValueAsDateTime('DocDate$Date', aDate);
 end else mBO.Load(mBankStatement_ID);
 mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
 for i:=1 to aList.count-1 do begin
    mRowList.Clear;
    mRowList.DelimitedText:=aList.Strings[i];
    mIDPohybu:=NxSearchReplace(mRowList.Strings[0],'"','',[srAll]);
    mDate:=ISODateTimeToDateTime(NxSearchReplace(mRowList.Strings[1],'"','',[srAll]));
    mTyp:=NxSearchReplace(mRowList.Strings[2],'"','',[srAll]);
    mAccountText:=NxSearchReplace(mRowList.Strings[3],'"','',[srAll]);
    mVarSymbol:=NxSearchReplace(mRowList.Strings[4],'"','',[srAll]);
    mReference:=NxSearchReplace(mRowList.Strings[9],'"','',[srAll]);
    mAmount:=NxIBStrToFloat(NxSearchReplace(mRowList.Strings[5],'"','',[srAll]));
    mBSRow_ID:=aOS.SQLSelectFirstAsString('Select bs2.id from bankstatements2 bs2 join BankStatementRowEIDS bseid on bs2.id=bseid.parent_id where bseid.ExternalID='
                                          +QuotedStr(mIDPohybu)+' and bs2.parent_id='+QuotedStr(mBankStatement_ID),'');
    //if (mAmount<0) and NxIsEmptyOID(mBSRow_ID) then begin
    if not(mAmount=0) and NxIsEmptyOID(mBSRow_ID) then begin
       mRowBO:=mRows.AddNewObject;
       mRowBO.Prefill;
       if mAmount>0 then
       mRowBO.SetFieldValueAsBoolean('Credit',true) else mRowBO.SetFieldValueAsBoolean('Credit',false);
       mRowBO.SetFieldValueAsString('Division_ID',mbo.GetFieldValueAsString('BankAccount_ID.Division_ID'));
       if mAmount>0 then
       mRowBO.SetFieldValueAsFloat('Amount',mAmount) else mRowBO.SetFieldValueAsFloat('Amount',-mAmount);
       if NxIsBlank(mReference) then begin
         mCreditNoteVarSymbol:='';
         if mAmount<0 then begin
           mCreditNoteVarSymbol:=aOS.SQLSelectFirstAsString(
             'SELECT ddv.VarSymbol'#13#10 +
             'FROM VATIssuedDCreditNotes ddv'#13#10 +
             'JOIN VATIssuedDInvoices dzv ON dzv.ID = ddv.Source_ID'#13#10 +
             'WHERE EXISTS ('#13#10 +
             '    SELECT 1'#13#10 +
             '    FROM IssuedDepositUsages zuctovani'#13#10 +
             '    JOIN IssuedDInvoices zlv ON zlv.ID = zuctovani.DepositDocument_ID'#13#10 +
             '    JOIN ReceivedOrders op ON op.ID = zlv.ReceivedOrder_ID'#13#10 +
             '    WHERE zuctovani.PDocument_ID = dzv.ID'#13#10 +
             '      AND zuctovani.PDocumentType = ''62'''#13#10 +
             '      AND op.ExternalNumber = '+QuotedStr(mVarSymbol)+')','');
           if NxIsBlank(mCreditNoteVarSymbol) and not NxIsBlank(mVarSymbol) then
             mCreditNoteVarSymbol:=aOS.SQLSelectFirstAsString(
               'SELECT MIN(dob.VarSymbol)'#13#10 +
               'FROM IssuedCreditNotes dob'#13#10 +
               'WHERE EXISTS ('#13#10 +
               '    SELECT 1'#13#10 +
               '    FROM IssuedInvoices2 fvr'#13#10 +
               '    JOIN StoreDocuments2 dlr ON dlr.ID = fvr.ProvideRow_ID'#13#10 +
               '    JOIN StoreDocuments dl ON dl.ID = dlr.Parent_ID'#13#10 +
               '    JOIN ReceivedOrders2 opr ON opr.ID = dlr.ProvideRow_ID'#13#10 +
               '    JOIN ReceivedOrders op ON op.ID = opr.Parent_ID'#13#10 +
               '    WHERE fvr.Parent_ID = dob.Source_ID'#13#10 +
               '      AND dl.DocumentType = ''21'''#13#10 +
               '      AND op.ExternalNumber = '+QuotedStr(mVarSymbol)+')'#13#10 +
               'HAVING COUNT(*) = 1','');
         end;
         if NxIsBlank(mCreditNoteVarSymbol) then
           mCreditNoteVarSymbol:=mVarSymbol;
         mRowBO.SetFieldValueAsString('VarSymbol',mCreditNoteVarSymbol);
       end else begin
         mRowBO.SetFieldValueAsString('VarSymbol','');
         mRowBO.SetFieldValueAsString('AccPresetDef_ID','W101000000');
       end;
       if mtyp='GOPAY-vyuctovani' then mrowbo.setfieldvalueasstring('accpresetdef_id','6201000000');
       mRowBO.SetFieldValueAsString('BankAccount', AnsiLeftStr(mAccountText,42));
       mRowBO.SetFieldValueAsString('Text', mTyp+' '+mIDPohybu);
       mRowBO.SetFieldValueAsDateTime('DocDate$DATE',mDate);
       if (mAmount>0) and NxIsBlank(mReference) and not NxIsBlank(mVarSymbol) then begin
         mOtherIncome_ID:=aOS.SQLSelectFirstAsString(
           'SELECT MIN(oi.ID) FROM OtherIncomes oi'+
           ' JOIN DocQueues dq ON dq.ID = oi.DocQueue_ID'+
           ' WHERE dq.Code = ''OSPS'' AND oi.VarSymbol = '+QuotedStr(mVarSymbol)+
           ' HAVING COUNT(*) = 1','');
         if not NxIsEmptyOID(mOtherIncome_ID) then begin
           if mStatementInCZK then
             AdjustGoPayOtherIncome(aOS, mOtherIncome_ID, mAmount, mLogs);
           mRowBO.SetFieldValueAsString('PDocumentType','01');
           mRowBO.SetFieldValueAsString('PDocument_ID',mOtherIncome_ID);
         end;
       end;
       mExternalIDs:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('ExternalIDs'));
       mExternalIDBO:=mExternalIDs.AddNewObject;
       mExternalIDBO.Prefill;
       mExternalIDBO.SetFieldValueAsString('ExternalID', mIDPohybu);
       if NxIsEmptyOID(mRowBO.GetFieldValueAsString('Firm_ID')) then mRowBO.SetFieldValueAsString('Firm_ID',mDefaultFirm_ID);
       mText:='nový';
    end else begin
       mText:='existující';
       for j:=0 to mRows.count-1 do begin
         mRowBO:=mRows.BusinessObject[j];
         if mRowBO.OID=mBSRow_ID then begin
           if NxIsEmptyOID(mRowBO.GetFieldValueAsString('PDocument_ID')) then begin
             mZLV_ID:=aOS.SQLSelectFirstAsString('Select id from issueddinvoices where paidamount=0 and varsymbol='+QuotedStr(mVarSymbol),'');
             if not(NxIsEmptyOID(mZLV_ID)) then begin
               mRowBO.SetFieldValueAsString('PDocumentType','10');
               mRowBO.SetFieldValueAsString('PDocument_ID', mZLV_ID);
             end;
           end;
         end;
       end;
    end;
    mLogs.add(DateTimeToStr(Now)+' '+ansirightstr('000'+IntToStr(i),4)+'   pohyb:  '+mIDPohybu+'  datum:  '+DateTimeToStr(mDate)+'   var symbol: '+mVarSymbol+'  částka: '+FloatToStr(mAmount)+'   '+mTyp+'    '+mText);
 end;
 mbo.save;
 if mOwnTransaction then begin
   aOS.Commit;
   mOwnTransaction := False;
 end;
 finally
   if mOwnTransaction then
     aOS.RollBack;
 end;
 mLogs.add(GetHorizontalSplitter(50));
   mBankStatement_ID:=mBO.OID;
   mLogCode:='Banka '+mBO.DisplayName;
   mLogSQL:='SELECT pl.ID FROM PRFLogs pl WHERE pl.DocQueue_ID='+QuotedStr('10E2000101')+
            ' AND pl.Code='+QuotedStr(mLogCode);
   mLog_ID:=aOS.SQLSelectFirstAsString(mLogSQL,'');
   if NxIsEmptyOID(mLog_ID) then begin
     mLogContext:=NxCreateContext(aOS);
     try
       CFxLog.SaveLog(mLogContext,'LB',mLogCode,mLogs.Text,ltScripting,Now);
     finally
       mLogContext.Free;
     end;
     mLog_ID:=aOS.SQLSelectFirstAsString(mLogSQL,'');
     if NxIsEmptyOID(mLog_ID) then
       RaiseException('Nepodařilo se dohledat vytvořený log '+mLogCode+' v řadě LB.');
   end else begin
     mLogBO:=aOS.CreateObject(Class_PRFLog);
     try
       mLogBO.Load(mLog_ID,nil);
       mLogBO.SetFieldValueAsString('Note', mLogBO.GetFieldValueAsString('Note')+nxCrLf+mLogs.Text);
       mLogBO.Save;
     finally
       mLogBO.Free;
     end;
   end;

   mUserXLink_ID:=aOS.SQLSelectFirstAsString(
     'SELECT x.ID FROM UserXLinks x WHERE' +
     ' (x.SourceCLSID='+QuotedStr(Class_BankStatement)+' AND x.Source_ID='+QuotedStr(mBankStatement_ID)+
     ' AND x.DestinationCLSID='+QuotedStr(Class_PRFLog)+' AND x.Destination_ID='+QuotedStr(mLog_ID)+')' +
     ' OR (x.SourceCLSID='+QuotedStr(Class_PRFLog)+' AND x.Source_ID='+QuotedStr(mLog_ID)+
     ' AND x.DestinationCLSID='+QuotedStr(Class_BankStatement)+' AND x.Destination_ID='+QuotedStr(mBankStatement_ID)+
     ' AND x.OneSided=''N'')','');
   if NxIsEmptyOID(mUserXLink_ID) then begin
     mUserXLinkBO:=aOS.CreateObject(Class_UserXLink);
     try
       mUserXLinkBO.New;
       mUserXLinkBO.Prefill;
       mUserXLinkBO.SetFieldValueAsString('SourceCLSID',Class_BankStatement);
       mUserXLinkBO.SetFieldValueAsString('Source_ID',mBankStatement_ID);
       mUserXLinkBO.SetFieldValueAsString('DestinationCLSID',Class_PRFLog);
       mUserXLinkBO.SetFieldValueAsString('Destination_ID',mLog_ID);
       mUserXLinkBO.SetFieldValueAsBoolean('OneSided',false);
       mUserXLinkBO.Save;
     finally
       mUserXLinkBO.Free;
     end;
   end;
 finally
   mBO.Free;
   mLogs.Free;
   mRowList.Free;
 end;
end;

function ISODateTimeToDateTime(AISODateTime: string): TDateTime;
var
  mY, mM, mD, mHH, mMM, mSS: Integer;
begin;
  mY := StrToInt(Copy(AISODateTime, 1, 4));
  mM := StrToInt(Copy(AISODateTime, 6, 2));
  mD := StrToInt(Copy(AISODateTime, 9, 2));
  mHH := StrToInt(Copy(AISODateTime, 12, 2));
  mMM := StrToInt(Copy(AISODateTime, 15, 2));
  mSS := StrToInt(Copy(AISODateTime, 18, 2));
  Result := EncodeDateTime(mY, mM, mD, mHH, mMM, mSS, 0);
end;

procedure CheckOrderPayment(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mHorizontalSplitter, mToken:string;
 mList, mLogs:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mPaymentJSON:TJSONSuperObject;
begin
  mHorizontalSplitter:=GetHorizontalSplitter(50);
  mToken:=GetToken(OS);
  mList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mLogs.add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(now)+' Start of action');
  mLogs.add(mHorizontalSplitter);
  mLogs.add(mToken);
  OS.SQLSelect('Select id from receivedorders where docqueue_id='+QuotedStr(cMQ_RO_DocQueue_ID_OPDS)+' and X_PaymentState=0 and not(X_paymentid='+Quotedstr('')+')', mList);
  if mList.count>0 then begin
    mBO:=OS.CreateObject(Class_ReceivedOrder);
    for i:=0 to mList.count-1 do begin
     try
      mBO.Load(mlist.Strings[i],nil);
      mLogs.Add(DateTimeToStr(now)+' '+mBO.DisplayName);
      mPaymentJSON:=API_GET(OS,'/payments/payment/'+mBo.GetFieldValueAsString('X_paymentid'),mToken);
      mLogs.add(DateTimeToStr(now)+
                ' GoPay Amount: '+NxFloatToIBStr(mPaymentJSON.D['amount']/100)+
                '   AbraGen Amount: '+NxFloatToIBStr(mbo.GetFieldValueAsFloat('Amount'))+
                '   Status: '+mPaymentJSON.S['state']);
      if mPaymentJSON.S['state']='PAID' then begin
       if ((mPaymentJSON.D['amount']/100)=mbo.GetFieldValueAsFloat('Amount')) then
         mbo.SetFieldValueAsInteger('X_PaymentState',1) else
         mbo.SetFieldValueAsInteger('X_PaymentState',2);
       if mBO.NeedSave then mBo.save;
      end;
     except
      CFxLog.SaveLog(NxCreateContext(OS), 'MQ_Log', 'Except Platba '+mBo.DisplayName, ExceptionMessage , ltScripting, Now);
     end;
    end;
    mBO.free;
  end;
  mLogs.add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(now)+' End of action');
  mLogs.add(mHorizontalSplitter);
  Success := True;
  LogInfoStr := ''+NxCrLf+mLogs.Text;
end;

procedure CheckMollieOrderPayment(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mHorizontalSplitter, mToken:string;
 mList, mLogs:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mPaymentJSON:TJSONSuperObject;
begin
  mHorizontalSplitter:=GetHorizontalSplitter(50);
  mList:=TStringList.Create;
  mLogs:=TStringList.Create;
  mLogs.add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(now)+' Start of action');
  mLogs.add(mHorizontalSplitter);
  OS.SQLSelect('Select id from receivedorders where docqueue_id='+QuotedStr(cMQ_RO_DocQueue_ID_OPDS)+' and X_PaymentState=0 and not(X_paymentid='+Quotedstr('')+')', mList);
  if mList.count>0 then begin
    mBO:=OS.CreateObject(Class_ReceivedOrder);
    for i:=0 to mList.count-1 do begin
     try
      mBO.Load(mlist.Strings[i],nil);
      mLogs.Add(DateTimeToStr(now)+' '+mBO.DisplayName);
      mPaymentJSON:=API_GET_Mollie(OS,mBo.GetFieldValueAsString('X_paymentid'));
      mLogs.add(DateTimeToStr(now)+
                ' Mollie Amount: '+NxFloatToIBStr(mPaymentJSON.D['amount.value']/100)+
                '   AbraGen Amount: '+NxFloatToIBStr(mbo.GetFieldValueAsFloat('Amount'))+
                '   Status: '+mPaymentJSON.S['status']);
      if mPaymentJSON.S['status']='paid' then begin
       if ((mPaymentJSON.D['amount.value']/100)=mbo.GetFieldValueAsFloat('Amount')) then
         mbo.SetFieldValueAsInteger('X_PaymentState',1) else
         mbo.SetFieldValueAsInteger('X_PaymentState',2);
       if mBO.NeedSave then mBo.save;
      end;
     except
      CFxLog.SaveLog(NxCreateContext(OS), 'MQ_Log', 'Except Platba '+mBo.DisplayName, ExceptionMessage , ltScripting, Now);
     end;
    end;
    mBO.free;
  end;
  mLogs.add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(now)+' End of action');
  mLogs.add(mHorizontalSplitter);
  Success := True;
  LogInfoStr := ''+NxCrLf+mLogs.Text;
end;


function GetHorizontalSplitter(aLength: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to aLength do
    Result := Result + '─';
end;

function API_GET_Mollie(var aOS:TNxCustomObjectSpace;var aURL:string): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mToken: string;
begin
  try
    if not AOS.ReadFromSecureStore('Mollie_Token', mToken) then
     RaiseException('V bezpečném úložišti nebyl nalezen klíč Mollie_Token.');
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', cURLMollie + AURL);
    mWinHTTP.SetRequestHeader('Accept', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization', 'Bearer '+mToken);
    mWinHTTP.Send();
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then ShowMessage('Při GET dotazu do Mollie nastala neočekávaná chyba: '+ExceptionMessage);
  end;
end;


function API_GET(var aOS:TNxCustomObjectSpace;var aURL, aToken:string): TJSONSuperObject;
var
  mWinHTTP: Variant;
  mRequest: string;
begin
  try

    if NxIsBlank(aToken) then
      exit;
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('GET', cURLGoPay + AURL);
    mWinHTTP.SetRequestHeader('Accept', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization', 'Bearer '+aToken);
    mWinHTTP.Send();
    Result := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
  except
    if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then ShowMessage('Při GET dotazu do GoPay nastala neočekávaná chyba: '+ExceptionMessage);
  end;
end;

function GetToken(var aOS:TNxCustomObjectSpace;): string;
var
  mWinHTTP: Variant;
  mJson: TJSONSuperObject;
  mToken,mRequest, mLogin, mPass, mAuthorization: string;
begin
  try
    if not AOS.ReadFromSecureStore('GoPay_ClientID', mLogin) then
     RaiseException('V bezpečném úložišti nebyl nalezen klíč GoPay_ClientID.');
    if not AOS.ReadFromSecureStore('GoPay_ClientSecret', mPass) then
     RaiseException('V bezpečném úložišti nebyl nalezen klíč GoPay_ClientSecret.');
    mAuthorization:=EncodeBase64(TEncoding.UTF8.GetBytes(mLogin+':'+mPass));
    mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
    mWinHTTP.Open('POST', cURLGoPay + '/oauth2/token');
    mWinHTTP.SetRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    mWinHTTP.SetRequestHeader('Accept', 'application/json');
    mWinHTTP.SetRequestHeader('Authorization','Basic '+mAuthorization);
    mRequest := mRequest + 'grant_type=' + 'client_credentials' + '&';
    mRequest := mRequest + 'scope=' + 'payment-all';
    mWinHTTP.Send(mRequest);
    if mWinHTTP.Status <> 200 then begin    //kód <> 200 = dotaz vůbec neprošel
      //CFxLog.SaveLog(NxCreateContext(aOS), 'MQ_Log', 'pokus', 'Nebylo možné vygenerovat přístupový token: ' + IntToStr(mWinHTTP.Status) +': '+ mWinHTTP.StatusText + ' '+mWinHTTP.ResponseText+NxCrLf+mAuthorization+NxCrLf+mLogin+':'+mPass, ltScripting, Now);
      if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then ShowMessage('Nebylo možné vygenerovat přístupový token: ' + IntToStr(mWinHTTP.Status) +': '+ mWinHTTP.StatusText + ' '+mWinHTTP.ResponseText);
    end
    else begin
      mJson := TJSONSuperObject.ParseString(mWinHTTP.ResponseText, True);
      mToken := mJSon.S['access_token'];
      Result:= mToken;
    end;
  except
    if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then ShowMessage('Nastala neočekávaná chyba při získávání tokenu: '+ExceptionMessage);
  end;
end;


begin
end.
