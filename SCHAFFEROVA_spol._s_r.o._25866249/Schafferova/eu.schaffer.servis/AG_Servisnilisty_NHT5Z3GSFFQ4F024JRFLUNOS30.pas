uses '.fce', '.const';
{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TMultiAction;
  mBasicAction: TBasicAction;
begin
  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'TransferToTech';
  mAction.Caption:= '## Přeskladnit technikovi ##';
  mAction.Items.Add('## Přeskladnit technikovi ##');
  mAction.Items.Add('## Naskladnit na sklad ##');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @CreateTransferToTech;

  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'exeFastInvoice';
  mAction.Caption:= '## Rychlá faktura ##';
  mAction.Items.Add('## Rychlá faktura ##');
  mAction.Items.Add('## Souhrnná faktura ##');
  //mAction.Items.Add('Přidej vazby');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @InvoiceMultiactionSwitch;


  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'CreateMaterialOutput';
  mAction.Caption:= '## Vydat mat. ke všem ML ##';
  mAction.Items.Add('## Vydat mat. ke všem ML ##');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @exeCreateMaterialOutput;
  {
  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'correctServiceDocument';
  mAction.Caption:= 'Opravit data';
  mAction.Items.Add('Opravit data');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @correctServiceDocument;
  }
  {
  mAction:= Self.GetNewMultiAction;
  mAction.Name:= 'linkOrUnlinkDocument';
  mAction.Caption:= 'Přidat vazbu na FV';
  mAction.Items.Add('Přidat vazbu na FV');
  mAction.Items.Add('Odebrat vazbu ba FV');
  mAction.Category:= 'tablist';
  mAction.OnExecuteItem:= @LinkOrUnlinkIssuedInvoice
  }
end;


procedure InvoiceMultiactionSwitch(Sender : TComponent; AIndex: Integer);
begin
  case AIndex of
    0: exeCreateAndOpenIssuedInvoice(Sender, AIndex);
    1: exeCreateAndOpenGroupedIssuedInvoice(Sender, AIndex);
  end;
end;

procedure LinkOrUnlinkIssuedInvoice(Sender : TComponent; AIndex: Integer);
begin
  case AIndex of
    0: LinkIssuedInvoiceToServiceDocument(Sender);
    1: UnlinkIssuedInvoiceFromServiceDocument(Sender);
  end;
end;



procedure exeCreateAndOpenIssuedInvoice(Sender: TComponent; Index: integer);
var
  mSite: TDynSiteForm;
  mOS: TNxCustomObjectSpace;
  mIIBO, mSLBO, mSAFBO, mIIRow, mBOSDDoc, mSDBO, mBOMail, mBORec, mMailText: TNxCustomBusinessObject;
  mSAFRows, mIIRows, mBOMailRows: TNxCustomBusinessMonikerCollection;
  mSAFList, mNotClosedSAFs, mIDsToPrint, mSD_IDs, mSObjectsList, mSDocNames, mFilePaths: TStringList;
  mBusOrder_ID, mErrorStr, mNotDeliveredMat, mSL_ID, mAssortmentGroup_ID: string;
  mEmail, mMailOID, mFileName, mFVPath, mBTKFile, mBTKForm_ID, mEmailText_ID, mBody, mSubject, mForm_ID: string;
  mRowPrice, mDiscount, mAssortmentDiscount: Extended;
  i, j: integer;
  mTOpenDyn: TOpenDynSite;
  mRequest: TNxCustomSiteRequest;
begin
  if Index = 0 then begin
  mSite:= Sender.DynSite;
  mOS:= mSite.BaseObjectSpace;
  mSLBO:= mSite.CurrentObject;
  mSL_ID:= mSLBO.OID;
  mIIBO:= mOS.CreateObject(Class_IssuedInvoice);
  //Zeptáme se a uzavřeme existující ML
  mNotClosedSAFs:= TStringList.Create;
  try
    mOS.SQLSelect('SELECT ID FROM ServiceAssemblyForms WHERE AssemblyState <> 3 AND ServiceDocument_ID ='+QuotedStr(mSLBO.OID), mNotClosedSAFs);
    if mNotClosedSAFs.Count > 0 then begin
      if NxMessageBox('Dotaz na uzavření ML', 'Servisní list má neuzavřené montážní listy. Přejete si je uzavřít?', mdConfirm, mdbYesNo, mrYes, nil, false, mSite) = mrYes then begin
        for i:= 0 to mNotClosedSAFs.Count -1 do begin
          mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
          try
            mNotDeliveredMat:= mOS.SQLSelectFirstAsString('SELECT ID FROM ServiceAssemblyForms2 WHERE ItemType = 1 AND QuantityDelivered = 0 AND Parent_ID ='+QuotedStr(mNotClosedSAFs[i]));
            if NxIsEmptyOID(mNotDeliveredMat) then begin
              mSAFBO.Load(mNotClosedSAFs[i], nil);
              mSAFBO.SetFieldValueAsInteger('AssemblyState', 3);
              mSAFBO.Save;
            end else begin
              NxShowSimpleMessage('Některý z montážních listů nemá vyskladněné položky, je potřeba doklady zkontrolovat ručně. Ukončuji', mSite);
              Exit;
            end;
          finally
            mSAFBO.Free;
          end;
        end;
      end else begin
        exit;
      end;
    end;
  finally
    mNotClosedSAFs.Free;
    mSLBO.Free;
  end;
  //Zjistíme, jestli krok výše proběhl v pořádku, pokud ano bude servisní list ukončen. Poté se zeptáme jestli chce uživatel pokračovat
  mSLBO:= mOS.CreateObject(Class_ServiceDocument);
  mSAFList:= TStringList.Create;
  try
    mSLBO.Load(mSL_ID, nil);
    if mSLBO.GetFieldValueAsString('ServiceDocState_ID') = 'C102000000' then begin   //ukončeno
      if NxMessageBox('Dotaz na uzavření', 'Přejete si uzavřít '+mSLBO.DisplayName+'?', mdConfirm, mdbYesNo, mrYes, nil, false, mSite) = mrYes then begin
        //uzavření SL
        TNxServiceDocument(mSLBO).Close(
          mSLBO.GetFieldValueAsInteger('GuarantyRepair'),  //1      //AGuarantyRepair
          mSLBO.GetFieldValueAsInteger('PaymentType'),
          mSLBO.GetFieldValueAsString('InsuaranceFirm_ID'),
          'D102000000',
          '', '',
          false, false, false, false, false,
          mSLBO.GetFieldValueAsDateTime('ServicedObject_ID.ExtendedGuaranteeEndDate$DATE'),
          0, 0, 0, 0, 0, mErrorStr);
        if not(NxIsBlank(mErrorStr)) then NxShowSimpleMessage(mErrorStr, mSite);
      end;
    end;
    //Uzavření proběhlo v pořádku a může se začít generovat FV
    if mSLBO.GetFieldValueAsString('ServiceDocState_ID') = 'D102000000' then begin   //uzavřen
      mIIBO.New;
      mIIBO.Prefill;
      mIIBO.SetFieldValueAsString('DocQueue_ID', 'BF90000101');
      mIIBO.SetFieldValueAsDateTime('DocDate$DATE', date);
      mIIBO.SetFieldValueAsString('AccPresetDef_ID', 'GD00000101');
      mIIBO.SetFieldValueAsString('Firm_ID', mSLBO.GetFieldValueAsString('PayerFirm_ID'));
      mIIBO.SetFieldValueAsString('FirmOffice_ID', mSLBO.GetFieldValueAsString('PayerFirmOffice_ID'));
      mIIBO.SetFieldValueAsDateTime('DueDate$DATE', mIIBO.GetFieldValueAsDateTime('DocDate$DATE') + mIIBO.GetFieldValueAsInteger('Firm_ID.DueTerm'));
      mIIBO.SetFieldValueAsString('ConstSymbol_ID', '0000308000');  //308
      mIIBO.SetFieldValueAsString('PaymentType_ID', '1000000102'); //na účet
      mIIBO.SetFieldValueAsString('TransportationType_ID', '3000000102'); //dodavatelem
      mIIBO.SetFieldValueAsString('StoreDocQueue_ID', 'BB10000101');      //DLSE
      mIIBO.SetFieldValueAsInteger('DealerDiscountKind', 3);
      mIIBO.SetFieldValueAsBoolean('IsRowDiscount', True);
      mIIBO.SetFieldValueAsString('MasterDocCLSID', mSLBO.CLSID);
      mIIBO.SetFieldValueAsString('MasterDocument_ID', mSLBO.OID);
      mIIRows:= mIIBO.GetLoadedCollectionMonikerForFieldCode(mIIBO.GetFieldCode('Rows'));

      //Najdu všechny ML k fakturovaném SL
      mOS.SQLSelect('SELECT ID FROM ServiceAssemblyForms WHERE ServiceDocument_ID ='+QuotedStr(mSLBO.OID), mSAFList);
      for i:= 0 to mSAFList.Count -1 do begin
        mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.Load(mSAFList[i], nil);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
            if not(NxIsBlank(mSAFBO.GetFieldValueAsString('ServiceDocument_ID.X_ExternalNumber'))) then begin
              mIIRow:= mIIRows.AddNewObject;
              mIIRow.SetFieldValueAsInteger('RowType', 0);
              mIIRow.SetFieldValueAsString('Text', 'Objednávka číslo: '+mSAFBO.GetFieldValueAsString('ServiceDocument_ID.X_ExternalNumber'));
              mIIRow.SetFieldValueAsString('Division_ID', '3300000101');
              mIIRow.SetFieldValueAsString('BusTransaction_ID', '4310000101');
            end;
              mIIRow:= mIIRows.AddNewObject;
              mIIRow.SetFieldValueAsInteger('RowType', 0);
              mIIRow.SetFieldValueAsString('Text', 'Rozpis k montážnímu listu '+mSAFBO.DisplayName+'  '+mSAFBO.GetFieldValueAsString('ServiceDocument_ID.ServicedObject_ID.OutdoorPlaceDescription'));
              mIIRow.SetFieldValueAsString('Division_ID', '3300000101');
              mIIRow.SetFieldValueAsString('BusTransaction_ID', '4310000101');

          for j:= 0 to mSAFRows.Count -1 do begin
            //PRO ŘÁDKY PRÁCE
            if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 0)
              and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
              and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
            begin
              mIIRow:= mIIRows.AddNewObject;
              mIIRow.SetFieldValueAsInteger('RowType', 3);
              mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
              mIIRow.SetFieldValueAsString('Store_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'));
              mIIRow.SetFieldValueAsString('StoreCard_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID'));
              mIIRow.SetFieldValueAsString('VATRate_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('VATRate_ID'));
              if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                mRowPrice:= mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT')
              else mRowPrice:= 0;
              mIIRow.SetFieldValueAsFloat('UnitPrice', mRowPrice); //cenu přenáším, měla by být správně už v ML (předvyplněná na základě ceníku)
              if mRowPrice = 0 then mIIRow.SetFieldValueAsFloat('TotalPrice', 0);
              mIIRow.SetFieldValueAsFloat('Quantity', mSAFRows.BusinessObject[j].GetFieldValueAsFloat('WorkHoursReal'));
              mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
              mIIRow.SetFieldValueAsString('IncomeType_ID', '2000000000'); //FVSE
              mBusOrder_ID:= GetBusOrderID(mOS, mSAFRows.BusinessObject[j].GetFieldValueAsString('WorkerRole_ID'), '', mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
              mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
            end;
            //PRO MATERIÁLOVÉ ŘÁDKY
            if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 1)
              and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
              and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
            begin
              mDiscount:= GetDiscount(mOS, mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.DealerDiscount_ID'), mSAFBO.GetFieldValueAsString('ServiceDocument_ID.Firm_ID.DealerCategory_ID'));
              mAssortmentGroup_ID:= mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreAssortmentGroup_ID');
              mAssortmentDiscount:= GetAssortmentDiscount(mOS, mAssortmentGroup_ID, mSAFBO.GetFieldValueAsString('ServiceDocument_ID.Firm_ID'));
              if (mDiscount = 0) or (mDiscount < mAssortmentDiscount) then mDiscount:= mAssortmentDiscount;

              mIIRow:= mIIRows.AddNewObject;
              mIIRow.SetFieldValueAsInteger('RowType', 2);
              mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
              mIIRow.SetFieldValueAsString('Text', mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.Name')+' ('+mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.Code')+')');
              mIIRow.SetFieldValueAsString('VATRate_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('VATRate_ID'));
              if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                mRowPrice:= mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT')
              else mRowPrice:= 0;
              mIIRow.SetFieldValueAsFloat('UnitPrice', mRowPrice); //cenu přenáším, měla by být správně už v ML (předvyplněná na základě ceníku)
              if mRowPrice = 0 then mIIRow.SetFieldValueAsFloat('TotalPrice', 0);
              mIIRow.SetFieldValueAsFloat('Quantity', mSAFRows.BusinessObject[j].GetFieldValueAsFloat('QuantityDelivered') - mSAFRows.BusinessObject[j].GetFieldValueAsFloat('QuantityReturned'));
              mIIRow.SetFieldValueAsString('QUnit', mSAFRows.BusinessObject[j].GetFieldValueAsString('Qunit'));
              mIIRow.SetFieldValueAsFloat('RowDiscount', mDiscount);
              mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
              mIIRow.SetFieldValueAsString('IncomeType_ID', '1000000000'); //ZB
              mBusOrder_ID:= GetBusOrderID(mOS, '', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'), mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
              mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
            end;
            //PRO TEXTOVÉ ŘÁDKY
            if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 3)
              and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
              and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
            begin
              mIIRow:= mIIRows.AddNewObject;
              mIIRow.SetFieldValueAsInteger('RowType', 0);
              mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
              mIIRow.SetFieldValueAsString('Text', mSAFRows.BusinessObject[j].GetFieldValueAsString('Text'));
              mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
              mBusOrder_ID:= GetBusOrderID(mOS, '', '', mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
              mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
            end;
            //PRO TEXT S ČÁSTKOU A POČTEM
            if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 4)
              and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
              and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
            begin
              mIIRow:= mIIRows.AddNewObject;
              mIIRow.SetFieldValueAsInteger('RowType', 2);
              mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
              mIIRow.SetFieldValueAsString('Text', mSAFRows.BusinessObject[j].GetFieldValueAsString('Text'));
              mIIRow.SetFieldValueAsFloat('Quantity', mSAFRows.BusinessObject[j].GetFieldValueAsFloat('Quantity'));
              mIIRow.SetFieldValueAsString('QUnit', mSAFRows.BusinessObject[j].GetFieldValueAsString('Qunit'));
              mIIRow.SetFieldValueAsString('VATRate_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('VATRate_ID'));
              if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                mRowPrice:= mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT')
              else mRowPrice:= 0;
              mIIRow.SetFieldValueAsFloat('UnitPrice', mRowPrice); //cenu přenáším, měla by být správně už v ML (předvyplněná na základě ceníku)
              mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
              mIIRow.SetFieldValueAsString('IncomeType_ID', '1000000000'); //ZB
              mBusOrder_ID:= GetBusOrderID(mOS, '', '', mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
              mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
            end;
          end;
          if mIIRows.Count = 0 then exit;
        finally
          mSAFBO.Free;
        end;
      end;
      //mIIBO.Save;

      //otevírám doklad do živého pro manuální úpravy - kontext čeká na dokončení a zavření okna.
      TDynSiteForm(mSite).ShowDynFormWithNewDocument(Site_IssuedInvoices, {NxCreateContext_1(mIIBO)}mSite.SiteContext, mIIBO);
      {
      //pokud je doklad uložen už nebude ve stavu osNew
      if not(osNew in mIIBO.State) then begin
        for i:= 0 to mSAFList.Count -1 do begin
          //doplním do ML data o fakturaci
          mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
          try
            mSAFBO.Load(mSAFList[i], nil);
            mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
            for j:= 0 to mSAFRows.Count -1 do begin
              if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 0)
                and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
                and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
              begin
                mSAFRows.BusinessObject[j].SetFieldValueAsString('InvoicingDoc_ID', mIIBO.OID);
                mSAFRows.BusinessObject[j].SetFieldValueAsString('InvoicingDocType', '03');
                mSAFRows.BusinessObject[j].SetFieldValueAsInteger('IsInvoiced', 1);
              end;
            end;
            mSAFBO.Save;
          finally
            mSAFBO.Free;
          end;
        end;
        //doplním vazbu mezi FV a SL
        mBOSDDoc:= mOS.CreateObject(Class_ServiceDocumentDoc);
        try
          mBOSDDoc.New;
          mBOSDDoc.Prefill;
          mBOSDDoc.SetFieldValueAsString('DocType', '03');
          mBOSDDoc.SetFieldValueAsString('Document_ID', mIIBO.OID);
          mBOSDDoc.SetFieldValueAsString('Parent_ID', mSLBO.OID);
          mBOSDDoc.Save;
        finally
          mBOSDDoc.Free;
        end;
        mSLBO.Free;
        //ZMĚNA STAVU NA FAKTUROVÁNO
        mSLBO:= mOS.CreateObject(Class_ServiceDocument);
        try
          mSLBO.Load(mSL_ID, nil);
          mSLBO.SetFieldValueAsString('ServiceDocState_ID', 'E102000000');
          mSLBO.Save;
        finally
          mSLBO.Free;
        end;
      end;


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
          CFxReportManager.PrintByIDs(NxCreateContext_1(mIIBO),mIDsToPrint,'5DLSQN13TST4B4BF5GCMRJRTJG','4YG0000101',rtoFile,pekPDF,NxGetTempDir,mFileName);
          mFVPath:= NxGetTempdir+'\'+mFileName;
          mIDsToPrint.Clear;
          ///////////////////////////////////////
          mSD_IDs:= TStringList.Create;
          mSObjectsList:= TStringList.Create;
          mSDocNames:= TStringList.Create;
          mFilePaths:= TStringList.Create;
          try
            mOS.SQLSelect('SELECT SDD.Parent_ID FROM SERVICEDOCUMENTDOCS SDD WHERE Document_ID = '+QuotedStr(mIIBO.OID), mSD_IDs);
            //NxShowSimpleMessage(mSD_IDs.Text, mSite);
            for i:= 0 to mSD_IDs.Count -1 do begin
              mSDBO:= mOS.CreateObject(Class_ServiceDocument);
              try
                mSDBO.Load(mSD_IDs[i], nil);
                mSObjectsList.Add(mSDBO.GetFieldValueAsString('ServicedObject_ID.Name'));
                mSDocNames.Add(mSDBO.DisplayName);
                if (mSDBO.GetFieldValueAsString('DocQueue_ID') = 'A510000101') then begin      //SLBT
                  mIDsToPrint.Add(mSDBO.OID);
                  mBTKFile:= NxSearchReplace (mSDBO.DisplayName,'/','-',[srAll])+'.pdf';
                  mBTKForm_ID:= '3YK1000101';  //mSDBO.GetFieldValueAsString('ServicedObject_ID.X_BTKForm_ID');          upravené ID oproti ostré DB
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
              mBORec:= mBOMailRows.AddNewObject;
              mBORec.SetFieldValueAsString('Email', 'v averkova@odonto.cz');
              mBORec.SetFieldValueAsInteger('EmailType', 2);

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
      }

    end;
  finally
    mIIBO.Free;
    TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
  end;
  end;
  if Index = 2 then begin
    mSite:= Sender.DynSite;
    mOS:= mSite.BaseObjectSpace;
    mSLBO:= mSite.CurrentObject;
    mBOSDDoc:= mos.CreateObject(Class_ServiceDocumentDoc);
    try
      mBOSDDoc.New;
      mBOSDDoc.Prefill;
      mBOSDDoc.SetFieldValueAsString('DocType', '03');
      mBOSDDoc.SetFieldValueAsString('Document_ID', 'VBVH400101');
      mBOSDDoc.SetFieldValueAsString('Parent_ID', mSLBO.OID);
      mBOSDDoc.Save;
    finally
      mBOSDDoc.Free;
    end;
    //mSLBO.Free;
    //ZMĚNA STAVU NA FAKTUROVÁNO
    try
      mSLBO.SetFieldValueAsString('ServiceDocState_ID', 'E102000000');
      mSLBO.Save;
    finally
      mSLBO.Free;
    end;
  end;
end;


procedure exeCreateAndOpenGroupedIssuedInvoice(Sender: TComponent; Index: integer);
var
  mSite: TDynSiteForm;
  mOS: TNxCustomObjectSpace;
  mIIBO, mSLBO, mSAFBO, mIIRow, mBOSDDoc, mSDBO, mBOMail, mBORec, mMailText: TNxCustomBusinessObject;
  mSAFRows, mIIRows, mBOMailRows: TNxCustomBusinessMonikerCollection;
  mSAFList, mNotClosedSAFs, mIDsToPrint, mSD_IDs, mSObjectsList, mSDocNames, mFilePaths, mServiceDocList: TStringList;
  mBusOrder_ID, mErrorStr, mNotDeliveredMat, mSL_ID, mAssortmentGroup_ID: string;
  mEmail, mMailOID, mFileName, mFVPath, mBTKFile, mBTKForm_ID, mEmailText_ID, mBody, mSubject, mForm_ID, mDisplayName: string;
  mRowPrice, mDiscount, mAssortmentDiscount: Extended;
  i, j, k, m: integer;
  mTOpenDyn: TOpenDynSite;
  mRequest: TNxCustomSiteRequest;
  mCreateNewRow, mGroupInvoicing: boolean;
begin
  if Index = 1 then begin
    mSite:= Sender.DynSite;
    mOS:= mSite.BaseObjectSpace;

    mServiceDocList:= TStringList.Create;
    mSite.FillListWithSelectedRows(mServiceDocList);

    //Zjistíme jestli mají faktury nastaveno, že mají být fakturovány souhrnně.
    mGroupInvoicing:= true;
    for j:= 0 to mServiceDocList.Count -1 do begin
      mSLBO:= mOS.CreateObject(Class_ServiceDocument);
      try
        mSLBO.Load(mServiceDocList[j], nil);
        if mSLBO.GetFieldValueAsInteger('PaymentType') <> 1 then mGroupInvoicing:= false;
      finally
        mSLBO.Free;
      end;
    end;
    if mGroupInvoicing = false then begin
      NxShowSimpleMessage('Některý ze servisních listů není určen pro souhrnnou fakturaci. Ukončuji', mSite);
      Exit;
    end;

    //Zeptáme se a uzavřeme existující ML

    for j:= 0 to mServiceDocList.Count -1 do begin
      mDisplayName:= '';
      mNotClosedSAFs:= TStringList.Create;
      try
        mOS.SQLSelect('SELECT ID FROM ServiceAssemblyForms WHERE AssemblyState <> 3 AND ServiceDocument_ID ='+QuotedStr(mServiceDocList[j]), mNotClosedSAFs);
        if mNotClosedSAFs.Count > 0 then begin
          mDisplayName:= mOS.SQLSelectFirstAsString(
            ' SELECT DQ.Code ||''-''|| SD.OrdNumber ||''/''|| PE.Code FROM ServiceDocuments SD '+
            ' JOIN DocQueues DQ ON DQ.ID = SD.DocQueue_ID '+
            ' JOIN Periods PE ON PE.ID = SD.Period_ID '+
            ' WHERE SD.ID='+QuotedStr(mServiceDocList[j]));

          if NxMessageBox('Dotaz na uzavření ML', 'Servisní list '+mDisplayName+' má neuzavřené montážní listy. Přejete si je uzavřít?', mdConfirm, mdbYesNo, mrYes, nil, false, mSite) = mrYes then begin
            for i:= 0 to mNotClosedSAFs.Count -1 do begin
              mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
              try
                mNotDeliveredMat:= mOS.SQLSelectFirstAsString('SELECT ID FROM ServiceAssemblyForms2 WHERE ItemType = 1 AND QuantityDelivered = 0 AND Parent_ID ='+QuotedStr(mNotClosedSAFs[i]));
                if NxIsEmptyOID(mNotDeliveredMat) then begin
                  mSAFBO.Load(mNotClosedSAFs[i], nil);
                  mSAFBO.SetFieldValueAsInteger('AssemblyState', 3);
                  mSAFBO.Save;
                end else begin
                  NxShowSimpleMessage('Některý z montážních listů patřících k '+mDisplayName+ 'nemá vyskladněné položky, je potřeba doklady zkontrolovat ručně. Ukončuji', mSite);
                  Exit;
                end;
              finally
                mSAFBO.Free;
              end;
            end;
          end else begin
            exit;
          end;
        end;
      finally
        mNotClosedSAFs.Free;
        //mSLBO.Free;
      end;
    end;
    //Zjistíme, jestli krok výše proběhl v pořádku, pokud ano bude servisní list ukončen. Poté se zeptáme jestli chce uživatel pokračovat
    if NxMessageBox('Dotaz na uzavření', 'Nyní se provede uzavření vybraných servicních listů. Přejete si pokračovat?', mdConfirm, mdbYesNo, mrYes, nil, false, mSite) = mrYes then begin
      for j:= 0 to mServiceDocList.Count -1 do begin
        mSLBO:= mOS.CreateObject(Class_ServiceDocument);
        try
          mSLBO.Load(mServiceDocList[j], nil);
          if mSLBO.GetFieldValueAsString('ServiceDocState_ID') = 'C102000000' then begin   //ukončeno
          //uzavření SL
            TNxServiceDocument(mSLBO).Close(
              mSLBO.GetFieldValueAsInteger('GuarantyRepair'),  //1      //AGuarantyRepair
              mSLBO.GetFieldValueAsInteger('PaymentType'),
              mSLBO.GetFieldValueAsString('InsuaranceFirm_ID'),
              'D102000000',
              '', '',
              false, false, false, false, false,
              mSLBO.GetFieldValueAsDateTime('ServicedObject_ID.ExtendedGuaranteeEndDate$DATE'),
              0, 0, 0, 0, 0, mErrorStr);
            if not(NxIsBlank(mErrorStr)) then NxShowSimpleMessage(mErrorStr, mSite);
          end else begin
            //NxShowSimpleMessage('Servisní list '+mSLBO.DisplayName+' není ve stavu ukončen. Nelze pokračovat.', mSite);
            //exit;
          end;
        finally
          mSLBO.Free;
        end;
      end;
    end else begin
      exit;
    end;

    //Uzavření proběhlo v pořádku a může se začít generovat FV

    //KONTROLA ZDA JSOU VSECHNY VYBRANE SL UZAVRENE
    for j:= 0 to mServiceDocList.Count -1 do begin
      mSLBO:= mOS.CreateObject(Class_ServiceDocument);
      try
        mSLBO.Load(mServiceDocList[j], nil);
        if not(mSLBO.GetFieldValueAsString('ServiceDocState_ID') in ['D102000000']) then begin    //uzavřen
          NxShowSimpleMessage('Servisní list '+mSLBO.DisplayName+' není uzavřen. Nelze pokračovat.', mSite);
          exit;
        end;
      finally
        mSLBO.Free;
      end;
    end;


    mIIBO:= mOS.CreateObject(Class_IssuedInvoice);
    mSLBO:= mOS.CreateObject(Class_ServiceDocument);
    try
      mSLBO.Load(mServiceDocList[0], nil); //BERU PRVNI SL NA HLAVICKOVE UDAJE

      mIIBO.New;
      mIIBO.Prefill;
      mIIBO.SetFieldValueAsString('DocQueue_ID', 'BF90000101');
      mIIBO.SetFieldValueAsDateTime('DocDate$DATE', date);
      mIIBO.SetFieldValueAsString('AccPresetDef_ID', 'GD00000101'); //FVO
      mIIBO.SetFieldValueAsString('Firm_ID', mSLBO.GetFieldValueAsString('PayerFirm_ID'));
      mIIBO.SetFieldValueAsString('FirmOffice_ID', mSLBO.GetFieldValueAsString('PayerFirmOffice_ID'));
      mIIBO.SetFieldValueAsDateTime('DueDate$DATE', mIIBO.GetFieldValueAsDateTime('DocDate$DATE') + mIIBO.GetFieldValueAsInteger('Firm_ID.DueTerm'));
      mIIBO.SetFieldValueAsString('ConstSymbol_ID', '0000308000');  //308
      mIIBO.SetFieldValueAsString('PaymentType_ID', '1000000102'); //na účet
      mIIBO.SetFieldValueAsString('TransportationType_ID', '3000000102'); //dodavatelem
      mIIBO.SetFieldValueAsString('StoreDocQueue_ID', 'BB10000101');      //DLSE
      mIIBO.SetFieldValueAsInteger('DealerDiscountKind', 3);
      mIIBO.SetFieldValueAsBoolean('IsRowDiscount', True);
      mIIBO.SetFieldValueAsString('MasterDocCLSID', mSLBO.CLSID);
      mIIBO.SetFieldValueAsString('MasterDocument_ID', mSLBO.OID);

      mIIRows:= mIIBO.GetLoadedCollectionMonikerForFieldCode(mIIBO.GetFieldCode('Rows'));

      if not(NxIsBlank(mSLBO.GetFieldValueAsString('X_ExternalNumber'))) then begin
        mIIRow:= mIIRows.AddNewObject;
        mIIRow.SetFieldValueAsInteger('RowType', 0);
        mIIRow.SetFieldValueAsString('Text', 'Objednávka č.: '+mSLBO.GetFieldValueAsString('X_ExternalNumber'));
        mIIRow.SetFieldValueAsString('Division_ID', '3300000101');
        mIIRow.SetFieldValueAsString('BusTransaction_ID', '4310000101');
      end;

      for k:=0 to mServiceDocList.Count -1 do begin
        mSAFList:= TStringList.Create;
        try
          //Najdu všechny ML k fakturovaném SL
          mOS.SQLSelect('SELECT ID FROM ServiceAssemblyForms WHERE ServiceDocument_ID ='+QuotedStr(mServiceDocList[k]), mSAFList);
          for i:= 0 to mSAFList.Count -1 do begin
            mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
            try
              mSAFBO.Load(mSAFList[i], nil);
              mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

              //Název dokladu ML
              mIIRow:= mIIRows.AddNewObject;
              mIIRow.SetFieldValueAsInteger('RowType', 0);
              mIIRow.SetFieldValueAsString('Text', 'Rozpis k montážnímu listu '+mSAFBO.DisplayName+'  '+mSAFBO.GetFieldValueAsString('ServiceDocument_ID.ServicedObject_ID.OutdoorPlaceDescription'));
              mIIRow.SetFieldValueAsString('Division_ID', '3300000101');
              mIIRow.SetFieldValueAsString('BusTransaction_ID', '4310000101');

              for j:= 0 to mSAFRows.Count -1 do begin
                //PRO ŘÁDKY PRÁCE
                if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 0)
                  and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
                  and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
                begin
                  {
                  mCreateNewRow:= true;
                  for m:= 0 to mIIRows.Count -1 do begin

                    mBusOrder_ID:= GetBusOrderID(mOS, mSAFRows.BusinessObject[j].GetFieldValueAsString('WorkerRole_ID'), '', mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
                    if (mIIRows.BusinessObject[m].GetFieldValueAsString('StoreCard_ID') = mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID'))
                      and (mIIRows.BusinessObject[m].GetFieldValueAsString('Store_ID') = mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'))
                      and (mIIRows.BusinessObject[m].GetFieldValueAsString('BusTransaction_ID') = mBusOrder_ID) then
                    begin
                      mIIRows.BusinessObject[m].SetFieldValueAsFloat('Quantity', mIIRows.BusinessObject[m].GetFieldValueAsFloat('Quantity') + mSAFRows.BusinessObject[j].GetFieldValueAsFloat('WorkHoursReal'));
                      //if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                        //mIIRows.BusinessObject[m].SetFieldValueAsFloat('UnitPrice', mIIRows.BusinessObject[m].GetFieldValueAsFloat('UnitPrice') + mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT'));
                      mCreateNewRow:= false;
                      break;
                    end;
                  end;
                  }
                  //if mCreateNewRow then begin
                    mIIRow:= mIIRows.AddNewObject;
                    mIIRow.SetFieldValueAsInteger('RowType', 3);
                    mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
                    mIIRow.SetFieldValueAsString('Store_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'));
                    mIIRow.SetFieldValueAsString('StoreCard_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID'));
                    mIIRow.SetFieldValueAsString('VATRate_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('VATRate_ID'));
                    if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                      mRowPrice:= mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT')
                    else mRowPrice:= 0;
                    mIIRow.SetFieldValueAsFloat('UnitPrice', mRowPrice); //cenu přenáším, měla by být správně už v ML (předvyplněná na základě ceníku)
                    if mRowPrice = 0 then mIIRow.SetFieldValueAsFloat('TotalPrice', 0);
                    mIIRow.SetFieldValueAsFloat('Quantity', mSAFRows.BusinessObject[j].GetFieldValueAsFloat('WorkHoursReal'));
                    mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
                    mIIRow.SetFieldValueAsString('IncomeType_ID', '2000000000'); //FVSE
                    mBusOrder_ID:= GetBusOrderID(mOS, mSAFRows.BusinessObject[j].GetFieldValueAsString('WorkerRole_ID'), '', mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
                    mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
                  //end;
                end;
                //PRO MATERIÁLOVÉ ŘÁDKY
                if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 1)
                  and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
                  and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
                begin
                  mDiscount:= GetDiscount(mOS, mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.DealerDiscount_ID'), mSAFBO.GetFieldValueAsString('ServiceDocument_ID.Firm_ID.DealerCategory_ID'));
                  mAssortmentGroup_ID:= mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreAssortmentGroup_ID');
                  mAssortmentDiscount:= GetAssortmentDiscount(mOS, mAssortmentGroup_ID, mSAFBO.GetFieldValueAsString('ServiceDocument_ID.Firm_ID'));
                  if (mDiscount = 0) or (mDiscount < mAssortmentDiscount) then mDiscount:= mAssortmentDiscount;
                  {
                  mCreateNewRow:= true;
                  for m:= 0 to mIIRows.Count -1 do begin
                    mBusOrder_ID:= GetBusOrderID(mOS, '', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'), mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));

                    if (mIIRows.BusinessObject[m].GetFieldValueAsString('Text') = mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.Name')+' ('+mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.Code')+')')
                      and (mIIRows.BusinessObject[m].GetFieldValueAsString('BusTransaction_ID') = mBusOrder_ID) then
                    begin
                      mIIRows.BusinessObject[m].SetFieldValueAsFloat('Quantity',
                        mIIRows.BusinessObject[m].GetFieldValueAsFloat('Quantity') + mSAFRows.BusinessObject[j].GetFieldValueAsFloat('QuantityDelivered') - mSAFRows.BusinessObject[j].GetFieldValueAsFloat('QuantityReturned'));
                      //if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                      //  mIIRows.BusinessObject[m].SetFieldValueAsFloat('UnitPrice', mIIRows.BusinessObject[m].GetFieldValueAsFloat('UnitPrice') + mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT'));
                      mCreateNewRow:= false;
                      break;
                    end;
                  end;
                  }
                  //if mCreateNewRow then begin
                    mIIRow:= mIIRows.AddNewObject;
                    mIIRow.SetFieldValueAsInteger('RowType', 2);
                    mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
                    mIIRow.SetFieldValueAsString('Text', mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.Name')+' ('+mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.Code')+')');
                    mIIRow.SetFieldValueAsString('VATRate_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('VATRate_ID'));
                    if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                      mRowPrice:= mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT')
                    else mRowPrice:= 0;
                    mIIRow.SetFieldValueAsFloat('UnitPrice', mRowPrice); //cenu přenáším, měla by být správně už v ML (předvyplněná na základě ceníku)
                    if mRowPrice = 0 then mIIRow.SetFieldValueAsFloat('TotalPrice', 0);
                    mIIRow.SetFieldValueAsFloat('Quantity', mSAFRows.BusinessObject[j].GetFieldValueAsFloat('QuantityDelivered') - mSAFRows.BusinessObject[j].GetFieldValueAsFloat('QuantityReturned'));
                    mIIRow.SetFieldValueAsString('QUnit', mSAFRows.BusinessObject[j].GetFieldValueAsString('Qunit'));
                    mIIRow.SetFieldValueAsFloat('RowDiscount', mDiscount);
                    mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
                    mIIRow.SetFieldValueAsString('IncomeType_ID', '1000000000'); //ZB
                    mBusOrder_ID:= GetBusOrderID(mOS, '', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'), mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
                    mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
                  //end;
                end;

                //PRO TEXTOVÉ ŘÁDKY
                if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 3)
                  and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
                  and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
                begin
                  {
                  mCreateNewRow:= true;
                  for m:= 0 to mIIRows.Count -1 do begin
                    mBusOrder_ID:= GetBusOrderID(mOS, '', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'), mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));

                    if (mIIRows.BusinessObject[m].GetFieldValueAsString('Text') = mSAFRows.BusinessObject[j].GetFieldValueAsString('Text'))
                      and (mIIRows.BusinessObject[m].GetFieldValueAsString('BusTransaction_ID') = mBusOrder_ID) then
                    begin
                      mCreateNewRow:= false;
                      break;
                    end;
                  end;
                  }

                  //if mCreateNewRow then begin
                    mIIRow:= mIIRows.AddNewObject;
                    mIIRow.SetFieldValueAsInteger('RowType', 0);
                    mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
                    mIIRow.SetFieldValueAsString('Text', mSAFRows.BusinessObject[j].GetFieldValueAsString('Text'));
                    mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
                    mBusOrder_ID:= GetBusOrderID(mOS, '', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'), mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
                    mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
                  //end;
                end;
                //PRO TEXT S ČÁSTKOU A POČTEM
                if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 4)
                  and (not(osMarkForDelete in mSAFRows.BusinessObject[j].State))
                  and (NxIsEmptyOID(mSAFRows.BusinessObject[j].GetFieldValueAsString('InvoicingDoc_ID'))) then
                begin

                  mCreateNewRow:= true;
                  {
                  for m:= 0 to mIIRows.Count -1 do begin
                    mBusOrder_ID:= GetBusOrderID(mOS, '', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'), mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));

                    if (mIIRows.BusinessObject[m].GetFieldValueAsString('Text') = mSAFRows.BusinessObject[j].GetFieldValueAsString('Text'))
                      and (mIIRows.BusinessObject[m].GetFieldValueAsString('BusTransaction_ID') = mBusOrder_ID) then
                    begin
                      mIIRows.BusinessObject[m].SetFieldValueAsFloat('Quantity', mIIRows.BusinessObject[m].GetFieldValueAsFloat('Quantity') + mSAFRows.BusinessObject[j].GetFieldValueAsFloat('Quantity'));
                      //if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                      //  mIIRows.BusinessObject[m].SetFieldValueAsFloat('UnitPrice', mIIRows.BusinessObject[m].GetFieldValueAsFloat('UnitPrice') + mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT'));
                      mCreateNewRow:= false;
                      break;
                    end;
                  end;
                  }

                  mIIRow:= mIIRows.AddNewObject;
                  mIIRow.SetFieldValueAsInteger('RowType', 2);
                  mIIRow.SetFieldValueAsString('X_SAF2ID', mSAFRows.BusinessObject[j].OID);
                  mIIRow.SetFieldValueAsString('Text', mSAFRows.BusinessObject[j].GetFieldValueAsString('Text'));
                  mIIRow.SetFieldValueAsFloat('Quantity', mSAFRows.BusinessObject[j].GetFieldValueAsFloat('Quantity'));
                  mIIRow.SetFieldValueAsString('VATRate_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('VATRate_ID'));
                  if mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ToInvoiceType') = 0 then
                    mRowPrice:= mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitPriceWithoutVAT')
                  else mRowPrice:= 0;
                  mIIRow.SetFieldValueAsFloat('UnitPrice', mRowPrice); //cenu přenáším, měla by být správně už v ML (předvyplněná na základě ceníku)
                  mIIRow.SetFieldValueAsString('Division_ID', '3300000101'); // 005;
                  mIIRow.SetFieldValueAsString('IncomeType_ID', '1000000000'); //ZB
                  mBusOrder_ID:= GetBusOrderID(mOS, '', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID'), mSAFBO.GetFieldValueAsString('ResponsibleRole_ID'));
                  mIIRow.SetFieldValueAsString('BusTransaction_ID', mBusOrder_ID);
                end;
              end;
              if mIIRows.Count = 0 then exit;
            finally
              mSAFBO.Free;
            end;
          end;
        finally
          mSAFList.Free;
        end;
      end;

      //otevírám doklad do živého pro manuální úpravy - kontext čeká na dokončení a zavření okna.
      TDynSiteForm(mSite).ShowDynFormWithNewDocument(Site_IssuedInvoices, {NxCreateContext_1(mIIBO)}mSite.SiteContext, mIIBO);
    finally
      mIIBO.Free;
    end;
    TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
  end;


end;

procedure LinkIssuedInvoiceToServiceDocument(Sender: TComponent);
var
  mSite: TDynSiteForm;
  mOS: TNxCustomObjectSpace;
  mSLBO, mBOSDDoc :TNxCustomBusinessObject;
begin
  mSite:= Sender.DynSite;
  mOS:= mSite.BaseObjectSpace;
  mSLBO:= mSite.CurrentObject;
  mBOSDDoc:= mos.CreateObject(Class_ServiceDocumentDoc);
  try
    mBOSDDoc.New;
    mBOSDDoc.Prefill;
    mBOSDDoc.SetFieldValueAsString('DocType', '03');
    mBOSDDoc.SetFieldValueAsString('Document_ID', 'VBVH400101');
    mBOSDDoc.SetFieldValueAsString('Parent_ID', mSLBO.OID);
    mBOSDDoc.Save;
  finally
    mBOSDDoc.Free;
  end;
  //mSLBO.Free;
  //ZMĚNA STAVU NA FAKTUROVÁNO
  try
    mSLBO.SetFieldValueAsString('ServiceDocState_ID', 'E102000000');
    mSLBO.Save;
  finally
    mSLBO.Free;
  end;
end;

procedure UnlinkIssuedInvoiceFromServiceDocument(Sender: TComponent);
var
  mSite: TDynSiteForm;
  mOS: TNxCustomObjectSpace;
  mSLBO, mBOSDDoc: TNxCustomBusinessObject;
  mSDDoc_ID: string;
begin
  mSite:= Sender.DynSite;
  mOS:= mSite.BaseObjectSpace;
  mSLBO:= mSite.CurrentObject;
  try
    mSDDoc_ID:= mOS.SQLSelectFirstAsString(' SELECT * FROM ServiceDocumentDocs SDD WHERE Document_ID is not NULL AND Parent_ID = '+QuotedStr(mSLBO.OID));
    if not(NxIsEmptyOID(mSDDoc_ID)) then begin
      mBOSDDoc:= mos.CreateObject(Class_ServiceDocumentDoc);
      try
        mBOSDDoc.Load(mSDDoc_ID, nil);
        mBOSDDoc.Delete;
      finally
        mBOSDDoc.Free;
      end;
    end;
    mSDDoc_ID:= mOS.SQLSelectFirstAsString(' SELECT * FROM ServiceDocumentDocs SDD WHERE Document_ID is not NULL AND Parent_ID = '+QuotedStr(mSLBO.OID));
    if NxIsEmptyOID(mSDDoc_ID) then begin
      if mSLBO.GetFieldValueAsString('ServiceDocState_ID') = 'E102000000' then begin       //fakturováno
        mSLBO.SetFieldValueAsString('ServiceDocState_ID', 'D102000000');                  // uzavřen
        mSLBO.Save;
      end;
    end;
  finally
    mSLBO.Free;
  end;
end;




begin
end.