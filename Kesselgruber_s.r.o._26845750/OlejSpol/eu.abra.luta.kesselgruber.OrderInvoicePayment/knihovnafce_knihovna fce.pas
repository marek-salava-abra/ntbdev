procedure SendInternalMail(AOS: TNxCustomObjectSpace; ATo: String; ACC: String; ABCC: String; ASubject: String;
        ABody: String; AAtachement: String; AFirm_ID: String; ADivision_ID: String; ABusOrder_ID: String; AReplyTo: String; aTo2, aTo3: String);
Var
  mMailBO: TNxCustomBusinessObject;
  mMRecipients: TNxCustomBusinessMonikerCollection;
  mMailRecipient: TNxCustomBusinessObject;
begin
  if not(ATO = '') then begin
    mMailBO := AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
    mMailBO.New;
    mMailBO.Prefill;
    mMailBO.SetFieldValueAsString('EmailAccount_ID', '2130000101'); // ID e-mailového účtu
    mMailBO.SetFieldValueAsString('Subject', ASubject); // Předmět e-mailu
    mMailBO.SetFieldValueAsInteger('SentState', 1);
    mMailBO.SetFieldValueAsInteger('BodySavedAs', 1);
    mMailBO.SetFieldValueAsString('Body', ABody); // Tělo e-mailu
    mMailBO.SetFieldValueAsString('Firm_ID', AFirm_ID);
    mMailBO.SetFieldValueAsString('Division_ID', ADivision_ID);
    mMailBO.SetFieldValueAsString('BusOrder_ID', ABusOrder_ID);
    mMailBO.SetFieldValueAsString('ReplyTo', AReplyTo);

    // Přidání příjemců
    mMRecipients := mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

    // Přidání hlavního příjemce
    mMailRecipient := mMRecipients.AddNewObject;
    mMailRecipient.SetFieldValueAsString('Email', ATo);
    mMailRecipient.SetFieldValueAsInteger('EmailType', 0); // Typ e-mailu (0 = hlavní příjemce)

    // Pokud jsou definovány další příjemci (CC, BCC), přidej je
    if not(ACC = '') then begin
      mMailRecipient := mMRecipients.AddNewObject;
      mMailRecipient.SetFieldValueAsString('Email', ACC);
      mMailRecipient.SetFieldValueAsInteger('EmailType', 1); // CC
    end;

    if not(ABCC = '') then begin
      mMailRecipient := mMRecipients.AddNewObject;
      mMailRecipient.SetFieldValueAsString('Email', ABCC);
      mMailRecipient.SetFieldValueAsInteger('EmailType', 2); // BCC
    end;

    // Pokud je přiložený soubor, přidej přílohu
    if not(AAtachement = '') then begin
      if FileExists(AAtachement) then
        TNxEmailSent(mMailBO).AttachFile(AAtachement);
    end;

    // Uložení e-mailu
    mMailBO.Save;
    mMailBO.Free;
  end;
end;
