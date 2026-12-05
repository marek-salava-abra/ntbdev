uses 'konstanty';

function Ambg_Mch_Email_Activity_ReclaimReceived_Run(mObjectSpace: TNxCustomObjectSpace; mActivityBO: TNxCustomBusinessObject): Boolean;
  var
    mResult: Boolean;
    mLanguage: String;
  begin
    mResult:= True;
    OutputDebugString('Zpracovávám aktivitu - přijatou číslo: ' + mActivityBO.DisplayName);
    mLanguage:= GetLanguage(mActivityBO);
    if(mLanguage = 'CZ') then
      begin
        Ambg_Mch_Email_Activity_SaveToPdf(mObjectSpace, mActivityBO, C_PRINT_REPORT_ID_RECEIVED_CZ);
        Ambg_Mch_Email_Activity_SendEmail(mObjectSpace, mActivityBO, C_EMAIL_SUBJECT_RECEIVED_CZ, C_EMAIL_BODY_RECEIVED_CZ);
        mActivityBO.SetFieldValueAsBoolean('X_SENDED_EMAIL_RECEIVED', True);
        mActivityBO.Save();
      end
    else if(mLanguage = 'EN') then
      begin
        Ambg_Mch_Email_Activity_SaveToPdf(mObjectSpace, mActivityBO, C_PRINT_REPORT_ID_RECEIVED_EN);
        Ambg_Mch_Email_Activity_SendEmail(mObjectSpace, mActivityBO, C_EMAIL_SUBJECT_RECEIVED_EN, C_EMAIL_BODY_RECEIVED_EN);
        mActivityBO.SetFieldValueAsBoolean('X_SENDED_EMAIL_RECEIVED', True);
        mActivityBO.Save();
      end
    else if(mLanguage = 'HU') then
      begin
        Ambg_Mch_Email_Activity_SaveToPdf(mObjectSpace, mActivityBO, C_PRINT_REPORT_ID_RECEIVED_HU);
        Ambg_Mch_Email_Activity_SendEmail(mObjectSpace, mActivityBO, C_EMAIL_SUBJECT_RECEIVED_HU, C_EMAIL_BODY_RECEIVED_HU);
        mActivityBO.SetFieldValueAsBoolean('X_SENDED_EMAIL_RECEIVED', True);
        mActivityBO.Save();
      end
    else
      begin
        ShowMessage('Není možné určit jazyk pro tisk');
        mResult:= False;
      end;

    Result:= mResult;
  end;

function Ambg_Mch_Email_Activity_ReclaimFinished_Run(mObjectSpace: TNxCustomObjectSpace; mActivityBO: TNxCustomBusinessObject): Boolean;
  var
    mResult: Boolean;
    mLanguage: String;
  begin
    mResult:= True;
    OutputDebugString('Zpracovávám aktivitu vyřízenou číslo: ' + mActivityBO.DisplayName);
    mLanguage:= GetLanguage(mActivityBO);
    if(mLanguage = 'CZ') then
      begin
        Ambg_Mch_Email_Activity_SaveToPdf(mObjectSpace, mActivityBO, C_PRINT_REPORT_ID_FINISHED_CZ);
        Ambg_Mch_Email_Activity_SendEmail(mObjectSpace, mActivityBO, C_EMAIL_SUBJECT_FINISHED_CZ, C_EMAIL_BODY_FINISHED_CZ);
        mActivityBO.SetFieldValueAsBoolean('X_SENDED_EMAIL_FINISHED', True);
        mActivityBO.Save();
      end
    else if(mLanguage = 'EN') then
      begin
        Ambg_Mch_Email_Activity_SaveToPdf(mObjectSpace, mActivityBO, C_PRINT_REPORT_ID_FINISHED_EN);
        Ambg_Mch_Email_Activity_SendEmail(mObjectSpace, mActivityBO, C_EMAIL_SUBJECT_FINISHED_EN, C_EMAIL_BODY_FINISHED_EN);
        mActivityBO.SetFieldValueAsBoolean('X_SENDED_EMAIL_FINISHED', True);
        mActivityBO.Save();
      end
    else if(mLanguage = 'HU') then
      begin
        Ambg_Mch_Email_Activity_SaveToPdf(mObjectSpace, mActivityBO, C_PRINT_REPORT_ID_FINISHED_HU);
        Ambg_Mch_Email_Activity_SendEmail(mObjectSpace, mActivityBO, C_EMAIL_SUBJECT_FINISHED_HU, C_EMAIL_BODY_FINISHED_HU);
        mActivityBO.SetFieldValueAsBoolean('X_SENDED_EMAIL_FINISHED', True);
        mActivityBO.Save();
      end
    else
      begin
        ShowMessage('Není možné určit jazyk pro tisk');
        mResult:= False;
      end;

    Result:= mResult;
  end;

