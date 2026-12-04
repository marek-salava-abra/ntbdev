uses 'eu.vpo.crmmail.fce', 'eu.vpo.constants.const';

function POST_SendEmail(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mBO:TNxCustomBusinessObject;
 mSubject, mBody, mTo, mCCto, mInternalBody:string;
 mMailText, mUserBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mIDList:TStringList;
 fName,mZamereniFile, fName2:string;
 mMontazniListFile, mPredavaciProtokolFile, mPrehledPrvkuFile, mPrehledPrvkuFilePVC, mPrehledPrvkuFileAL, mPrehledPrvkuFileEURO:string;
 madresar:string;
 mMontazniList, mPredavaciProtokol,mZamereni,mPrehledPrvku:boolean;
begin
 Result := TJSONSuperObject.Create;
 try
 if NxIsEmptyOID(AInput.S['crmactivit_id']) then Result.S['result'] := 'Prázdné pole crmactivit_id ';
 if NxIsEmptyOID(AInput.S['genUserId']) then Result.S['result'] := 'Prázdné pole genUserId ';
 if not(NxIsEmptyOID(AInput.S['genUserId'])) and not(NxIsEmptyOID(AInput.S['crmactivit_id'])) then begin
     mOS := AContext.GetObjectSpace;
     mBO := mOS.CreateObject(Class_CRMActivity);
     mBO.Load(AInput.S['crmactivit_id'], nil);
     mSubject:=TEncoding.UTF8.GetString(DecodeBase64(AInput.S['subject']));
     mInternalBody:= TEncoding.UTF8.GetString(DecodeBase64(AInput.S['body']));
     mMontazniList:=True;
     mPredavaciProtokol:=True;
     mZamereni:=True;
     mPrehledPrvku:=True;
     mMailText:=mos.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
     mMailText.load('82M3700101',nil);
     mUserBO:=mOs.CreateObject(Class_SecurityUser);
     mUserBO.Load(AInput.S['genUserId'],nil);
     mTo:= AInput.S['email'];
     //mTO:=mbo.GetFieldValueAsString('SolverRole_ID.X_Mail_Mont_Skupiny');
     //mSubject:=NxSearchReplace(mMailText.GetFieldValueAsString('X_Mail_Subject'),'#BusOrderCode#',mbo.GetFieldValueAsString('BusOrder_ID.Code'),[srall]);
     mBody:=mMailText.GetFieldValueAsString('X_Note');
     mBody:=NxSearchReplace(mBody,'#BusOrderCode#',mbo.GetFieldValueAsString('BusOrder_ID.Code'),[srall]);
     mBody:=NxSearchReplace(mBody, '#email#',mUserBO.GetFieldValueAsString('Address_ID.Email'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Telefon2#',mUserBO.GetFieldValueAsString('Address_ID.PhoneNumber2'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Telefon1#',mUserBO.GetFieldValueAsString('Address_ID.PhoneNumber1'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Ulice#',mUserBO.GetFieldValueAsString('Address_ID.Street'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#PSC#',mUserBO.GetFieldValueAsString('Address_ID.PostCode'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Mesto#',mUserBO.GetFieldValueAsString('Address_ID.City'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#UserName#',mUserBO.GetFieldValueAsString('Name'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#Location#',mUserBO.GetFieldValueAsString('Address_ID.Location'),[srAll]);
     mBody:=NxSearchReplace(mBody, '#text#', mInternalBody,[srAll]);
     mCCto:= AInput.S['emailbc'];
          mIDList:=TStringList.create;
          mIDList.Add(mBO.OID);
          fname:=NxSearchReplace(mBO.DisplayName,'/','-',[srall])+'.pdf';
          fName2:=NxSearchReplace('PPM_'+mBO.DisplayName,'/','-',[srall])+'.pdf';
          mZamereniFile:='';
          mPrehledPrvkuFile:='';
          mMontazniListFile:='';
          mPredavaciProtokolFile:='';
          mPrehledPrvkuFilePVC:='';
          mPrehledPrvkuFileAL:='';
          mPrehledPrvkuFileEURO:='';
          mAdresar:=Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky', NxLeft(mbo.GetFieldValueAsString('BusOrder_ID.Code'),2),'20'+NxRight(NxLeft(mbo.GetFieldValueAsString('BusOrder_ID.Code'),4),2),NxLeft(mbo.GetFieldValueAsString('BusOrder_ID.Code'),7)]);
          if AInput.B['prehledp'] then begin
            if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED.pdf') then mPrehledPrvkuFile:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED.pdf');
            if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-PVC.pdf') then mPrehledPrvkuFilePVC:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-PVC.pdf');
            if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-AL.pdf') then mPrehledPrvkuFileAL:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-AL.pdf');
            if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-EURO.pdf') then mPrehledPrvkuFileEURO:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-PREHLED-EURO.pdf');
          end;
          if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-ZAMERENI.pdf') then mZamereniFile:=(mAdresar+'\'+mbo.GetFieldValueAsString('BusOrder_ID.Code')+'-ZAMERENI.pdf');
          if mMontazniList then begin
            CFxReportManager.PrintByIDs(NxCreateContext_1(mBO),mIDList,GetdynSource(mbo.objectspace,'1PJ0000101'),'1PJ0000101',rtoFile,pekPDF,NxGetTempDir,fName);
            mMontazniListFile:=NxGetTempDir+'\'+fName;
          end;
          if AInput.B['predavacip'] then begin
            CFxReportManager.PrintByIDs(NxCreateContext_1(mBO),mIDList,GetdynSource(mbo.objectspace,'1P42000101'),'1P42000101',rtoFile,pekPDF,NxGetTempDir,fName2);
            mPredavaciProtokolFile:=NxGetTempDir+'\'+fName2;
          end;
          SendInternalMail(mOS, mTO,'',mCCto,
                         mSubject,mBody,
                         '',mBO.GetFieldValueAsString('Firm_ID'),mbo.GetFieldValueAsString('Division_ID'),
                         mbo.getfieldvalueasstring('BusOrder_id'),
                         mZamereniFile,mMontazniListFile, mPredavaciProtokolFile, mPrehledPrvkuFile, mPrehledPrvkuFilePVC, mPrehledPrvkuFileAL, mPrehledPrvkuFileEURO,''{mUserBO.GetFieldValueAsString('Address_ID.Email')});
          midlist.Free;

     mMailText.Free;
     mBO.SetFieldValueAsDateTime('X_DateSend',Now);
     mBO.SetFieldValueAsString('X_SentTo',mTo);
     mbo.save;
   Result.S['result'] := 'email odeslán';
   end;
   Except
    Result.S['result'] := ExceptionMessage;
   end;
