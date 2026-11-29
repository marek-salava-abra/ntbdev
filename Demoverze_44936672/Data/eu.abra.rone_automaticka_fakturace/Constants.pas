var nxVerzion: String;
    nxVerzionI: Integer;
    
const
// Resource - Agenda odesílání faktur rhromacne....
  resSaveBeforeExit = 'Uložit změny?';
  resSettingsGroupAll = 'Základní nastavení';
  resSettingsGroupEmail = 'Elektronické zpracování';
  resSettingsGroupPDM = 'Zpracování poštou';
  resSettingsPage = 'Konfigurace';
  resActEdit = 'Opravit';
  resActSave = 'Uložit';
  resActCancel = 'Zrušit změny';
  resSettingsAlreadyBeenProcessed = 'Informace při editaci již zpracovaného dokladu:';
  resSettingsCanEditII = 'Povolit editaci dokladu';
  resSettingsDeleteISDOC  = 'Po případné opravě stavu zpracování dokladu na "Nezpracován(a)" smazat' + #13#10 + 'původní starý originál v agendě dokumenty';
  resSettingsReportAll = 'Tisk. sestava kopií FV pro vlast. potřebu:';
  resSettingsIDIReportAll = 'Tisk. sestava kopií ZLV pro vlast. potřebu:';
  resSettingsPrinterAll = 'Tiskárna:';
  resSettingsPrintAllOnlyForPrint = 'Tisknout kopie pro vlastní potřebu jen k dokladům posílaným poštou';
  resSettingsShowPrintPreview = 'Před tiskem zobrazit náhled';
  resSettingsShowDialogPrevPrint = 'Mezi tiskem pro vlastní potřebu a tiskem pro odeslání poštou zobrazit oddělovací okno';
  resSettingsSubject = 'Předmět:';
  resSettingsMessage = 'Zpráva:';
  resSettingsReportPDF = 'Tisk. sestava pro PDF přiložené k ISDOC:';
  resSettingsExport = 'Export:';
  resSettingsDocumentDocQueue = 'Řada dok. pro ISDOC:';
  resSettingsMailAccount = 'EMailový účet:';
  resSettingsReport = 'Tisková sestava:';
  resSettingsPrinter = 'Tiskárna:';
  resSettingsCreatePDM = 'Vytvořit záznam v odeslané poště';
  resSettingsPDMDocQueue = 'Řada dok. odes. pošty:';
  resSettingsPDMProvider = 'Poš. poskytovatel:';
  resSettingsPDMIssuedContentType = 'Typ obsahu:';
  resSettingsPDMPriceList = 'Ceník:';
  resSettingsPostage = 'Poštovné:';
  resSettingsWeight = 'Hmotnost (g):';
  resAttachDocumentFromIIToMail = 'Do elektronického dokladu vztáhnout i její specifické přílohy, pokud budou v nastavené řadě';
  resAttachDocumentFromIIToISDOC = 'Vložit dokument k dokladu ISDOC';
  resDocumentDocQueueFromIIToMailID = 'Řada pro vztažení vlastních příloh:';
  resLinkedFilePath = 'Cesta k získání generických příloh:';
  resDefaultAlreadyBeenProcessed = 'Doklad již byl zpracován. Před opravou mu' + #13#10 + 'nejprve musíte opravit stav na "Nezpracován(a)".';
  resDefaultSubjectMessage = 'Faktura vydaná od firmy %FirmName%';
  resDefaultEmailMessage = 'Dobrý den,' + #13#10 +
                         'v příloze zasíláme fakturu - elektronický daňový doklad ve formátu ISDOC, který splňuje náležitosti daňového dokladu v ' + #13#10 +
                         'elektronické podobě podle zákona č.235/2004Sb, § 26, odst.4., jehož výhodou je možnost vytěžit datově jeho položky a ' + #13#10 +
                         'nemuset jej při likvidaci ručně opisovat.' + #13#10#13#10 +
                         'Na adrese www.isdoc.cz je možné najít seznam 35 výrobců software, kteří tento formát již podporují. Pokud používáte ' + #13#10 +
                         'ekonomický software, který tento formát zatím nepodporuje, můžete na zobrazení či tisk této faktury využít služeb volně ' + #13#10 +
                         'použitelného software "ISDOC Reader", který můžete nainstalovat z adresy:' + #13#10 +
                         'http://www.isdoc.org/isdocreader/download/cz' + #13#10#13#10 +
                         'S úctou, %LoginUserName%, %FirmName%';

  resDefaultIDISubjectMessage = 'Zálohový list vydaný od firmy %FirmName%';
  resDefaultIDIEmailMessage = 'Dobrý den,' + #13#10 +
                         'v příloze zasíláme zálohový list - elektronický daňový doklad ve formátu ISDOC, který splňuje náležitosti daňového dokladu v ' + #13#10 +
                         'elektronické podobě podle zákona č.235/2004Sb, § 26, odst.4., jehož výhodou je možnost vytěžit datově jeho položky a ' + #13#10 +
                         'nemuset jej při likvidaci ručně opisovat.' + #13#10#13#10 +
                         'Na adrese www.isdoc.cz je možné najít seznam 35 výrobců software, kteří tento formát již podporují. Pokud používáte ' + #13#10 +
                         'ekonomický software, který tento formát zatím nepodporuje, můžete na zobrazení či tisk této faktury využít služeb volně ' + #13#10 +
                         'použitelného software "ISDOC Reader", který můžete nainstalovat z adresy:' + #13#10 +
                         'http://www.isdoc.org/isdocreader/download/cz' + #13#10#13#10 +
                         'S úctou, %LoginUserName%, %FirmName%';
  resSettingsLicence = 'Licenčné číslo:';
  resSettingsLicenceExpireOf = 'Licence platná do: %s';
  resSettingsLicenceExpireNever = 'neomezeno';
  resSettingsLicenceExpire = 'Platnost licence vypršela: %s';
  resSettingsTemplateVariable = 'Proměnné';
  
  //FV - ZLV
  resSpracujFV = 'Tisk / Odeslat';

  //Process
  resABillingShowDialogPrevPrintText = 'Bude se tisknout další sestava.';
  resNotProcessNotRow = 'Doklad %s nemohl být zpracován, neobsahuje žádné řádky.';
  resProcessAgain = 'Jeden nebo více dokladů již bylo zpracováno'#13#10'Zpracovat je znovu?';
  resErrorPritnAll = 'Chyba při tisku pro vlastní potřebu...';
  resErrorPrint = 'Chyba při tisku...';
  resErrorPersonPDM = 'Není možné určit odesílatele pošty, protože agenda Odeslané pošty není správně nakonfigurovaná.' + #13#10 +
                      'Věnujte prosím pozornost sekci záložce Nastavení v modulu Evidence pošty.' + #13#10 +
                      'V tuto chvíli není možné pokračovat ve zpracovávání zásilek, které mají být odeslány fyzickou poštou.';
  resErroCreatePDM = 'Chyba při vytvoření odeslané pošty pro doklad %s. (%s)';
  resErroCreateExport = 'Chyba při vytvoření exportu pro doklad %s.';
  resCannotChangeStatus = 'Nepovedlo se změnit status na dokladu %s';

  //Commons
  resCanSygnDocument = 'Chyba při podepisování: %s';
  resNoCert = 'Nebyl vybraný certifikát, soubory nebyly podepsány.';
  resMessageErrorCaption = 'Při zpracování nastali chyby';
  resMessageOKCaption = 'Zpracování';
  resCanCreateDocument = 'Chyba při importu ISDOC ze souboru (%s)';
  resEndOK = 'H O T O V O';
  resSettingsGroupIssuedInvoice = 'Faktury vydané';
  resSettingsGroupIssuedDepositInvoice = 'Zálohové listy vydané';

  //Comons + Wizard
  resWizardLblCaption ='Hromadné zpracování faktur vydaných';
  resWizardLblIDICaption ='Hromadné zpracování zálohových listů vydaných';
  
  //Wizard
  resSelectCert = 'Certifikát k podpisu:';
  resWizardFormCaption = 'Odesílání faktur hromadně a elektronicky';
  resWizardFormIDICaption = 'Odesílání zálohových listů hromadně a elektronicky';
  resWizardLblDescription = 'Tato funkce zpracovává označené záznamy.'#13#10+
                            'Podle údaje v adresáři buď doklad fyzicky vytiskne přes definovanou sestavu'#13#10+
                            'a nebo zpracuje elektronicky v nastavené formě (ISDOC, ISDOCX, PDF)';
  resWizardPrintAll = 'Tisknout kopie všech dokladů pro vl. potřebu:';
  resWizardPrintAllAdd = #13#10 + '(jen pro ty posílané poštou)';
  resWizardPrint = 'Zpracovat tiskem pro poslání poštou:';
  resWizardEmail = 'Zpracovat pro odeslání elektronicky:';
  resWizardStatus = 'Zpracování:';
  resWizardProcess01 = 'Příprava dokladů';
  resWizardProcessPrintAll = 'Tisk kopií dokladů pro vlas. potřebu';
  resWizardProcess02 = 'Tisk dokladů';
  resWizardProcess03 = 'Vytváření záznamů v odeslané poště';
  resWizardProcess04 = 'Vytváření a podepisování dokladů';
  resWizardProcess05 = 'Vytváření emailů';
  resWizardbtnSettings = 'Nastavení';
  resWizardbtnSettingsReports = 'Nastavení reportů';
  resWizardBtnNext = 'Dále >';
  resWizardBtnCancel = 'Storno';

  //Settings reports
  resProcessingType = 'Typ procesu:';
  resDocType = 'Typ dokladu:';
  resOrdNumber = 'Por. číslo:';
  resExpression = 'Výraz:';
  resBtnEdit = 'Editovat';
  resCbeReportID = 'Title';
  resVariable = 'Proměnná';
  
  resCanFindDocCategory = 'Nepovedlo se dohledat kategorie dokumentů do které patří řada dokladů ''%s'' ';
  
