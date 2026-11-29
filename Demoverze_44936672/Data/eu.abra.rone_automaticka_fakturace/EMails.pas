uses 'eu.abra.rone_automaticka_fakturace.uScFuncOS',
     'eu.abra.rone_automaticka_fakturace.Commons',
     'eu.abra.rone_automaticka_fakturace.Constants';

function GetUsername(AObjSpace: TNxCustomObjectSpace): string;
var mBO: TNxCustomBusinessObject;
begin
  mBO:= AObjSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  try
    mBO.Load(NxGetActualUserID(AObjSpace), nil);
    Result:= mBO.GetFieldValueAsString('Name');
  finally
    mBO.Free;
  end;
end;

function SendEmails(aObjSpace: TNXCustomObjectSpace; aIDs: TStringList; aType: Byte;
  aProgress: TProgressbar = nil; aErrors: TStringList): Boolean;
var i, j, k: Integer;
    mIIID, mDocID,
    mS,
    mEmails,
    mError{,
    mSQL}: String;
    mBODocument, mBOEmailSent, mBOII: TNxCustomBusinessObject;
    mSLEmails{,
    mSQLResult}: TStringList;
    mAttachCol, mRecipCol: TNxCustomBusinessMonikerCollection;
    mAttach, mRecip: TNxCustomBusinessObject;
    mCompanyName: string;
begin
  Result:= False;
  try
    if Assigned(aProgress) then
    begin
      aProgress.Max:= aIDs.Count;
      aProgress.Position:= 0;
    end;
    for i:= 0 to aIDs.Count - 1 do
    begin
      if Assigned(aProgress) then
      begin
        aProgress.Position:= i + 1;
        Application.ProcessMessages;
      end;
      mS:= aIDs[i];
      if Pos(':', mS) = 0 then
        mS:= mS + ':0000000000';
      j:= Pos(':', mS);
      mIIID:= Copy(mS, 1, j - 1);
      mDocID:= Copy(mS, j + 1, 10);
      if not NxIsEmptyOID(mDocID) then
      begin
        mBODocument:= aObjSpace.CreateObject('GAMJ5NQHOZ2OFHL1VV3ISBVUVG'); // Document
        try
          mBODocument.Load(mDocID, nil);
          mBOEmailSent:= aObjSpace.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK'); // Email sent
          try
            mBOEmailSent.New;
            mBOEmailSent.Prefill;
            mBOEmailSent.SetFieldValueAsString('EmailAccount_ID', GetValueFromStorageOS(cABillingMailAccount_ID, aObjSpace, ''));
            mBOEmailSent.SetFieldValueAsString('Firm_ID', mBODocument.GetFieldValueAsString('Firm_ID'));
            case aType of
              cProcessII:
                mS:= GetValueFromStorageOS(cABillingSubject, aObjSpace, '');
              cProcessIDI:
                mS:= GetValueFromStorageOS(cABillingIDISubject, aObjSpace, '');
              else RaiseException(cBadType);
            end;
            mCompanyName:=NxCreateContext(aObjSpace).GetCompanyCache.CompanyName;
            mS:= StringReplace(mS, '%FirmName%', mCompanyName, [rfReplaceAll,rfIgnoreCase]);
            mBOEmailSent.SetFieldValueAsString('Subject', mS);
            case aType of
              cProcessII:
                mS:= GetValueFromStorageOS(cABillingMailBody, aObjSpace, '');
              cProcessIDI:
                mS:= GetValueFromStorageOS(cABillingIDIMailBody, aObjSpace, '');
              else RaiseException(cBadType);
            end;
            mS:= StringReplace(mS, '%LoginUserName%', GetUserName(aObjSpace), [rfReplaceAll,rfIgnoreCase]);
            mS:= StringReplace(mS, '%FirmName%', mCompanyName, [rfReplaceAll,rfIgnoreCase]);
            mBOEmailSent.SetFieldValueAsInteger('BodySavedAs', 0);
//            mBOEmailSent.SetFieldValueAsString('BodyAsText', mS);
            mBOEmailSent.SetFieldValueAsString('Body', mS);

            case aType of
              cProcessII:
                mBOII:= aObjSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
              cProcessIDI:
                mBOII:= aObjSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
              else RaiseException(cBadType);
            end;
            try
              mBOII.Load(mIIID, nil);
              mEmails:= GetElectronicEmail(NxCreateContext(aObjSpace),
                mBOII.GetFieldValueAsString('Firm_ID'),
                mBOII.GetFieldValueAsString('FirmOffice_ID'));
              mBOEmailSent.SetFieldValueAsString('Division_ID', mBOII.GetFieldValueAsString('Rows[0].Division_ID'));
            finally
              mBOII.Free;
            end;
            
            mRecipCol:= mBOEmailSent.GetCollectionMonikerForFieldCode(mBOEmailSent.GetFieldCode('Recipients'));
            mSLEmails:= TStringList.Create;
            try
              mSLEmails.Text:= StringReplace(mEmails, ';', #13#10, [rfReplaceAll,rfIgnoreCase]);
              mSLEmails.Text:= StringReplace(mEmails, ',', #13#10, [rfReplaceAll,rfIgnoreCase]);
              for k:= 0 to mSLEmails.Count - 1 do
              begin
                mRecip:= mRecipCol.AddNewObject;
                mRecip.SetFieldValueAsString('Email', mSLEmails[k]);
              end;
            finally
              mSLEmails.Free;
            end;
            mBOEmailSent.SetFieldValueAsInteger('SentState', 1);
            mAttachCol:= mBOEmailSent.GetCollectionMonikerForFieldCode(mBOEmailSent.GetFieldCode('Attachments'));
            mAttach:= mAttachCol.AddNewObject;
            mAttach.SetFieldValueAsInteger('ContentType', 1);
            mAttach.SetFieldValueAsString('Document_ID', mDocID);

//----------------------------
{
            if (GetValueFromStorageOS(cAttachDocumentFromIIToMail, aObjSpace, '') = 'A') then
            begin
              mSQLResult:= TStringList.Create;
              try
                //IssuedInvoice_Document 600 Faktura_vydaná Dokument
                mSQL:= 'select R.RightSide_ID from Relations R ' +
                       ' left join Documents D on D.ID = R.RightSide_ID ' +
                       ' where R.Rel_Def = 600 and R.LeftSide_ID = ''%s'' and D.DocQueue_ID = ''%s'' ';
                mSQL:= Format(mSQL, [mIIID, GetValueFromStorageOS(cABillingDocumentDocQueueFromIIToMail_ID, aObjSpace, '')]);

                aObjSpace.SQLSelect(mSQL, mSQLResult);
                for k:= 0 to mSQLResult.Count - 1 do
                begin
                  mAttach:= mAttachCol.AddNewObject;
                  mAttach.SetFieldValueAsInteger('ContentType', 1);
                  mAttach.SetFieldValueAsString('Document_ID', mSQLResult[k]);
                end;
              finally
                mSQLResult.Free;
              end;
             end;
}
            if not mBOEmailSent.Validate then
              mBOEmailSent.GetValidateErrors(aErrors) else
              mBOEmailSent.Save;
            if not SetIIToState_1(aObjSpace, mIIID, aType, 3, mError) then
            begin
              aErrors.Add(mError);
            end;
          finally
            mBOEmailSent.Free;
          end;
        finally
          mBODocument.Free;
        end;
      end;
      Result:= True;
      if Assigned(aProgress) then
        aProgress.Position:= 0;
    end;
  except
    Result:= False;
    aErrors.Add(ExceptionMessage);
  end;
end;

begin
end.