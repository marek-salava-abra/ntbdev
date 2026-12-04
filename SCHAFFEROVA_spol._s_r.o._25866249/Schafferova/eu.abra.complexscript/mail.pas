
function SendInterlMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:TStringList; ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String) : TNxOID;
Var
  mMailBO:TNxCustomBusinessObject;
  mMAttachements, mMRecipients:TNxCustomBusinessMonikerCollection;
  mMAttachement,mMailRecipient:TNxCustomBusinessObject;
  i:integer;


begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',0);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMailBO.SetFieldValueAsString('EmailAccount_ID','2200000101');
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if abcc.count>0 then begin
     for i:=0 to ABCC.count-1 do begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC.Strings[i]);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;
     end;
     if not(AAtachement='') then begin
      TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;
     mMailBO.Save;
     Result := mMailbo.oid;
     mMailBO.free;
  end;
end;

begin
end.