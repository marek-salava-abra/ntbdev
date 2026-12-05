procedure CheckPaidZLV(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mLog, mUsers, mZLVList:TStringList;
 mBO:TNxCustomBusinessObject;
 i,j:integer;
 mTo, mMessage, mFirm_ID:string;
begin
  mLog:=TStringList.Create;
  mLog.add(DateTimeToStr(Now)+' - Začátek kontroly');
  mUsers:=TStringList.Create;
  OS.SQLSelect('SELECT Distinct(A.createdby_id) FROM IssuedDInvoices A '+
               ' WHERE (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= '+IntToStr(trunc(date-7))+') and '+
               ' (PFD.DocDate$DATE < '+IntToStr(Trunc(Date+1))+') and PFD.PDocumentType = '+Quotedstr('10')+
               ' and PFD.PDocument_ID = A.ID)) and X_EmailSent='+QuotedStr('N'),mUsers);
  if mUsers.count>0 then begin
    mLog.add(DateTimeToStr(Now)+' - Nalezeny záznamy '+IntToStr(mUsers.Count)+'  a jejich ID '+mUsers.DelimitedText);
    for i:=0 to mUsers.Count-1 do begin
       mTO:='';
       mMessage:='Zaplacené zálohové listy';
       mFirm_ID:='';
       mZLVList:=TStringList.create;
       mZLVList.Clear;
       OS.SQLSelect('SELECT A.id FROM IssuedDInvoices A '+
               ' WHERE (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= '+IntToStr(trunc(date-7))+') and '+
               ' (PFD.DocDate$DATE < '+IntToStr(Trunc(Date+1))+') and PFD.PDocumentType = '+Quotedstr('10')+
               ' and PFD.PDocument_ID = A.ID)) and X_EmailSent='+QuotedStr('N')+' and CreatedBy_ID='+QuotedStr(mUsers.Strings[i]),mZLVList);
       mLog.add(DateTimeToStr(Now)+' - Pro ID '+mUsers.Strings[i]+' nalezeny záznamy '+IntToStr(mZLVList.Count)+'  a jejich ID '+mZLVList.DelimitedText);
       for j:=0 to mZLVList.count-1 do begin
          mBO:=OS.CreateObject(Class_IssuedDepositInvoice);
          mbo.Load(mZLVList.Strings[j],nil);
          if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=mBO.GetFieldValueAsString('Firm_ID');
          if NxIsBlank(mTO) then begin
           mTo:=mbo.GetFieldValueAsString('CreatedBy_ID.Address_ID.Email');
           mLog.Add(DateTimeToStr(Now)+' - Cílový email '+mTo);
          end;
          mMessage:=mMessage+#13#10+mbo.DisplayName+'  '+mbo.GetFieldValueAsString('Firm_ID.name');
          mbo.SetFieldValueAsBoolean('X_EmailSent',True);
          mbo.save;
          mbo.free;
       end;
       mLog.add(DateTimeToStr(Now)+' - Zde odešleme mail, jeho text bude '+mMessage);
       SendInternalMail(OS,mto,'Zaplacené ZLV',mMessage,mFirm_ID);
    end;
  end;
  mLog.add(DateTimeToStr(Now)+' - Konec kontroly');
  Success := True;
  LogInfoStr := 'Výsledek'+#13#10+mLog.Text;
end;


function SendInternalMail(var mObjectSpace: TNxCustomObjectSpace;var  mTo, mSubject, mBody, mFirm_ID: String): string;

var
  mMailBO: TNxCustomBusinessObject;
  mMRecipients: TNxCustomBusinessMonikerCollection;
  mMailRecipient: TNxCustomBusinessObject;

begin
  if not(mTo = '') then
    begin
      mMailBO:= mObjectSpace.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
      mMailBO.New();
      mMailBO.Prefill();
      mMailBO.SetFieldValueAsString('EmailAccount_ID', '1000000101');
      mMailBO.SetFieldValueAsString('Subject', mSubject);
      mMailbo.SetFieldValueAsInteger('SentState', 1);
      mMailBO.SetFieldValueAsString('Body', mBody);
      mMailBO.SetFieldValueAsInteger('BodySavedAs', 0);
      mMailBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
      mMailBO.SetFieldValueAsString('Division_ID', '1000000101');
      mMRecipients:= mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

      mMailRecipient:= mMRecipients.AddNewObject();
      mMailRecipient.SetFieldValueAsString('Email', mTo);
      mMailRecipient.SetFieldValueAsInteger('EmailType', 0);

      mMailBO.save;
      mMailBO.free;
    end;
end;

begin
end.