// - Cosntanty pro práci se Storage (zapísané informace)
  cABillingPrintAll = 'A-Billing_PrintAll';
  cABillingPrint = 'A-Billing_Print';
  cABillingEmail = 'A-Billing_Export';
  cABillingIDIPrintAll = 'A-Billing_IDIPrintAll';
  cABillingIDIPrint = 'A-Billing_IDIPrint';
  cABillingIDIEmail = 'A-Billing_IDIExport';
  cABillingCanEditII = 'A-Billing_CanEditII';
  cABillingDeleteISDOC = 'A-Billing_DeleteISDOC';
  cABillingPrintAllOnlyForPrint = 'A-Billing_PrintAllOnlyForPrint';
  cABillingAlreadyBeenProcessed = 'A-Billing_AlreadyBeenProcessed';
  cABillingReportAll_ID = 'A-Billing_ReportAll_ID';
  cABillingPrinterAllName = 'A-Billing_PrinterAllName';
  cABillingShowPrintPreview = 'A-Billing_ShowPrintPreview';
  cABillingShowDialogPrevPrint = 'A-Billing_ShowDialogPrevPrint';
  cABillingSubject = 'A-Billing_Subject';
  cABillingMailBody = 'A-Billing_MailBody';
  cABillingExport_ID = 'A-Billing_Export_ID';
  cABillingDocumentDocQueueID = 'A-Billing_DocumentDocQueueID';
  cABillingMailAccount_ID = 'A-Billing_MailAccount_ID';
  cABillingReport_ID = 'A-Billing_Report_ID';
  cABillingReportPDF_ID = 'A-Billing_ReportPDF_ID';
  cABillingPrinterName = 'A-Billing_PrinterName';
  cABillingCreatePDM = 'A-Billing_CreatePDM';
  cABillingPDMDocQueue_ID = 'A-Billing_PDMDocQueue_ID';
  cABillingPDMProvider_ID = 'A-Billing_PDMProvider_ID';
  cABillingPDMIssuedContentType_ID = 'A-Billing_PDMIssuedContentType_ID';
  cABillingPriceList_ID = 'A-Billing_PriceList_ID';
  cABillingPostage = 'A-Billing_Postage';
  cABillingWeight = 'A-Billing_Weight';
  cABillingStoreName = 'A-Billing_StoreName';
  cABillingSelectCertificate = 'A-Billing_SelectCertificate';
  cABillingAttachDocumentFromIIToMail = 'A-Billing_Attach_Document_From_II_To_Mail';
  cABillingDocumentDocQueueFromIIToMail_ID = 'A-Billing_Document_Doc_Queue_From_II_To_Mail_ID';
  cABillingLinkedFilePath = 'A-Billing_LinkedFilePath';
  cABillingIDISubject = 'A-Billing_IDISubject';
  cABillingIDIMailBody = 'A-Billing_IDIMailBody';
  cABillingIDIReportAll_ID = 'A-Billing_IDIReportAll_ID';
  cABillingIDIExport_ID = 'A-Billing_IDIExport_ID';
  cABillingIDIReportPDF_ID = 'A-Billing_IDIReportPDF_ID';
  cABillingIDIDocumentDocQueueID = 'A-Billing_IDIDocumentDocQueueID';
  cABillingIDIMailAccount_ID = 'A-Billing_IDIMailAccount_ID';
  cABillingIDIAttachDocumentFromIIToMail = 'A-Billing_IDIAttach_Document_From_II_To_Mail';
  cABillingIDIDocumentDocQueueFromIIToMail_ID = 'A-Billing_IDIDocument_Doc_Queue_From_II_To_Mail_ID';
  cABillingIDILinkedFilePath = 'A-Billing_IDILinkedFilePath';
  cABillingIDIReport_ID = 'A-Billing_IDIReport_ID';
  cABillingIDIPrinterName = 'A-Billing_IDIPrinterName';
  cABillingIDICreatePDM = 'A-Billing_IDICreatePDM';
  cABillingIDIPDMDocQueue_ID = 'A-Billing_IDIPDMDocQueue_ID';
  cABillingIDIPDMProvider_ID = 'A-Billing_IDIPDMProvider_ID';
  cABillingIDIPDMIssuedContentType_ID = 'A-Billing_IDIPDMIssuedContentType_ID';
  cABillingIDIPriceList_ID = 'A-Billing_IDIPriceList_ID';
  cABillingIDIPostage = 'A-Billing_IDIPostage';
  cABillingIDIWeight = 'A-Billing_IDIWeight';
  cABillingLicenceNumber = 'A-Billing_LicenceNumber';
  
  cProcessII = 1;
  cProcessIDI = 2;
  cBadType = 'Error #1 - unknoun type';

begin
end.