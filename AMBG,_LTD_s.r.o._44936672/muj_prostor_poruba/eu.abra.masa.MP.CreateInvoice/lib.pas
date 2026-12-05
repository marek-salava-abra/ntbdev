procedure  CreateInvoice(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mBOList, mPrintList, mInvoiceList:tstringlist;
 mCurrentBO:TNxCustomBusinessObject;
 i, mCount:integer;
 mPrice:Extended;
 mInvoiceBO, mInvoiceRowBO, mTextBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mFileName:string;
 mFirmMail, mSubject, mBody, mMena, mMessage:string;
begin
  mBOList:=TStringList.Create;
  mInvoiceList:=TStringList.create;
  OS.SQLSelect('Select id from busorders where hidden=''N'' and X_invoiceday='+inttostr(NxExtractDay(date))+' and date$date<='+inttostr(trunc(date))+
     ' and (PlannedEndDate$DATE=0 or PlannedEndDate$DATE>'+inttostr(trunc(date))+')',mBOList);
  mCount:=os.SQLSelectFirstAsInteger('Select count(id) from busorders where hidden=''N'' and date$date<='+inttostr(trunc(date))+
     ' and (PlannedEndDate$DATE=0 or PlannedEndDate$DATE>'+inttostr(trunc(date))+')',0);
  mMessage:='Select id from busorders where hidden=''N'' and X_invoiceday='+inttostr(NxExtractDay(date));
  if mBOList.count>0 then begin
    mTextBO:= OS.CreateObject('DCHDUXZ0S3RO1DVWDVB0PD51U0');
    mTextBO.Load('~30000010R', nil);
    for i:=0 to mBOList.Count-1 do begin
       mBody:=mTextBO.GetFieldValueAsString('X_note');
       mCurrentBO:=OS.CreateObject(Class_BusOrder);
       mCurrentBO.Load(mBOList.Strings[i],nil);
       mPrice:=NxEvalObjectExprAsFloatDef(mCurrentBO,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
       + QuotedStr(mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.X_StoreCard_ID')) + ','+
        Quotedstr('~300000001')+', '+Quotedstr(mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.X_StoreCard_ID.MainUnitCode'))+
        ',true,'+QuotedStr('0000CZK000')+','+inttostr(trunc(date))+')',0);
       mMessage:=mMessage+#13#10+'Zakázka '+mCurrentBO.GetFieldValueAsString('Code')+' datum ' +FormatDateTime('dd.mm.yyyy',date)+' cena '+FloatToStr(mprice);
       if mPrice>0 then begin
           mInvoiceBO:=OS.CreateObject(Class_IssuedInvoice);
           mInvoiceBO.new;
           mInvoiceBO.prefill;
           minvoicebo.SetFieldValueAsString('DocQueue_ID','Q200000301');
           mInvoiceBO.SetFieldvalueasString('Firm_ID',mCurrentBO.GetFieldValueAsString('Firm_ID'));
           mInvoiceBO.SetFieldValueAsString('VarSymbol',mCurrentBO.GetFieldValueAsString('Code'));
           mInvoiceBO.SetFieldValueAsString('BankAccount_ID',mCurrentBO.GetFieldValueAsString('X_BankAccount_ID'));
           mInvoiceBO.SetFieldValueAsString('PaymentType_ID',mCurrentBO.GetFieldValueAsString('X_PaymentType_ID'));
           mRows:=mInvoiceBO.GetLoadedCollectionMonikerForFieldCode(mInvoiceBO.GetFieldcode('Rows'));
           mInvoiceRowBO:=mRows.AddNewObject;
           minvoiceRowBO.Prefill;
           mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
           mInvoiceRowBO.SetFieldValueAsString('Text','Nájemné za '+FormatDateTime('mmmm yyyy',Date)+' pro předmět nájmu '+mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.Code')+' '+mCurrentBO.GetFieldValueAsString('X_RentedSpace_ID.X_StoreCard_ID.Name'));
           mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mPrice);
           mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
           mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
           mInvoiceRowBO.SetFieldValueAsString('IncomeType_ID','2000000301');
           if mCurrentBO.GetFieldValueAsFloat('X_ServiceFee')>0 then begin
             mInvoiceRowBO:=mRows.AddNewObject;
             minvoiceRowBO.Prefill;
             mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
             mInvoiceRowBO.SetFieldValueAsString('Text','Pojistné');
             mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mCurrentBO.GetFieldValueAsFloat('X_ServiceFee'));
             mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
             mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
           end;
           if mCurrentBO.GetFieldValueAsFloat('X_DepositEl')>0 then begin
             mInvoiceRowBO:=mRows.AddNewObject;
             minvoiceRowBO.Prefill;
             mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
             mInvoiceRowBO.SetFieldValueAsString('Text','Záloha na elektřinu');
             mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mCurrentBO.GetFieldValueAsFloat('X_DepositEl'));
             mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
             mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
           end;
           if mCurrentBO.GetFieldValueAsFloat('X_DepositTeplo')>0 then begin
             mInvoiceRowBO:=mRows.AddNewObject;
             minvoiceRowBO.Prefill;
             mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
             mInvoiceRowBO.SetFieldValueAsString('Text','Záloha na teplo');
             mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mCurrentBO.GetFieldValueAsFloat('X_DepositTeplo'));
             mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
             mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
           end;
           if mCurrentBO.GetFieldValueAsFloat('X_DepositTeploPlyn')>0 then begin
             mInvoiceRowBO:=mRows.AddNewObject;
             minvoiceRowBO.Prefill;
             mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
             mInvoiceRowBO.SetFieldValueAsString('Text','Záloha na teplo - plyn');
             mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mCurrentBO.GetFieldValueAsFloat('X_DepositTeploPlyn'));
             mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
             mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
           end;
           if mCurrentBO.GetFieldValueAsFloat('X_DepositVodne')>0 then begin
             mInvoiceRowBO:=mRows.AddNewObject;
             minvoiceRowBO.Prefill;
             mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
             mInvoiceRowBO.SetFieldValueAsString('Text','Záloha na vodné');
             mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mCurrentBO.GetFieldValueAsFloat('X_DepositVodne'));
             mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
             mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
           end;
           if mCurrentBO.GetFieldValueAsFloat('X_Internet')>0 then begin
             mInvoiceRowBO:=mRows.AddNewObject;
             minvoiceRowBO.Prefill;
             mInvoiceRowBO.SetFieldValueAsInteger('RowType',1);
             mInvoiceRowBO.SetFieldValueAsString('Text','Poplatek za internet');
             mInvoiceRowBO.SetFieldValueAsFloat('TotalPrice', mCurrentBO.GetFieldValueAsFloat('X_Internet'));
             mInvoiceRowBO.SetFieldValueAsString('BusOrder_ID',mCurrentBO.OID);
             mInvoiceRowBO.SetFieldValueAsString('Division_ID',mcurrentBO.GetFieldValueAsString('Division_ID'));
           end;
           minvoiceBO.save;
           mInvoiceList.Add(mInvoiceBO.DisplayName);
           mPrintList:=Tstringlist.create;
           mPrintList.Add(mInvoiceBO.OID);
           mSubject:='Můj prostor Poruba s.r.o. '+'- Faktura za '+FormatDateTime('mmmm yyyy',Date);
           //mBody:='Test BODY';
           mMena:= minvoiceBO.GetFieldValueAsString('Currency_ID.Symbol');

                      mBody:= NxSearchReplace(mBody, '#CISLOFAKTURY#',    minvoiceBO.DisplayName,[srAll]);
                      mBody:= NxSearchReplace(mBody, '#VARSYMBOL#',       minvoiceBO.GetFieldValueAsString('VarSymbol'), [srAll]);
                      mBody:= NxSearchReplace(mBody, '#DATUM_VYSTAVENI#',  DateToStr(minvoiceBO.GetFieldValueAsDateTime('DocDate$Date')), [srAll]);
                      mBody:= NxSearchReplace(mBody, '#DATUM_SPLATNOSTI#', DateToStr(minvoiceBO.GetFieldValueAsDateTime('DueDate$Date')), [srAll]);
                      mBody:= NxSearchReplace(mBody, '#CASTKA_MENA#',     NxFormatNumeric('0.00,', minvoiceBO.GetFieldValueAsFloat('Amount')) + ' ' + mMena, [srAll]);


           mFileName:=NxSearchReplace(mInvoiceBO.DisplayName,'/','-',[srall]);
           CFxReportManager.PrintByIDs(NxCreateContext_1(minvoiceBO), mPrintList, GetDynSource(OS,'~300000001'), '~300000001',
              rtoFile, pekPDF, NxGetTempDir, mFileName + '.pdf');
           mPrintList.Free;
           mFirmMail:=mCurrentBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
           SendInternalMail(OS, mFirmMail,'','',
                               mSubject,mBody,
                               NxGetTempdir+'\'+mFileName+ '.pdf',minvoiceBO.GetFieldValueAsString('Firm_ID'),mcurrentBO.GetFieldValueAsString('Division_ID'),
                               mcurrentBO.OID, '','','');
           DeleteFile(NxGetTempdir+'\'+mFileName);
           mInvoiceBO.free;
       end;
    end;
  end;
  Success := True;
  LogInfoStr := mMessage+#13#10+'Počet aktivních zakázek: '+IntToStr(mcount)+#13#10+'Založil jsem '+IntToStr(mInvoiceList.count)+' faktur'+#13#10+'Jejich seznam: '+mInvoiceList.DelimitedText;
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


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
        ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string; aTo2,aTo3:string;);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','~300000001');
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
     {if not(aTo2='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',aTo2);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     end;
     if not(aTo3='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',aTo3);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     end;  }
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;




     mMailBO.Save;
     mMailBO.free;

  end;
end;

begin
end.