procedure Ambg_Mch_Email_Activity_SaveToPdf(mObjectSpace: TNxCustomObjectSpace; mActivityBO: TNxCustomBusinessObject; mReportID: String);
  var
    mFileName: String;
    mIdList: TStringList;
    mContext: TNxContext;
  begin
    mFileName:= 'Reklamace_' + mActivityBO.DisplayName + '.pdf';
    mFileName:= StringReplace(mFileName, '-', '_', [rfReplaceAll, rfIgnoreCase]);
    mFileName:= StringReplace(mFileName, '/', '_', [rfReplaceAll, rfIgnoreCase]);
    mFileName:= StringReplace(mFileName, '\', '_', [rfReplaceAll, rfIgnoreCase]);

    mIdList:= TStringList.Create();
    mIdList.Add(mActivityBO.OID);
    mContext:= NxCreateContext(mObjectSpace);
    CFxReportManager.PrintByIDs(mContext, mIdList, C_PRINT_DYN_SOURCE_ID, mReportID, rtoFile, pekPDF, C_PRINT_PDF_DIR, mFileName);
    mIdList.Free();
  end;

procedure Ambg_Mch_Email_Activity_SendEmail(mObjectSpace: TNxCustomObjectSpace;
                                            mActivityBO: TNxCustomBusinessObject;
                                            mSubject: String;
                                            mBody: String);
  var
    mEmailBO: TNxCustomBusinessObject;
    mEmail: TNxEmailSent;
    mEmailRecipientBOList: TNxCustomBusinessMonikerCollection;
    mEmailRecipientBO: TNxCustomBusinessObject;
    mEmailAddressList: TStringList;
    i: Integer;
    mEmailAddress: String;
    mFileName: String;
    mCorrectEmailCount: Integer;

  begin
    mEmailBO:= mObjectSpace.CreateObject(Class_EmailSent);

    mEmail:= TNxEmailSent(mEmailBO);
    mEmail.New();
    mEmail.Prefill();
    mEmail.SetFieldValueAsInteger('SentState', 1);
    mEmail.SetFieldValueAsInteger('BodySavedAs', 2);
    mEmail.SetFieldValueAsString('Subject', mSubject);
    mEmail.SetFieldValueAsString('Body', mBody);
    mEmail.SetFieldValueAsString('Firm_ID', mActivityBO.GetFieldValueAsString('Firm_ID'));
    mEmail.SetFieldValueAsString('EmailAccount_ID', C_EMAIL_ACCOUNT_ID);
    mEmail.SetFieldValueAsString('Division_ID', C_EMAIL_DIVISION_ID);

    // adresati
    mEmailAddressList:= TStringList.Create();
    mEmailAddressList.Clear;
    mEmailAddressList.Delimiter:= ';';
    // drive brana adresa ze sidla firmy
    // mEmailAddressList.DelimitedText:= mActivityBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.EMail');
    // nyni brana adresa z pobocky na jakou je aktivita
    mEmailAddressList.DelimitedText:= mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.EMail');
    mEmailRecipientBOList:= mEmail.GetLoadedCollectionMonikerForFieldCode(mEmail.GetFieldCode('Recipients'));
    mCorrectEmailCount:= 0;
    for i:= 0 to (mEmailAddressList.Count() - 1) do
      begin
        mEmailAddress:= mEmailAddressList[i];
        mEmailAddress:= StringReplace(mEmailAddress, ' ', '', [rfReplaceAll, rfIgnoreCase]);
        if(NxIsValidEMail(mEmailAddress, False) = True) then
          begin
            mEmailRecipientBO:= mEmailRecipientBOList.AddNewObject;
            mEmailRecipientBO.SetFieldValueAsString('Email', mEmailAddress);
            mEmailRecipientBO.SetFieldValueAsInteger('EmailType', 0);
            mCorrectEmailCount:= mCorrectEmailCount + 1;
          end;
      end;
    if(mCorrectEmailCount = 0) then
      begin
        RaiseException('Není zadána emailová adresa na firmě.');
      end;

    // kopie pro
    mEmailAddressList:= TStringList.Create();
    mEmailAddressList.Clear;
    mEmailAddressList.Delimiter:= ';';
    mEmailAddressList.DelimitedText:= C_EMAIL_ADDRESS_COPY;
    for i:= 0 to (mEmailAddressList.Count() - 1) do
      begin
        mEmailAddress:= mEmailAddressList[i];
        mEmailAddress:= StringReplace(mEmailAddress, ' ', '', [rfReplaceAll, rfIgnoreCase]);
        if(NxIsValidEMail(mEmailAddress, False) = True) then
          begin
            mEmailRecipientBO:= mEmailRecipientBOList.AddNewObject;
            mEmailRecipientBO.SetFieldValueAsString('Email', mEmailAddress);
            mEmailRecipientBO.SetFieldValueAsInteger('EmailType', 1);
          end;
      end;

    // prikladam soubory
    mFileName:= 'Reklamace_' + mActivityBO.DisplayName + '.pdf';
    mFileName:= StringReplace(mFileName, '-', '_', [rfReplaceAll, rfIgnoreCase]);
    mFileName:= StringReplace(mFileName, '/', '_', [rfReplaceAll, rfIgnoreCase]);
    mFileName:= StringReplace(mFileName, '\', '_', [rfReplaceAll, rfIgnoreCase]);
    mEmail.AttachFile(C_PRINT_PDF_DIR + mFileName);

    // ukladam
    mEmail.Save();

    // odesilam
    mEmail.SendMail();

  end;

function GetLanguage(mActivityBO: TNxCustomBusinessObject): String;
  var
    mResult: String;
    mCountryCode: String;
  begin
    mResult:= '';
    mCountryCode:= mActivityBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.CountryCode');
    if      (UpperCase(mCountryCode) = 'CZ') then mResult:= 'CZ'
    else if (UpperCase(mCountryCode) = 'ČR') then mResult:= 'CZ'
    else if (UpperCase(mCountryCode) = 'SK') then mResult:= 'CZ'
    else if (UpperCase(mCountryCode) = 'HU') then mResult:= 'HU'
    else if (Trim(mCountryCode) <> '')       then mResult:= 'EN'
    else                                          mResult:= '';
    Result:= mResult;
  end;

begin
end.