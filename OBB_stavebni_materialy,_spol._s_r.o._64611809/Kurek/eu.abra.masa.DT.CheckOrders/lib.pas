procedure  CheckPaymentFromOxy(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mOrderList:TStringList;
 i:integer;
 mOtherIncome_ID, mIssuedDInvoice_ID:string;
 mIDIBO, mOIRowBO, mOIBO, mUserXLink, mROBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  mOrderList:=TStringList.create;
  OS.SqlSelect('select ro.id from receivedorders ro left join issueddinvoices idi on idi.receivedorder_id=ro.id where ro.x_comgate=''A'' and ro.amount=idi.amount and ro.amount=ro.X_ComgatepaidAmount and idi.paidamount=0',mOrderList);
  if mOrderList.count>0 then begin
    for i:=0 to mOrderList.count-1 do begin
       mOtherIncome_ID:=os.SQLSelectFirstAsString('select destination_id from UserXLinks where source_id='+QuotedStr(mOrderList.Strings[i])+
                                     ' and sourceCLSID='+QuotedStr(Class_ReceivedOrder)+
                                     ' and destinationCLSID='+QuotedStr(Class_OtherIncome),'');
       if NxIsEmptyOID(mOtherIncome_ID) then begin
          mIssuedDInvoice_ID:=OS.SQLSelectFirstAsString('Select id from issueddinvoices where receivedorder_id='+QuotedStr(mOrderList.Strings[i]),'');
          if not(NxIsEmptyOID(mIssuedDInvoice_ID)) then begin
            mIDIBO:=OS.CreateObject(Class_IssuedDepositInvoice);
            mIDIBO.Load(mIssuedDInvoice_ID,nil);
            mROBO:=OS.CreateObject(Class_ReceivedOrder);
            mROBO.Load(mOrderList.strings[i],nil);
            mOIBO:=OS.CreateObject(Class_OtherIncome);
            mOIBO.new;
            mOIBO.prefill;
            mOIBO.SetFieldValueAsString('DocQueue_ID','~000000001');   //řada dokladu OSP
            mOIBO.SetFieldValueAsString('Firm_ID',mIDIBO.GetFieldValueAsString('Firm_ID'));
            if mROBO.GetFieldValueAsDateTime('X_ComgateDate')>0 then
             mOIBO.SetFieldValueAsDateTime('DocDate$Date',mROBO.GetFieldValueAsDateTime('X_ComgateDate'));
            mOIBO.SetFieldValueAsBoolean('VATDocument',false);
            mOIBO.SetFieldValueAsBoolean('ElectronicPayment',True);
            mOIBO.SetFieldValueAsString('Description', 'Zaplacení '+mIDIBO.DisplayName);
            mOIBO.SetFieldValueAsString('PDocumentType','10');
            mOIBO.SetFieldValueAsString('PDocument_ID',mIDIBO.OID);
            mOIBO.SetFieldValueAsString('VarSymbol',mIDIBO.GetFieldValueAsString('VarSymbol'));
            mRows:=mOIBO.GetLoadedCollectionMonikerForFieldCode(mOIBO.GetFieldCode('Rows'));
            mOIRowBO:=mRows.AddNewObject;
            mOIRowBO.Prefill;
            mOIRowBO.SetFieldValueAsString('Text','Zaplacení '+mIDIBO.DisplayName);
            mOIRowBO.SetFieldValueAsFloat('TAmount',mIDIBO.GetFieldValueAsFloat('Amount'));
            mOIRowBO.SetFieldValueAsString('Division_ID',mIDIBO.GetLoadedCollectionMonikerForFieldCode(mIDIBO.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Division_ID'));
            mOIBO.save;
            mUserXLink:=OS.CreateObject(Class_UserXLink);
            mUserXLink.New;
            mUserXLink.Prefill;
            mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ReceivedOrder);
            mUserXLink.SetFieldValueAsString('Source_ID', mOrderList.strings[i]);
            mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_OtherIncome);
            mUserXLink.SetFieldValueAsString('Destination_ID', moibo.OID);
            mUserXLink.SetFieldValueAsString('Description', 'Zaplacení '+mIDIBO.DisplayName);
            mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
            mUserXLink.Save;
            mUserXLink.free;
            mOIBO.free;
            mIDIBO.free;
          end;
       end;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

procedure  CheckPaymentFromOxyNotComplPay(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mOrderList:TStringList;
 mROBO:TNxCustomBusinessObject;
 i:integer;
 mMessage:string;
begin
 mOrderList:=TStringList.create;
 OS.SqlSelect('select ro.id from receivedorders ro left join issueddinvoices idi on idi.receivedorder_id=ro.id where ro.X_ComgateChecked=''N'' and ro.x_comgate=''A'' and ro.amount=idi.amount and not(ro.amount=ro.X_ComgatepaidAmount) and ro.X_ComgatepaidAmount>0 and idi.paidamount=0',mOrderList);
  if mOrderList.count>0 then begin
    for i:=0 to mOrderList.count-1 do begin
      mROBO:=OS.CreateObject(Class_ReceivedOrder);
      mROBO.Load(mOrderList.strings[i],nil);
      mMessage:='Částka úhrady Comgate , kterou Oxy zapsalo do Abry , neodpovídá částce zapsané na OPE v Abře. Objednávka tedy nebyla uhrazena automaticky a je nutno ji dořešit a uhradit individuálně. ( do úplného uhrazení v Abře nebude vygenerován PIN k vyzvednutí, ani vystaven DZV.) '+#13#10+' platba z comgate je vec výši '+FloatToStr(mROBO.GetFieldValueAsFloat('X_ComgatepaidAmount'))+' objednávka je ve výši '+FloatToStr(mROBO.GetFieldValueAsFloat('Amount'))
                +#13#10+' id platby z ComGate '+mROBO.GetFieldValueAsString('X_Comgate_ID')+'  datum platby '+DateToStr(mROBO.GetFieldValueAsDateTime('X_ComgateDate')) ;
        SendInternalMail(OS,'ondrej.slosar@obb.cz','info@nadum.cz','',
                        'Nesoulad uhrazené částky Comgate x Objednávka v Abře '+mROBO.DisplayName,mMessage,
                        '',mROBO.GetFieldValueAsString('Firm_ID'),'#000000001','', mROBO.OID);
      mROBO.SetFieldValueAsBoolean('X_ComgateChecked',True);
      mROBO.save;
      mROBO.free;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String; ABody:String; AAtachement:String;
                           AFirm_ID:String; ADivision_ID:String; ABusTransaction_ID:String; aOrder_ID:string;);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
  mUserXLink:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','#000000001');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusTransaction_ID',ABusTransaction_ID);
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
     if not(NxIsEmptyOID(aOrder_ID)) then begin
            mUserXLink:=AOS.CreateObject(Class_UserXLink);
            mUserXLink.New;
            mUserXLink.Prefill;
            mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ReceivedOrder);
            mUserXLink.SetFieldValueAsString('Source_ID', aOrder_ID);
            mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_EmailSent);
            mUserXLink.SetFieldValueAsString('Destination_ID', mMailBO.OID);
            mUserXLink.SetFieldValueAsString('Description', ASubject);
            mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
            mUserXLink.Save;
            mUserXLink.free;

     end;
     mMailBO.free;

  end;
end;


begin
end.