end;

function POST_Holiday(AContext: TNXContext; ABody: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mBO:TNxCustomBusinessObject;
 mRole_ID:string;
 mDateFrom, mDateTo:Extended;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mDays,i,k:integer;
begin
     Result := TJSONSuperObject.Create;
     mRole_ID:=ABody.S['role_id'];
     mDateFrom:=ABody.D['datefrom'];
     mDateTo:=ABody.D['dateto'];
     mDays:=Trunc(mDateTo)-Trunc(mDateFrom);
     mOS := AContext.GetObjectSpace;

        mBO:=mos.CreateObject(Class_CRMActivity);
        mBO.New;
        mbo.Prefill;
        mbo.SetFieldValueAsString('ActivityArea_ID','1000000101');
        mbo.SetFieldValueAsString('ActivityType_ID','1000000101');
        mbo.SetFieldValueAsString('ActQueue_id','1700000101');
        mbo.SetFieldValueAsString('SolverRole_ID',mRole_ID);
        //mBo.SetFieldValueAsString('Subject','mdays: '+IntToStr(mDays)+' mdateto: '+FloatToStr(mDateTo)+' mdatefrom: '+FloatToStr(mDateFrom));
        mbo.SetFieldValueAsDateTime('SheduledStart$DATE',trunc(mDateFrom)+i+(8/24));
        mbo.SetFieldValueAsDateTime('SheduledEnd$DATE',trunc(mdateto)+i+(16/24));
        mbo.save;
        mbo.free;

     //NxShowSimpleMessage(IntToStr(mDays),mSite);
     {for i:=0 to mDays do begin
      if not((DayOfWeek(mDateFrom+i)=1) or (DayOfWeek(mDateFrom+i)=7)) then begin
        mBO:=mos.CreateObject(Class_CRMActivity);
        mBO.New;
        mbo.Prefill;
        mbo.SetFieldValueAsString('ActivityArea_ID','1000000101');
        mbo.SetFieldValueAsString('ActivityType_ID','1000000101');
        mbo.SetFieldValueAsString('ActQueue_id','1700000101');
        mbo.SetFieldValueAsString('SolverRole_ID',mRole_ID);
        //mBo.SetFieldValueAsString('Subject','mdays: '+IntToStr(mDays)+' mdateto: '+FloatToStr(mDateTo)+' mdatefrom: '+FloatToStr(mDateFrom));
        mbo.SetFieldValueAsDateTime('SheduledStart$DATE',trunc(mDateFrom)+i+(8/24));
        mbo.SetFieldValueAsDateTime('SheduledEnd$DATE',trunc(mDateFrom)+i+(16/24));
        mbo.save;
        mbo.free;
        k:=k+1;
       end;
      end;  }
 Result.S['result'] := 'dovolené hotovy';
end;


function POST_Recalculate(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mBO, mCurrBO,mSCBO,mOrderBO,mOrderRowBO,mGlobDataBO:TNxCustomBusinessObject;
 mList:TStringList;
 mID,mStoreCard_ID,mOrder_ID:string;
 mPriceMOPR:boolean;
 mOS:TNxCustomObjectSpace;
 i,k:integer;
 mPrice:extended;
 mRows:TNxCustomBusinessMonikerCollection;
 mKoef1:Extended;
begin
 Result := TJSONSuperObject.Create;
        mList:=TStringList.Create;
        mID:=AInput.S['crmactivity_id'];
        mOS:=AContext.GetObjectSpace;
        mGlobDataBO:=mOS.CreateObject('54UQK50OEKGOJBINOV1U5OYSGK');
        mGlobDataBO.load('1W10000101',nil);
        mKoef1:=mGlobDataBO.GetFieldValueAsFloat('U_koef_prefakturace_rea');
        mGlobDataBO.free;
        mCurrBO:=mos.CreateObject(Class_CRMActivity);
        mCurrBO.load(mID,nil);
        AContext.SQLSelect(format('Select id from defrolldata where clsid=''PQQWVZ0ZBST455PE3KQYYZRDCG'' and X_Activity_ID=''%s'' ',[mID]),mlist);
        if mlist.Count>0 then begin
        for i:=0 to mlist.Count-1 do begin
         mbo:=mOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
         mBO.Load(mlist.strings[i],nil);
         mStoreCard_ID:=GetStoreCard_ID(mbo.ObjectSpace,mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes'));
         mPriceMOPR:=False;
         mbo.SetFieldValueAsFloat('U_Price',NxRoundByValue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='1' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='2' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena2'),ctArithmetic,1));
         if IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='3' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena3'),ctArithmetic,1));
         if not(NxIsEmptyOID(mCurrBO.GetFieldValueAsString('SolverRole_ID.X_PriceDefinition_ID'))) then begin
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           mSCBO:=mbo.ObjectSpace.CreateObject(Class_StoreCard);
           mSCBO.Load(mStoreCard_ID,nil);
           mPrice:=NxEvalObjectExprAsFloatDef(mBO,'NxGetStoreCardUnitPriceDef('+Quotedstr(mCurrBO.GetFieldValueAsString('X_PriceFirm_ID'))+', '+Quotedstr('')+', ' + QuotedStr(mStoreCard_ID) + ','+Quotedstr(mCurrBO.GetFieldValueAsString('SolverRole_ID.X_PriceDefinition_ID'))+', '+Quotedstr(mSCBO.Getfieldvalueasstring('MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
           mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mPrice,ctArithmetic,1));
          end;
         end;
         mbo.SetFieldValueAsFloat('U_Price',Round(mBO.GetFieldValueAsFloat('U_Price')));
         NxScriptingLog.WriteEvent(logInfo,inttostr(i)+' MOPR: '+mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes')+' cena: '+FloatToStr(mbo.GetFieldValueAsFloat('U_Price'))+' OID: '+mbo.oid+' skupina: '+mCurrBO.GetFieldValueAsString('SolverRole_ID.ShortName')+' definice ceny: '+IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena')));
         mbo.SetFieldValueAsDateTime('X_Date_Change',Now);

         if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           mSCBO:=mbo.ObjectSpace.CreateObject(Class_StoreCard);
           mSCBO.Load(mStoreCard_ID,nil);
           mPrice:=NxEvalObjectExprAsFloatDef(mBO,'NxGetStoreCardUnitPriceDef('+Quotedstr(mCurrBO.GetFieldValueAsString('X_PriceFirm_ID'))+', '+Quotedstr('')+', ' + QuotedStr(mStoreCard_ID) + ','+Quotedstr('1100000101')+', '+Quotedstr(mSCBO.Getfieldvalueasstring('MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
           if mPrice=0 then begin
              mOrder_ID:=mbo.ObjectSpace.SQLSelectFirstAsString('Select id from receivedorders where X_Zakazka='+QuotedStr(mCurrBO.GetFieldValueAsString('BusOrder_ID.Code')));
              if not(NxIsEmptyOID(mOrder_ID)) then begin
                mOrderBO:=mbo.ObjectSpace.CreateObject(Class_ReceivedOrder);
                mOrderBO.Load(mOrder_ID,nil);
                mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
                for k:=0 to mrows.CountOfNotDeleted-1 do begin
                  mOrderRowBO:=mRows.BusinessObject[k];
                  if mOrderRowBO.GetFieldValueAsInteger('RowType')=2 then begin
                     if (mOrderRowBO.GetFieldValueAsString('U_Position')=mbo.GetFieldValueAsString('U_Position')) and
                      (mOrderRowBO.GetFieldValueAsString('X_kod_MOPR')=mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes')) then begin
                        mPrice:=mKoef1*mOrderRowBO.GetFieldValueAsFloat('TamountWithoutVAT');
                        mPriceMOPR:=True;
                      end;
                  end;
                end;
                mOrderBO.free;
              end;
           end;
           if mPriceMOPR then mBo.SetFieldValueAsFloat('U_FAPrice',NxRoundByValue(mPrice,ctArithmetic,1)) else
            mBo.SetFieldValueAsFloat('U_FAPrice',NxRoundByValue(mbo.GetFieldValueAsFloat('U_Quantity')*mPrice,ctArithmetic,1));
           mbo.SetFieldValueAsFloat('U_FAPrice',Round(mbo.GetFieldValueAsFloat('U_FAPrice')));
           mscbo.free;
         end;
         if NxIsBlank(mbo.GetFieldValueAsString('Name')) then  mbo.SetFieldValueAsString('Name', mCurrBO.DisplayName);
         //mbo.SetFieldValueAsString('U_SolverName',self.GetFieldValueAsString('SolverRole_ID.Name'));
         mbo.save;

         mbo.free;
        end;
       end;
 Result.S['result'] := 'tady bude result';
end;

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE Code like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


begin
end.