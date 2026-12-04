uses '.const', '.fce';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
{
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mBOMail, mBORec, mMailText, mSDBO: TNxCustomBusinessObject;
  mBOMailRows, mAttachments: TNxCustomBusinessMonikerCollection;
  mEmail, mMailOID, mFVPath, mBody, mFileName, mEmailText_ID, mSubject, mServiceDocName, mForm_ID, mBTKFile, mBTKForm_ID, mBTKPath, mServicedObjectName, mSLDocQueue_ID: string;
  mManager: CFxReportManager;
  mIDsToPrint, mSD_IDs, mSObjectsList, mSDocNames, mFilePaths : TStringList;
  i: integer;
begin
  if (osNew in Self.State) and (Self.GetFieldValueAsString('DocQueue_ID') = 'BF90000101') then begin //FVSE
    mEmail:= GetEmailAddress(Self);
    if NxIsValidEMail(mEmail, false) = true then begin
      if NxMessageBox('Dotaz', 'Přejete si vygenerovat email pro zákazníka?'+#10+'Bude odeslán na adresu: '+mEmail, mdConfirm, mdbYesNo, mrYes, nil, false, nil) = mrYes then begin
        mMailOID:= '';
        mIDsToPrint:= TStringList.Create;
        //FV PRINT
        mIDsToPrint.Add(Self.OID);
        mFileName:=NxSearchReplace(Self.DisplayName,'/','-',[srall])+'.pdf';
        CFxReportManager.PrintByIDs(NxCreateContext_1(Self),mIDsToPrint,'5DLSQN13TST4B4BF5GCMRJRTJG','2P10000101',rtoFile,pekPDF,NxGetTempDir,mFileName);
        mFVPath:= NxGetTempdir+'\'+mFileName;
        mIDsToPrint.Clear;
        ///////////////////////////////////////
        mSD_IDs:= TStringList.Create;
        mSObjectsList:= TStringList.Create;
        mSDocNames:= TStringList.Create;
        mFilePaths:= TStringList.Create;
        try
          Self.ObjectSpace.SQLSelect('SELECT SDD.Parent_ID FROM SERVICEDOCUMENTDOCS SDD WHERE Document_ID = '+QuotedStr(Self.OID), mSD_IDs);
          for i:= 0 to mSD_IDs.Count -1 do begin
            mSDBO:= Self.ObjectSpace.CreateObject(Class_ServiceDocument);
            try
              mSDBO.Load(mSD_IDs[i], nil);
              mSObjectsList.Add(mSDBO.GetFieldValueAsString('ServicedObject_ID.Name'));
              mSDocNames.Add(mSDBO.DisplayName);
              if (mSDBO.GetFieldValueAsString('DocQueue_ID') = 'A510000101') then begin      //SLBT
                mIDsToPrint.Add(mSDBO.OID);
                mBTKFile:= NxSearchReplace (mSDBO.DisplayName,'/','-',[srAll])+'.pdf';
                mBTKForm_ID:= '3YK1000101';  //mSDBO.GetFieldValueAsString('ServicedObject_ID.X_BTKForm_ID');
                if not(NxIsEmptyOID(mBTKForm_ID)) then begin
                  CFxReportManager.PrintByIDs(NxCreateContext_1(Self),mIDsToPrint,'UZEZO52UN25OL1OOQWSP50UDNW',mBTKForm_ID,rtoFile,pekPDF,NxGetTempDir,mBTKFile);
                end;
                mIDsToPrint.Clear;
                //mBTKPath:= NxGetTempDir+'\'+mBTKFile;
                mFilePaths.Add(NxGetTempDir+'\'+mBTKFile);
              end;
            finally
              mSDBO.Free;
            end;
          end;
          }
          {
          mServiceDocName:= self.ObjectSpace.SQLSelectFirstAsString(
              ' SELECT DQ.Code || ''-'' || SD.OrdNumber || ''/'' || PE.Code FROM ServiceDocuments SD '+
              ' JOIN DocQueues DQ ON SD.DocQueue_ID = DQ.ID '+
              ' JOIN Periods PE ON SD.Period_ID = PE.ID '+
              ' WHERE SD.ID='+QuotedStr(Self.GetFieldValueAsString('MasterDocument_ID')));
          mServicedObjectName:= self.ObjectSpace.SQLSelectFirstAsString('SELECT SO.Name FROM ServicedObjects SO JOIN ServiceDocuments SD ON SD.ServicedObject_ID = SO.ID WHERE SD.ID ='+QuotedStr(Self.GetFieldValueAsString('MasterDocument_ID')));
          mSLDocQueue_ID:= Self.ObjectSpace.SQLSelectFirstAsString('SELECT DocQueue_ID FROM ServiceDocuments WHERE ID ='+QuotedStr(Self.GetFieldValueAsString('MasterDocument_ID')));

          if (mSLDocQueue_ID = 'A510000101') then begin
            //BTK PRINT
            mIDsToPrint.Add(Self.GetFieldValueAsString('MasterDocument_ID'));
            mBTKFile:= NxSearchReplace(mServiceDocName,'/','-',[srAll])+'.pdf';
            mBTKForm_ID:= Self.ObjectSpace.SQLSelectFirstAsString('SELECT SO.X_BTKForm_ID FROM ServicedObjects SO JOIN ServiceDocuments SD ON SD.ServicedObject_ID = SO.ID WHERE SD.ID ='+QuotedStr(Self.GetFieldValueAsString('MasterDocument_ID')));
            if not(NxIsEmptyOID(mBTKForm_ID)) then CFxReportManager.PrintByIDs(NxCreateContext_1(Self),mIDsToPrint,'UZEZO52UN25OL1OOQWSP50UDNW',mBTKForm_ID,rtoFile,pekPDF,NxGetTempDir,mBTKFile);
            mBTKPath:= NxGetTempDir+'\'+mBTKFile;
          end;
          }
          ///////////////////////////////////////
          {
          mBOMail:= Self.ObjectSpace.CreateObject(Class_EmailSent);
          try
            mBOMail.New;
            mBOMail.Prefill;
            mBOMail.SetFieldValueAsString('EmailAccount_ID', cEmailAccount);
            mBOMail.SetFieldValueAsString('Firm_ID', Self.GetFieldValueAsString('Firm_ID'));
            mBOMail.SetFieldValueAsInteger('BodySavedAs', 1);               //1 - html
            mBOMail.SetFieldValueAsInteger('SentState',cEmailSentState);    //0 - draft
            mBOMailRows:= mBOMail.GetLoadedCollectionMonikerForFieldCode(mBOMail.GetFieldCode('Recipients'));
            mBORec:= mBOMailRows.AddNewObject;
            mBORec.SetFieldValueAsString('Email',mEmail);

            mEmailText_ID:= GetEmailTextID(Self.ObjectSpace, 3);
            mMailText:= self.ObjectSpace.CreateObject(Class_BO_MailText);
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
            }
            {
            mServiceDocName:= self.ObjectSpace.SQLSelectFirstAsString(
              ' SELECT DQ.Code || ''-'' || SD.OrdNumber || ''/'' || PE.Code FROM ServiceDocuments SD '+
              ' JOIN DocQueues DQ ON SD.DocQueue_ID = DQ.ID '+
              ' JOIN Periods PE ON SD.Period_ID = PE.ID '+
              ' WHERE SD.ID='+QuotedStr(Self.GetFieldValueAsString('MasterDocument_ID')));
            }
            {
            //<p>Servisovaný předmět: <strong><span style="font-size:16px; color:#f04a6a;">#SERVISOVANYPREDMET#</span></strong></p>
            mBody:= NxSearchReplace(mBody, '#CISLOFAKTURY#',          Self.DisplayName, [srAll]);
            mBody:= NxSearchReplace(mBody, '#CISLOSERVISNIHOLISTU#',  mSDocNames.Text, [srAll]);
            mBody:= NxSearchReplace(mBody, '#BANKACCOUNT#',           Self.GetFieldValueAsString('BankAccount_ID.BankAccount'), [srAll]);
            mBody:= NxSearchReplace(mBody, '#VARSYMBOL#',             Self.GetFieldValueAsString('VARSYMBOL'), [srAll]);
            mBody:= NxSearchReplace(mBody, '#DOC_AMOUNT#',            FormatFloat('0.00,', Self.GetFieldValueAsFloat('Amount')), [srAll]);
            mBody:= NxSearchReplace(mBody, '#CURRENCY#',              Self.GetFieldValueAsString('Currency_ID.Code'), [srAll]);
            if mSObjectsList.Count > 0 then
              mBody:= NxSearchReplace(mBody, '#SERVISOVANYPREDMET#', '<p>Servisovaný předmět: <strong><span style="font-size:16px; color:#f04a6a;">'+mSObjectsList.Text+'</span></strong></p>', [srAll])
            else
              mBody:= NxSearchReplace(mBody, '#SERVISOVANYPREDMET#', '', [srAll]);
            mSubject:= NxSearchReplace(mSubject, '#CISLOFAKTURY#',    Self.DisplayName, [srAll]);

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
  end;
end;
}

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mSAFBO, mBOSDDoc, mSDBO, mBOMail, mBORec, mMailText: TNxCustomBusinessObject;
  mSAFRows, mBOMailRows: TNxCustomBusinessMonikerCollection;
  mSAFList, mServiceDocList, mIDsToPrint, mSObjectsList, mSDocNames, mFilePaths, mSD_IDs: TStringList;
  mEmail, mMailOID, mFileName, mFVPath, mBTKFile, mBTKForm_ID, mEmailText_ID, mBody, mSubject, mForm_ID: string;
  i: Integer;
begin
  if (osNew in Self.State) and (Self.GetFieldValueAsString('DocQueue_ID.Code') = 'FVSE') then begin
    mServiceDocList:= TStringList.Create;
    mServiceDocList.Sorted:= True;
    mServiceDocList.Duplicates:= dupIgnore;
    mSAFList:= TStringList.Create;
    try
      self.ObjectSpace.SQLSelect(
        ' SELECT DISTINCT SAF2.Parent_ID FROM ServiceAssemblyForms2 SAF2'+
        ' JOIN IssuedInvoices2 II2 ON II2.X_SAF2ID = SAF2.ID '+
        ' WHERE II2.Parent_ID ='+QuotedStr(Self.OID), mSAFList);
      //NxShowSimpleMessage(mSAFList.Text, nil);
      for i:= 0 to mSAFList.Count -1 do begin
        //doplním do ML data o fakturaci
        mSAFBO:= Self.ObjectSpace.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.Load(mSAFList[i], nil);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
          for i:= 0 to mSAFRows.Count -1 do begin
            if (mSAFRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') in [0,1,3,4])
              and (not(osMarkForDelete in mSAFRows.BusinessObject[i].State))
              and (NxIsEmptyOID(mSAFRows.BusinessObject[i].GetFieldValueAsString('InvoicingDoc_ID'))) then
            begin
              mSAFRows.BusinessObject[i].SetFieldValueAsString('InvoicingDoc_ID', Self.OID);
              mSAFRows.BusinessObject[i].SetFieldValueAsString('InvoicingDocType', '03');
              mSAFRows.BusinessObject[i].SetFieldValueAsInteger('IsInvoiced', 1);
              mServiceDocList.Add(mSAFBO.GetFieldValueAsString('ServiceDocument_ID'));
            end;
          end;
          mSAFBO.Save;
        finally
          mSAFBO.Free;
        end;
      end;
      //doplním vazbu mezi FV a SL
      for i:= 0 to mServiceDocList.Count -1 do begin
        mBOSDDoc:= Self.ObjectSpace.CreateObject(Class_ServiceDocumentDoc);
        try
          mBOSDDoc.New;
          mBOSDDoc.Prefill;
          mBOSDDoc.SetFieldValueAsString('DocType', '03');
          mBOSDDoc.SetFieldValueAsString('Document_ID', Self.OID);
          mBOSDDoc.SetFieldValueAsString('Parent_ID', mServiceDocList[i]);
          if mServiceDocList.Count > 1 then
            mBOSDDoc.SetFieldValueAsBoolean('IsGroupInvoice', true);
          mBOSDDoc.Save;
        finally
          mBOSDDoc.Free;
        end;
        //mSLBO.Free;
        //ZMĚNA STAVU NA FAKTUROVÁNO
        mSDBO:= Self.ObjectSpace.CreateObject(Class_ServiceDocument);
        try
          mSDBO.Load(mServiceDocList[i], nil);
          mSDBO.SetFieldValueAsString('ServiceDocState_ID', 'E102000000');
          mSDBO.Save;
        finally
          mSDBO.Free;
        end;
      end;
    finally
      mSAFList.Free;
      mServiceDocList.Free;
    end;

    mEmail:= GetEmailAddress(Self);
    if NxIsValidEMail(mEmail, false) = true then
    begin
      if NxMessageBox('Dotaz', 'Přejete si vygenerovat email pro zákazníka s přiloženým tiskem FV (a BTK protokolem pokud existuje)?'+#10+'Bude odeslán na adresu: '+mEmail, mdConfirm, mdbYesNo, mrYes, nil, false, nil) = mrYes then
      begin
        mMailOID:= '';
        mIDsToPrint:= TStringList.Create;
        //FV PRINT/////////////////////////////
        mIDsToPrint.Add(Self.OID);
        mFileName:=NxSearchReplace(Self.DisplayName,'/','-',[srall])+'.pdf';
        CFxReportManager.PrintByIDs(NxCreateContext_1(Self),mIDsToPrint,'5DLSQN13TST4B4BF5GCMRJRTJG','4YG0000101',rtoFile,pekPDF,NxGetTempDir,mFileName);
        mFVPath:= NxGetTempdir+'\'+mFileName;
        mIDsToPrint.Clear;
        ///////////////////////////////////////
        mSD_IDs:= TStringList.Create;
        mSObjectsList:= TStringList.Create;
        mSDocNames:= TStringList.Create;
        mFilePaths:= TStringList.Create;
        try
          //DOHLEDÁM VŠECHNY PŘIPOJENÉ SERVISNÍ LISTY K FAKTUŘE
          Self.ObjectSpace.SQLSelect('SELECT SDD.Parent_ID FROM SERVICEDOCUMENTDOCS SDD WHERE Document_ID = '+QuotedStr(Self.OID), mSD_IDs);
          //NxShowSimpleMessage(mSD_IDs.Text, mSite);
          for i:= 0 to mSD_IDs.Count -1 do begin
            mSDBO:= Self.ObjectSpace.CreateObject(Class_ServiceDocument);
            try
              //SESTAVÍM SEZNAM S DISPLAY NAMES SERVISNÍCH LISTŮ
              mSDBO.Load(mSD_IDs[i], nil);
              mSObjectsList.Add(mSDBO.GetFieldValueAsString('ServicedObject_ID.Name'));
              mSDocNames.Add(mSDBO.DisplayName);
              //POKUD SE JEDNÁ O BTK PŘIDÁM I PŘÍLOHU BTK
              if (mSDBO.GetFieldValueAsString('DocQueue_ID') in ['A510000101', 'CFQ0000101']) then begin      //SBTKp SBTKv
                mIDsToPrint.Add(mSDBO.OID);
                mBTKFile:= NxSearchReplace (mSDBO.DisplayName,'/','-',[srAll])+'.pdf';
                mBTKForm_ID:= '3YK1000101';  //mSDBO.GetFieldValueAsString('ServicedObject_ID.X_BTKForm_ID');          upravené ID oproti ostré DB
                if not(NxIsEmptyOID(mBTKForm_ID)) then begin
                  CFxReportManager.PrintByIDs(NxCreateContext_1(Self),mIDsToPrint,'UZEZO52UN25OL1OOQWSP50UDNW',mBTKForm_ID,rtoFile,pekPDF,NxGetTempDir,mBTKFile);
                end;
                mIDsToPrint.Clear;
                //mBTKPath:= NxGetTempDir+'\'+mBTKFile;
                mFilePaths.Add(NxGetTempDir+'\'+mBTKFile);
              end;
            finally
              mSDBO.Free;
            end;
          end;

          mBOMail:= Self.ObjectSpace.CreateObject(Class_EmailSent);
          try
            mBOMail.New;
            mBOMail.Prefill;
            mBOMail.SetFieldValueAsString('EmailAccount_ID', cEmailAccount);
            mBOMail.SetFieldValueAsString('Firm_ID', Self.GetFieldValueAsString('Firm_ID'));
            mBOMail.SetFieldValueAsInteger('BodySavedAs', 1);               //1 - html
            mBOMail.SetFieldValueAsInteger('SentState',cEmailSentState);    //0 - draft
            mBOMailRows:= mBOMail.GetLoadedCollectionMonikerForFieldCode(mBOMail.GetFieldCode('Recipients'));
            mBORec:= mBOMailRows.AddNewObject;
            mBORec.SetFieldValueAsString('Email',mEmail);
            mBORec:= mBOMailRows.AddNewObject;
            mBORec.SetFieldValueAsString('Email', 'servis@odonto.cz');
            mBORec.SetFieldValueAsInteger('EmailType', 2);

            mEmailText_ID:= 'E4U2000101';   //GetEmailTextID(Self.ObjectSpace, 3);
            mMailText:= Self.ObjectSpace.CreateObject(Class_BO_MailText);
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
            mBody:= ReplaceEmailPlaceholders(Self, mBody, mSDocNames.CommaText, mSObjectsList.Text, '');
            mSubject:= NxSearchReplace(mSubject, '#CISLOFAKTURY#', Self.DisplayName, [srAll]);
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

  end;
end;

{
function GetEmailAddress(ABO: TNxCustomBusinessObject): string;
var
  mList: TStringList;
begin
  Result:= '';
  mList:= TStringList.Create;
  try
    mList.Add(ABO.GetFieldValueAsString('FirmOffice_ID.ElectronicAddress_ID.Email'));
    if mList.Count = 0 then mList.Add(ABO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email'));
    if mList.Count = 0 then mList.Add(ABO.GetFieldValueAsString('Firm_ID.Address_ID.Email'));
    if mList.Count > 0 then Result:= mList[0];
  finally
    mList.Free;
  end;
end;
}

{

function GetEmailTextID(AOS: TNxCustomObjectSpace; AType: integer): string;
begin
  Result:= AOS.SQLSelectFirstAsString('SELECT ID FROM DefRollData WHERE CLSID ='+QuotedStr(Class_BO_MailText)+' AND X_Typ='+IntToStr(AType));
end;
}

begin
end.