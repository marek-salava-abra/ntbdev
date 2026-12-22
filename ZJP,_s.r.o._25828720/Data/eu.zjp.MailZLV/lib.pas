procedure CheckZLV(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mZLVList:TStringList;
 i:integer;
 mBO, mROBO:TNxCustomBusinessObject;
 mTO:string;
begin
  mZLVList:=TStringList.Create;
  OS.SQLSelect(format('SELECT A.ID FROM IssuedDInvoices A WHERE A.X_EmailSent=''N'' and not(A.ReceivedOrder_ID is null) and ( A.Amount  = A.PaidAmount OR (((A.Amount>=0) and (A.Amount  < A.PaidAmount)) or ((A.Amount <0) and (A.Amount  > A.PaidAmount)))) '+
                      ' AND (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= %s) and (PFD.DocDate$DATE < %s) and PFD.PDocumentType = ''10'' and PFD.PDocument_ID = A.ID)) ',[IntToStr(Trunc(Date-7)), IntToStr(Trunc(Date))]),mZLVList);
  if mZLVList.Count>0 then begin
    for i:=0 to mZLVList.count-1 do begin
      mBO:=OS.CreateObject(Class_IssuedDepositInvoice);
      mBO.Load(mZLVList.Strings[i],nil);
      mTO:=mBO.GetFieldValueAsString('ReceivedOrder_ID.CreatedBy_ID.Address_ID.Email');
      if NxIsValidEMail(mTO,False) then begin
         mROBO:=OS.CreateObject(Class_ReceivedOrder);
         mROBO.Load(mBO.GetFieldValueAsString('ReceivedOrder_ID'),nil);
         SendInternalMail(OS,mTO,'','',
                           'Zaplacen zálohový list '+mbo.DisplayName+' z objednávky '+mROBO.DisplayName ,'Byl zaplacen zálohový list pr firmu '+mrobo.GetFieldValueAsString('Firm_ID.Name'),'', mBO.GetFieldValueAsString('Firm_ID'),
                           '1000000101','','1000000101');
         mbo.SetFieldValueAsBoolean('X_EmailSent',True);
         mBO.save;
         mROBO.Free;
      end;
      mbo.free;
    end;
  end;
  Success := True;
  LogInfoStr := ''+IntToStr(mZLVList.count);
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String;
                           ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusTransaction_ID:String; aAccount_ID:string);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID',aAccount_ID);
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailBO.SetFieldValueAsString('BodySavedAs','0');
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
      TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;



     mMailBO.Save;
     mMailBO.free;

  end;
end;



begin
end.

begin
end.