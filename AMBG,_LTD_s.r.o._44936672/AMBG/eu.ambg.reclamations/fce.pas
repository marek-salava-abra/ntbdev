const
  cRecipients =
    'mike.carroll@ambg.cz;' +
    'benedikt.lycka@ambg.cz'
  ;

  cCopies =
    'jonas.sokol@ambg.cz;'    +
    'barbora.samcova@ambg.cz'
  ;

  C_EmailAccount_ID = '1330000101';

  cBody =
    '<div style="font-family: Arial, sans-serif; font-size: 14px; color: #222;">' +
    '<p style="margin: 0 0 12px 0;">' +
    '<strong style="color: #b00020;">Vyskytla se reklamace s potenciálním zdravotním rizikem.</strong><br>' +
    'Je potřeba bezodkladné vyjádření PRRC.' +
    '</p>' +
    '<table style="border-collapse: collapse; width: 100%; max-width: 700px;">' +
    '<tr>' +
    '<td style="padding: 6px 10px; font-weight: bold; width: 180px; border: 1px solid #ddd; background-color: #f5f5f5;">Č. aktivity:</td>' +
    '<td style="padding: 6px 10px; border: 1px solid #ddd;">'+' %CISLO_AKTIVITY%'+'</td>' +
    '</tr>' +
    '<tr>' +
    '<p></p>'+
    '<td style="padding: 6px 10px; font-weight: bold; border: 1px solid #ddd; background-color: #f5f5f5;">Předmět aktivity:</td>' +
    '<td style="padding: 6px 10px; border: 1px solid #ddd;">'+' %PREDMET_AKTIVITY%'+'</td>' +
    '</tr>' +
    '<tr>' +
    {'<p></p>' +
    '<td style="padding: 6px 10px; font-weight: bold; border: 1px solid #ddd; background-color: #f5f5f5;">Reklamace:</td>' +
    '<td style="padding: 6px 10px; border: 1px solid #ddd;">'+' %REKLAMACE_SKLADOVA_KARTA%'+'</td>' +}
    '</tr>' +
    '</table>' +
    '</div>';

function SendInternalMail(mObjectSpace: TNxCustomObjectSpace; mTo: String; mCC: String; mBCC: String; mSubject: String; mBody: String; mAtachement: String; mFirm_ID: String; mDivision_ID: String; mBusOrder_ID: String; mReplyTo: string): string;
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
        mMailBO.SetFieldValueAsString('EmailAccount_ID', C_EmailAccount_ID);
        mMailBO.SetFieldValueAsString('Subject', mSubject);
        mMailbo.SetFieldValueAsInteger('SentState', 1);
        mMailBO.SetFieldValueAsString('Body', mBody);
        mMailBO.SetFieldValueAsInteger('BodySavedAs', 0);
        mMailBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
        mMailBO.SetFieldValueAsString('Division_ID', mDivision_ID);
        mMailBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
        mMailBO.SetFieldValueAsString('ReplyTo', mReplyTo);
        mMRecipients:= mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

        mMailRecipient:= mMRecipients.AddNewObject();
        mMailRecipient.SetFieldValueAsString('Email', mTo);
        mMailRecipient.SetFieldValueAsInteger('EmailType', 0);

        if not(mCC = '') then
          begin
            mMailRecipient:= mMRecipients.AddNewObject();
            mMailRecipient.SetFieldValueAsString('Email', mCC);
            mMailRecipient.SetFieldValueAsInteger('EmailType', 1);
          end;

        if not(mBCC = '') then
          begin
            mMailRecipient:= mMRecipients.AddNewObject();
            mMailRecipient.SetFieldValueAsString('Email', mBCC);
            mMailRecipient.SetFieldValueAsInteger('EmailType', 2);
          end;

        if not(mAtachement = '') then
          begin
            if FileExists(mAtachement) then
              begin
                TNxEmailSent(mMailBO).AttachFile(mAtachement);
              end;
          end;

        mMailBO.Save();
        TNxEmailSent(mMailBO).SendMail();

        Result:= mMailBO.OID;
        mMailBO.free;
      end;
  end;

begin
end.