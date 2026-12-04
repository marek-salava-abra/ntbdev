uses '.const', '.fce';
{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction:= Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Odeslat email (Servis) ##';
  mAction.Items.Add('Odeslat email - Servis (FV+BTK)');
  mAction.Items.Add('Odeslat email - Servis (FV+ML)');
  mAction.Items.Add('Odeslat email - Servis (BTK)');
  mAction.Items.Add('Odeslat email - Servis (FV+ML+BTK)');
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @CreateAndSendEmail;
end;


procedure CreateAndSendEmail(Sender: TComponent; AIndex: integer;);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mFVBO, mSDBO, mSAFBO, mBOMail, mBORec, mMailText, mDOCBO, mDOCDataBO: TNxCustomBusinessObject;
  mBOMailRows, mDocContents: TNxCustomBusinessMonikerCollection;
  mEmail, mMailOID, mFileName, mFVPath, mBTKFile, mBTKForm_ID, mEmailText_ID, mBody, mSubject, mForm_ID, mSAFFile, mPromptText, mSAFName, mSAFNameStr: string;
  mIDsToPrint, mSD_IDs, mSObjectsList, mSDocNames, mFilePaths, mSAFList, mSAFSignedFiles: TStringList;
  i, j, k, m : integer;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;
  case AIndex of
    0:
      begin
        mPromptText:= 'Přejete si vygenerovat email pro zákazníka s přiloženou FV (a BTK protokoly, pokud existují)?';
        mEmailText_ID:= 'JOJ3000101';
      end;
    1:
      begin
        mPromptText:= 'Přejete si vygenerovat email pro zákazníka s přiloženou FV a ML?';
        mEmailText_ID:= 'E4U2000101';
      end;
    2:
      begin
        mPromptText:= 'Přejete si vygenerovat email pro zákazníka pouze s BTK protokolem?';
        mEmailText_ID:= 'KOJ3000101';
      end;
    3:
      begin
        mPromptText:= 'Přejete si vygenerovat email pro zákazníka? Přílohy: FV, ML, BTK.';
        mEmailText_ID:= 'JOJ3000101';
      end;
  end;

  mFVBO:= TDynSiteForm(mSite).CurrentObject;
  try
    mEmail:= GetEmailAddress(mFVBO);
    if NxIsValidEMail(mEmail, false) = true then
    begin
      if NxMessageBox('Dotaz', mPromptText+#10+'Bude odeslán na adresu: '+mEmail, mdConfirm, mdbYesNo, mrYes, nil, false, nil) = mrYes then
      begin
        mMailOID:= '';

        mIDsToPrint:= TStringList.Create;
        try
          //FV PRINT - SCÉNÁŘ FV + BTK A FV + ML /////////////////////////////
          if AIndex in [0, 1, 3] then begin
            mIDsToPrint.Add(mFVBO.OID);
            mFileName:=NxSearchReplace(mFVBO.DisplayName,'/','-',[srall])+'.pdf';
            CFxReportManager.PrintByIDs(NxCreateContext_1(mFVBO),mIDsToPrint,'5DLSQN13TST4B4BF5GCMRJRTJG','4YG0000101',rtoFile,pekPDF,NxGetTempDir,mFileName);
            mFVPath:= NxGetTempdir+'\'+mFileName;
            mIDsToPrint.Clear;
          end;
          ///////////////////////////////////////

          mSD_IDs:= TStringList.Create;
          mSObjectsList:= TStringList.Create;
          mSDocNames:= TStringList.Create;
          mFilePaths:= TStringList.Create;
          try
            //DOHLEDÁM VŠECHNY PŘIPOJENÉ SERVISNÍ LISTY K FAKTUŘE
            mOS.SQLSelect('SELECT SDD.Parent_ID FROM SERVICEDOCUMENTDOCS SDD WHERE Document_ID = '+QuotedStr(mFVBO.OID), mSD_IDs);

            for i:= 0 to mSD_IDs.Count -1 do begin
              mSDBO:= mOS.CreateObject(Class_ServiceDocument);
              try
                //SESTAVÍM SEZNAM S DISPLAY NAMES SERVISNÍCH LISTŮ
                mSDBO.Load(mSD_IDs[i], nil);
                mSObjectsList.Add(mSDBO.GetFieldValueAsString('ServicedObject_ID.Name'));
                mSDocNames.Add(mSDBO.DisplayName);
                //POKUD SE JEDNÁ O BTK PŘIDÁM I PŘÍLOHU BTK (SCÉNÁŘ FV+BTK NEBO SAMOTNÉ BTK)
                if (mSDBO.GetFieldValueAsString('DocQueue_ID') in ['A510000101', 'CFQ0000101']) and (AIndex in [0, 2, 3])then begin      //SBTKp SBTKv
                  mIDsToPrint.Add(mSDBO.OID);
                  mBTKFile:= NxSearchReplace (mSDBO.DisplayName,'/','-',[srAll])+'.pdf';
                  mBTKForm_ID:= '3YK1000101';  //mSDBO.GetFieldValueAsString('ServicedObject_ID.X_BTKForm_ID');          upravené ID oproti ostré DB
                  if not(NxIsEmptyOID(mBTKForm_ID)) then begin
                    CFxReportManager.PrintByIDs(NxCreateContext_1(mFVBO),mIDsToPrint,'UZEZO52UN25OL1OOQWSP50UDNW',mBTKForm_ID,rtoFile,pekPDF,NxGetTempDir,mBTKFile);
                  end;
                  mIDsToPrint.Clear;
                  //mBTKPath:= NxGetTempDir+'\'+mBTKFile;
                  mFilePaths.Add(NxGetTempDir+'\'+mBTKFile);
                end;
                //POKUD SE MÁ POSLAT FV S ML
                if AIndex in [1, 3] then begin
                  mSAFList:= TStringList.Create;
                  try
                    mOS.SQLSelect('SELECT SAF.ID FROM ServiceAssemblyForms SAF WHERE ServiceDocument_ID = '+QuotedStr(mSDBO.OID), mSAFList);
                    for j:= 0 to mSAFList.Count -1 do begin
                      mSAFSignedFiles:= TStringList.Create;
                      try
                        mOS.SQLSelect(
                          ' SELECT DD.ID FROM Relations REL '+
                          ' JOIN Documents DOC ON REL.RightSide_ID = DOC.ID '+
                          ' JOIN DocumentContents DC ON DOC.ID = DC.Parent_ID '+
                          ' JOIN DocumentData DD ON DC.Data_ID = DD.ID '+
                          ' WHERE REL.REL_DEF = ''685'' '+
                          ' AND DOC.DocQueue_ID = ''BFM0000101'' '+
                          ' AND REL.LeftSide_ID = '+QuotedStr(mSAFList[j]), mSAFSignedFiles);

                        for k:=0 to mSAFSignedFiles.Count -1 do begin
                          mDOCDataBO:= mOS.CreateObject(Class_DocumentData);
                          try
                            mDOCDataBO.Load(mSAFSignedFiles[k], nil);
                            mSAFName:= mOS.SQLSelectFirstAsString(
                              ' SELECT DQ.Code || ''-'' || SD.OrdNumber || ''-'' || PE.Code || ''-'' || SAF.OrdNumber FROM ServiceAssemblyForms SAF '+
                              ' JOIN ServiceDocuments SD ON SAF.ServiceDocument_ID = SD.ID '+
                              ' JOIN DocQueues DQ ON SD.DocQueue_ID = DQ.ID '+
                              ' JOIN Periods PE ON SD.Period_ID = PE.ID '+
                              ' WHERE SAF.ID = '+QuotedStr(mSAFList[j]));
                            mSAFFile:= mSAFName+'-'+IntToStr(k+1)+'.pdf';
                            mSAFNameStr:= mSAFName + ', ';
                            TNxDocumentData(mDOCDataBO).SaveToFile(NxGetTempDir+'\'+mSAFFile);
                            mFilePaths.Add(NxGetTempDir+'\'+mSAFFile);
                          finally
                            mDOCDataBO.Free;
                          end;
                        end;
                        mSAFNameStr:= NxLeft(mSAFNameStr, Length(mSAFNameStr) -2);
                      finally
                        mSAFSignedFiles.Free;
                      end;
                    end;
                  finally
                    mSAFList.Free;
                  end;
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
              mBOMail.SetFieldValueAsString('Firm_ID', mFVBO.GetFieldValueAsString('Firm_ID'));
              mBOMail.SetFieldValueAsInteger('BodySavedAs', 1);               //1 - html
              mBOMail.SetFieldValueAsInteger('SentState',cEmailSentState);    //0 - draft
              mBOMailRows:= mBOMail.GetLoadedCollectionMonikerForFieldCode(mBOMail.GetFieldCode('Recipients'));
              mBORec:= mBOMailRows.AddNewObject;
              mBORec.SetFieldValueAsString('Email',mEmail);
              mBORec:= mBOMailRows.AddNewObject;
              mBORec.SetFieldValueAsString('Email', 'servis@odonto.cz');
              mBORec.SetFieldValueAsInteger('EmailType', 2);

              //mEmailText_ID:= GetEmailTextID(mFVBO.ObjectSpace, 3);  //vydefinováno výše dle typu emailu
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
              mBody:= ReplaceEmailPlaceholders(mFVBO, mBody, mSDocNames.CommaText, mSObjectsList.Text, mSAFNameStr);
              mSubject:= NxSearchReplace(mSubject, '#CISLOFAKTURY#', mFVBO.DisplayName, [srAll]);
              mBOMail.SetFieldValueAsString('Body', mBody);
              mBOMail.SetFieldValueAsString('Subject', mSubject);

              if FileExists(mFVPath) then TNxEmailSent(mBOMail).AttachFile(mFVPath);
              for i:= 0 to mFilePaths.Count -1 do begin
                if FileExists(mFilePaths[i]) then TNxEmailSent(mBOMail).AttachFile(mFilePaths[i]);
              end;
              TDynSiteForm.ShowDynFormWithNewDocument(Site_EmailsSent, mSite.SiteContext, mBOMail, mSite);
              //mBOMail.Save;
              //mMailOID:= mBOMail.OID;
            finally
              //mBOMail.Free;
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
        finally
          mIDsToPrint.Free;
        end;
      end;
    end else begin
      NxShowSimpleMessage('Nelze vygenerovat email, nepodařilo se najít platnou adresu.', nil);
    end;
  finally
    mFVBO.Free;
  end;
end;


begin
end.