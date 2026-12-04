uses '.fce', '.const';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
{
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mIIBO, mSDBO, mBOMail, mBORec, mMailText: TNxCustomBusinessObject;
  mOS: TNxCustomObjectSpace;
  mBOMailRows: TNxCustomBusinessMonikerCollection;
  mIDsToPrint, mSD_IDs, mSObjectsList, mSDocNames, mFilePaths: TStringList;
  mEmail, mMailOID, mFileName, mFVPath, mBTKFile, mBTKForm_ID, mEmailText_ID, mBody, mSubject, mForm_ID: string;
  i: integer;
begin
  mOS:= Self.ObjectSpace;
  if (osNew in Self.State) and (Self.GetFieldValueAsString('DocType') = '03') then begin
    mIIBO:= mOS.CreateObject(Class_IssuedInvoice);
    try
      mIIBO.Load(Self.GetFieldValueAsString('Document_ID'), nil);
      mEmail:= GetEmailAddress(mIIBO);
      if NxIsValidEMail(mEmail, false) = true then
      begin
        if NxMessageBox('Dotaz', 'Přejete si vygenerovat email pro zákazníka s přiloženou FV a BTK protokolem?'+#10+'Bude odeslán na adresu: '+mEmail, mdConfirm, mdbYesNo, mrYes, nil, false, nil) = mrYes then
        begin
          mMailOID:= '';
          mIDsToPrint:= TStringList.Create;
          //FV PRINT/////////////////////////////
          mIDsToPrint.Add(mIIBO.OID);
          mFileName:=NxSearchReplace(mIIBO.DisplayName,'/','-',[srall])+'.pdf';
          CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO),mIDsToPrint,'5DLSQN13TST4B4BF5GCMRJRTJG','2P10000101',rtoFile,pekPDF,NxGetTempDir,mFileName);
          mFVPath:= NxGetTempdir+'\'+mFileName;
          mIDsToPrint.Clear;
          ///////////////////////////////////////
          mSD_IDs:= TStringList.Create;
          mSObjectsList:= TStringList.Create;
          mSDocNames:= TStringList.Create;
          mFilePaths:= TStringList.Create;
          try
            mOS.SQLSelect('SELECT SDD.Parent_ID FROM SERVICEDOCUMENTDOCS SDD WHERE Document_ID = '+QuotedStr(mIIBO.OID), mSD_IDs);
            //NxShowSimpleMessage(mSD_IDs.Text, nil);
            for i:= 0 to mSD_IDs.Count -1 do begin
              mSDBO:= mOS.CreateObject(Class_ServiceDocument);
              try
                mSDBO.Load(mSD_IDs[i], nil);
                mSObjectsList.Add(mSDBO.GetFieldValueAsString('ServicedObject_ID.Name'));
                mSDocNames.Add(mSDBO.DisplayName);
                if (mSDBO.GetFieldValueAsString('DocQueue_ID') = 'A510000101') then begin      //SLBT
                  mIDsToPrint.Add(mSDBO.OID);
                  mBTKFile:= NxSearchReplace (mSDBO.DisplayName,'/','-',[srAll])+'.pdf';
                  mBTKForm_ID:= '3Y81000101';  //mSDBO.GetFieldValueAsString('ServicedObject_ID.X_BTKForm_ID');          upravené ID oproti ostré DB
                  if not(NxIsEmptyOID(mBTKForm_ID)) then begin
                    CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO),mIDsToPrint,'UZEZO52UN25OL1OOQWSP50UDNW',mBTKForm_ID,rtoFile,pekPDF,NxGetTempDir,mBTKFile);
                  end;
                  mIDsToPrint.Clear;
                  //mBTKPath:= NxGetTempDir+'\'+mBTKFile;
                  mFilePaths.Add(NxGetTempDir+'\'+mBTKFile);
                end;
              finally
                mSDBO.Free;
              end;
            end;

            mBOMail:= mOS.CreateObject(Class_EmailSent);
            try
              mBOMail.New;
              mBOMail.Prefill;
              mBOMail.SetFieldValueAsString('EmailAccount_ID', cEmailAccount);
              mBOMail.SetFieldValueAsString('Firm_ID', mIIBO.GetFieldValueAsString('Firm_ID'));
              mBOMail.SetFieldValueAsInteger('BodySavedAs', 1);               //1 - html
              mBOMail.SetFieldValueAsInteger('SentState',cEmailSentState);    //0 - draft
              mBOMailRows:= mBOMail.GetLoadedCollectionMonikerForFieldCode(mBOMail.GetFieldCode('Recipients'));
              mBORec:= mBOMailRows.AddNewObject;
              mBORec.SetFieldValueAsString('Email',mEmail);

              mEmailText_ID:= GetEmailTextID(mOS, 3);
              mMailText:= mOS.CreateObject(Class_BO_MailText);
              if not(NxIsEmptyOID(mEmailText_ID)) then begin
                try
                  mMailText.Load(mEmailText_ID, nil);
                  mBody:= mMailText.GetFieldValueAsString('X_Note');
                  mSubject:= mMailText.GetFieldValueAsString('X_Subject');
                  mForm_ID:= mMailText.GetFieldValueAsString('X_Form_ID');
                finally
                  mMailText.Free;
                end;
              end;
              mBody:= ReplaceEmailPlaceholders(mIIBO, mBody, mSDocNames.Text, mSObjectsList.Text);
              mSubject:= NxSearchReplace(mSubject, '#CISLOFAKTURY#', mIIBO.DisplayName, [srAll]);
              mBOMail.SetFieldValueAsString('Body', mBody);
              mBOMail.SetFieldValueAsString('Subject', mSubject);

              if FileExists(mFVPath) then TNxEmailSent(mBOMail).AttachFile(mFVPath);
              for i:= 0 to mFilePaths.Count -1 do begin
                if FileExists(mFilePaths[i]) then TNxEmailSent(mBOMail).AttachFile(mFilePaths[i]);
              end;
              mBOMail.Save;
              mMailOID:= mBOMail.OID;
            finally
              mBOMail.Free;
              mIDsToPrint.Free;
              DeleteFile(mFVPath);
              for i:= 0 to mFilePaths.Count -1 do begin
                DeleteFile(mFilePaths[i]);
              end;
            end;
          finally
            mSD_IDs.Free;
            mSObjectsList.Free;
            mSDocNames.Free;
            mFilePaths.Free;
          end;
        end;
      end else begin
        NxShowSimpleMessage('Nelze vygenerovat email, nepodařilo se najít platnou adresu.', nil);
      end;
    finally
      mIIBO.Free;
    end;
  end;
end;
}

begin
end.