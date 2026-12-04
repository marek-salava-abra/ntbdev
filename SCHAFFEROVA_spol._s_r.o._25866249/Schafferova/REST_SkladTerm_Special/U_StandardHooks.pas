uses
  'REST_SkladTerm.U_Func',
  'REST_SkladTerm.U_FuncJSON',
  'REST_SkladTerm_Special.U_Const',
  'StandardUnits.U_GetId',
  'eu.abra.mavy.libs.common';

// vraci ID rady, ktera se ma doplnit na doklad (POZOR, ne vzdy musi byt k dispozici ASourceDocument - melo by tedy vychazet z kombinace typu dokladu a scenare)
// ASourceDocType obsahuje typ zdrojoveho dokladu - tedy napr. prijemka pro naskl. do pozic - je vyplneno, pouze pokud dava smysl
// ASourceDocument obsahuje zdrojovy doklad - u volnych dokladu, zde muze byt take primo doklad, kteremu se rada nastavuje
// pokud se nic nevraci, pouzije se vychozi rada z konstant
function GetDocQueue_ID(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AJson: TJsonSuperObject; ASourceDocType: String = '';
  ASourceDocument: TNxCustomBusinessObject = nil; AStore_ID: String = ''): String;
begin
  Result := '';
end;

// AG-6802
// vraci ID strediska, ktere se ma doplnit na radek (POZOR, ne vzdy musi byt k dispozici ADocument - melo by tedy vychazet z kombinace typu dokladu a scenare)
// ADocument obsahuje hlavicku dokladu,
// pokud se nic nevraci, pouzije se vychozi stredisko z konstant
function GetDivision_ID(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; ADocument: TNxCustomBusinessObject = nil): String;
begin
  if AUser_ID in ['K000000102','4K00000101','I000000102','4K00000101'] then Result:='3000000102' else  //Bogusová, Měchová, Janošová středisko 002
  Result := STREDISKO_HLAVNI;
end;

// ziskani defaultního skladu pro volne doklady podle uzivatele
function getDefaultStoreForUser(AOS: TNxCustomObjectSpace; AUser_ID: String): String;
begin
  if (AUser_ID in ['K000000102','4K00000101','I000000102','4K00000101']) then Result:='6540000101' else  //Bogusová, Měchová, Janošová sklad 222
  Result := '6510000101';  //dočasně sklad 111
end;

// ziskani defaultní firmy pro volne doklady podle uzivatele
function getDefaultFirmForUser(AOS: TNxCustomObjectSpace; AUser_ID: String): String;
begin
  Result := '';
end;

// ziskani skladu podle uzivatele
function getStoreForUser(AOS: TNxCustomObjectSpace; AUser_ID: String): String;
begin
  if AUser_ID in ['K000000102','4K00000101','I000000102','4K00000101'] then Result:='6540000101' else   //Bogusová, Měchová, Janošová sklad 222
  Result := SKLAD_HLAVNI;
end;

// moznost zafiltrovani skladu, ktere uzivatel muze vybrat ze seznamu
// pokud funkce vrati True, zobrazi se v seznamu pouze sklady z AStoreIDs
function filterStoresForUser(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AStoreIDs: TStringList): Boolean;
begin
  Result := False;
end;

// podminka, kterou lze omezit pridavané artikly pri jejich nacteni kodem (getStoreCardInfo)
// AIsNewRow urcuje, zda jde o novy radek (napr. pri nacteni kodu ve scenarich s dokladem bude False, pokud bych nemel povoleno pridavat radky a nenacital
//   kod v obrazovce noveho radku (stisk tlacitka +). Pri volani v ramci specialniho parsovni je vzdy False
function StoreCard_Where(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AIsNewRow: Boolean): String;
begin
  Result := '';
end;

// podminka, kterou lze omezit pozice pri jejich nacteni kodem (get_StorePositionInfo)
function StorePosition_Where(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AQueryParams: TStringList): String;
begin
  Result := '';
end;

// umoznuje nadefinovat vlastni hledani v seznamu artiklu. Vzdy se zobrazuji pouze neskryte artikly
// ASearchStr obsahuje text, ktery skladnik zadal do vyhledavaciho pole
function ListStoreCards_Search(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID, ASearch: String): String;
begin
  Result := '';

  if Trim(ASearch) <> '' then
    Result := Result + nxCrLf +
      '  and (SC.' + cStoreCardInfoCodeField + COLLATION_AI + 'like ''%' + ASearch + '%''' + nxCrLf +
      '    or SC.Code' + COLLATION_AI + 'like ''%' + ASearch + '%''' + nxCrLf +
      '    or SC.' + cStoreCardInfoNameField + COLLATION_AI + 'like ''%' + ASearch + '%'')';
end;

// pole hlavičky dokladu - cislo dokladu, firma, kod firmy, provozovna
// druhy radek argumentu (Label) urcuji popisek
// treti radek urcuje hodnoty
function getHeaderSql_Fields(AOS: TNxCustomObjectSpace; AModule, ADocumentType, AUser_ID: String;
  var OFirmNameLabel, OFirmCodeLabel, OFirmOfficeLabel: String;
  var ODisplayName, OFirmName, OFirmCode, OFirmOffice: String): String;
begin
  // priklad
  //OFirmCodeLabel := QuotedStr('Kód firmy:');
  //OFirmCode := 'F.Code';
end;

// pole, ktere se bude zobrazovat v druhem radku v obrazovce vyberu pozice z jejich seznamu
function listStorePositions_SelectName(AOS: TNxCustomObjectSpace): String;
begin
  Result := 'LSP.Name';
end;

// hodnota druheho radku v obrazovce vyberu sarze (SB je SQL prefix tabulky StoreBatches)
function listStoreBatches_SpecificationField(AOS: TNxCustomObjectSpace; AModule, DocumentType, AUser_ID: String): String;
begin
  Result := 'SB.Specification';
end;

// nazev firmy pri zobrazeni v dokladech (F je SQL prefix tabulky Firms)
function get_FirmInfo_NameField(AOS: TNxCustomObjectSpace; AModule, DocumentType, AUser_ID: String): String;
begin
  Result := 'F.Name';
end;

// volitelna boolean hodnota prenasena s informaci o firme (pouzivano pouze ve specialech)
// vklada se do sloupce v SQL, tabulka Firms je pod aliasem F
function get_FirmInfo_AuxFields(AOS: TNxCustomObjectSpace; AModule, DocumentType, AUser_ID: String): String;
begin
  Result := '';
end;

// hodnota druheho radku v obrazovce vyberu firmy (F je SQL prefix tabulky Frims)
function listFirms_NameField(AOS: TNxCustomObjectSpace; AModule, DocumentType, AUser_ID: String): String;
begin
  Result := 'F.Name';
end;

// umoznuje nadefinovat vlastni hledani v seznamu firem. Vzdy se zobrazuji pouze neskryte firmy a firmy, ktere nejsou predkem
// ASearchStr obsahuje text, ktery skladnik zadal do vyhledavaciho pole
function listFirms_Search(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID, ASearchStr: String): String;
begin
  Result := '';

  if Trim(ASearchStr) <> '' then
    Result := Result + 'and (F.Code' + COLLATION_AI + 'like ''%' + ASearchStr + '%'' ' +
      '  or F.Name' + COLLATION_AI + 'like ''%' + ASearchStr + '%'') ';
end;

// text, ktery se ma predvyplnit do vyhledavani pri prvnim otevreni vyberu dokladu
function defaultSearchString_Prefill(AOS: TnxCustomObjectSpace; AModule, AUser_ID: String; ADocTypes: TStringList): String;
begin
  Result := '';
end;

// umoznuje pridat vlastni join, hlavne k vyuziti vlastniho hledani
function listDocQueue_Join(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// umoznuje nadefinovat vlastni hledani v seznamu dokladu
function listDocQueue_Search(AOS: TnxCustomObjectSpace; ADocType, ASearchStr, AModule, AUser_ID: String): String;
begin
  Result := '';

  if ABRA and (ADocType = DOC_JobOrder) then
    Result :=
      '   and SD.ReleasedAt$DATE > 0' + nxCrLf +
      '   and SD.FinishedAt$DATE = 0' + nxCrLf;

  if ASearchStr <> '' then
  begin
    if ((ADocType = DOC_JobOrder) or (ADocType = DOC_WorkshopSchedule)) then
    begin
      if ABRA then
        Result := Result +
          ' and (1 = 0' + nxCrLf;
      if not ABRA then
        Result := Result +
          ' and (SD.CodeID' + COLLATION_AI + 'like ''%' + ASearchStr + '%''' + nxCrLf;
    end
    else
      Result := Result +
        ' and (SD.Description' + COLLATION_AI + 'like ''%' + ASearchStr + '%''' + nxCrLf;

    if not (ADocType in [DOC_MainInvProtocol, DOC_PartialInvProtocol]) then
      Result := Result +
        '   or (F.Name' + COLLATION_AI + 'like ''%' + ASearchStr + '%'' ) ' + nxCrLf;

    Result := Result +
      '   or (DQ.Code' + CONCAT_STR + QuotedStr('-') + CONCAT_STR + 'cast(SD.OrdNumber as varchar(6))' +
        CONCAT_STR + QuotedStr('/') + CONCAT_STR + 'P.Code like ''%' + ASearchStr + '%''))';
  end;

  if (ADocType = DOC_BillOfDelivery) then begin
    if (AUser_ID in ['K000000102','4K00000101','I000000102','4K00000101']) then begin //Bogusová, Měchová, Janošová  4K00000101   8I10000101
      Result:= Result + ' and SD.DocQueue_ID =  ''GFI0000101''';   //DLSCT
    end else begin
      Result:= Result + ' and SD.DocQueue_ID =  ''CFE0000101''';   //DLLCT
    end;
  end;
  if (ADocType = DOC_ReceiptCard) then begin
    if (AUser_ID in ['K000000102','4K00000101','I000000102','4K00000101']) then begin //Bogusová, Měchová, Janošová
      Result:= Result + ' and SD.DocQueue_ID =  ''EFI0000101''';   //PRSCT
    end else begin
      Result:= Result + ' and SD.DocQueue_ID =  ''BFE0000101''';   //PRLCT
    end;
  end;

  //ESHOP
  if AModule = 'STD_BillOfDeliveryQueueEshop' then begin
    Result:= Result +
      ' and SD.ID IN (SELECT Parent_ID FROM StoreDocuments2 WHERE BusTransaction_ID = '+QuotedStr('1200000101')+
      ' and FlowType = 21 and Quantity > DeliveredQuantity)';
  end;

end;

// pole, ktera se maji ziskat v SELECTu, ale do ctecky se nedostanou (slouzi napriklad k vlastnimu razeni)
function listDocQueue_AuxNonVisibleFields(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := ' '''' as "Aux"';
end;

// razeni fronty dokladu
function listDocQueue_OrderBy(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := ' order by "FirmName", "DocDate$DATE" ';
end;

// pomocne joiny pro predchozi funkci listStorePositions_SelectName
function listStorePositions_Join(AOS: TNxCustomObjectSpace): String;
begin
  Result := '';
end;

// umoznuje pridat omezeni na seznam pozic
function listStorePositions_Search(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, AStore_ID, AStoreCard_ID,
  AStoreBatch_ID, AFirm_ID, ABusOrder_ID: String): String;
begin
  Result := '';
end;

// Zda se do dostupneho mnozstvi v seznamu pozic ma zahrnovat take rezervovane mnozstvi (standardne se rezervovane mnozstvi odecita od dostupneho)
// Pokud vraci False, dostupne mnozstvi je AvailableQuantity - ReservedQuantity, pokud True, dostupne mnozstvi je pouze AvailableQuantity
function listStorePositions_IncludeReservedQuantity(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// vlastni join pro funkci vracejici detail skladu
function get_StoreInfo_Join(AOS: TNxCustomObjectSpace; AModule, AUser_ID: String): String;
begin
  Result := '';
end;

// vlastni join pro funkci vracejici detail artiklu
function get_StoreCardInfo_Join(AOS: TNxCustomObjectSpace; AModule, AUser_ID: String): String;
begin
  Result := '';
end;

// pro vlastni urceni, zda je sklad polohovany
function get_StoreInfo_IsLogistic(AOS: TNxCustomObjectSpace; AModule, AUser_ID: String): String;
begin
  Result := 'S.IsLogistic';
end;

// pole obsahujici navrzenou "pozici z"
// standardne se bere z existujiciho Vyskladneni z pozic
function putQueueDocDetailStartPicking_StorePositionFromJoinField(AOS: TNxCustomObjectSpace; ADocType: String): String;
begin
  Result := 'LSD2.StorePosition_ID';
end;

// pole, ktere obsahuje informaci, zda u artiklu evidujeme doplnkovou informaci k seriovemu cislu (napr. IMEI)
function putQueueDocDetailStartPicking_StoreCardAuxInfoForSerNumField(AOS: TNxCustomObjectSpace): String;
begin
  Result := '''N''';
end;

// pole, do ktereho se uklada doplnkova informace k seriovemu cislu (objekt StoreBatch)
function putQueueDocDetailStopPicking_AuxInfoForSerNumField(AOS: TNxCustomObjectSpace): String;
begin
  Result := '';
end;

// vyraz pro serazeni polozek dokladu pri jeho nacteni do ctecky
function putQueueDocDetailStartPicking_RowsOrderBy(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  if ADocType = DOC_LogStoreTransfer then
    Result := PAD_LEFT('SD2.PosIndex', '0', 4)
  else if ADocType = DOC_PartialInvProtocol then
    Result := PAD_LEFT('coalesce(LSP.Code, ' + EMPTY_STRING + ')', '0', 30) + CONCAT_STR + PAD_LEFT('SC.Code', '0', 40) +
      CONCAT_STR + PAD_LEFT('coalesce(SB.Name, ' + EMPTY_STRING + ')', '0', 40) + nxCrLf
  else if ADocType = DOC_JobOrder then
    Result := PAD_LEFT('N.PosIndex', '0', 4) + CONCAT_STR + PAD_LEFT('NMI.PosIndex', '0', 4)
  else
    Result := PAD_LEFT('SD2.PosIndex', '0', 4) + CONCAT_STR + PAD_LEFT('coalesce(DRB.PosIndex, 0)', '0', 4) +
              CONCAT_STR + PAD_LEFT('coalesce(LSD2.PosIndex, 0)', '0', 4);
end;

// pole pro zobrazeni sarze (k sarzi lze pridat dalsi informace)
function putQueueDocDetailStartPicking_StoreBatchField(AOS: TNxCustomObjectSpace; AModule, ADocType: String): String;
begin
  //Result := 'coalesce(SB.Name, ' + EMPTY_STRING + ')';
  Result := 'coalesce(SB.Name ||'' ''|| ib_datetostring(SB.ExpirationDate$DATE,''DD.MM.YYYY''), ' + EMPTY_STRING + ')';
end;

// zda je mozne pridavat na doklad nove radky
function putQueueDocDetailStartPicking_CanAddItems(AOS: TNxCustomObjectSpace; AModuleName, ADocType: String): String;
begin
  Result := '''false''';
end;

// Umoznuje pro kazdy radek urcit, zda na nem lze zadad vyssi mnozstvi nez je zadane na dokladu - vklada se jako SQL fragment, radek
// dokladu je pod aliasem SD2, artikl pak pod aliasem SC
// Hodnoty, ktere je potreba vratit jsou stejne jako boolean v systemu (tedy A jako True, a N jako False)
function putQueueDocDetailStartPicking_CanEnterBiggerQuantity(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '''N''';
end;

// Umoznuje zadat pole, ktera uzivatel muze zmenit
// Lze pouzit pouze pokud NEjsou používány šarže a sér. čísla.
// Sklad lze také změnit pouze pokud potvrzuji celý řádek
// Otestovano pouze pro vydej a prevod! Prijem pravdepodovne NEbude fungovat!!
// Dostupne: StoreFrom
function putQueueDocDetailStartPicking_ChangeableFields(AModuleName: String): String;
begin
  Result := '''''';
end;

// funkce volana pred vytvorenim JSON z datasetu. Slouzi pro upravu dat pred odeslanim do ctecky
// POZOR - protoze dataset vznika z SQL dotazu, je velikost textovych poli nastavena dle vysledku a muze se stat, ze zde budete mit omezenou delku retezce!
// Volano ze dvou mist (ACalledFrom):
//   putQueueDocDetailStartPicking - Volano pri otevreni dokladu - ARows obsahuje radky dokladu
//   get_StoreCardInfo             -  Volano pri nacitani artiklu - ARows obsahuje nalezene artikly
procedure BeforeJSONCreate(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ACalledFrom: String; ARows: TMemTable);
begin
end;

// funkce volana pred odeslanim odpovedi. Umoznuje zmenit JSON pred odeslanim
procedure BeforeJSONSend(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AJson: TJSONSuperObject);
begin
end;

// jestli se pri ukoncovani zpracovani podle dokladu bude vytvaret polohovaci doklad na nezpracovane polozky
function putQueueDocDetailStopPicking_CreateLogStoreDocumentForNotPickedRows(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := True;
end;

// Nazev pole v BO radku skladoveho dokladu (typ boolean), do ktereho se pri ukoncovani zpracovani dokladu ulozi informace o tom, jestli byla polozka
// vyhledana nactenim caroveho kodu (a je tedy vetsi pravdepodobnost, ze obsluha skutecne drzela v ruce spravny artikl)
// nebo tuknutim prstem na polozku, coz je mene spolehlive.
// Pokud je navracena prazdna hodnota, tato informace se neulozi nikam (standardni chovani).
function putQueueDocDetailStopPicking_FieldForWasSelectedByBarcodeInfo(AOS: TNxCustomObjectSpace): String;
begin
  Result := '';
end;

// ktere pole zobrazim jako Aux text u hlavicky dokladu a zda ho lze menit
// pole mus byt primo na dokladu (tedy v SQL bude pouzit alias "SD.")
// u volnych prijmu a vydeju se ignoruje parametr ReadOnly
function StoreDocumentAuxTextField(AModule: String; var AReadOnly: boolean): String;
begin
  Result := '';
  AReadOnly := True;
end;

// AG-8210
// Umoznuje zobrazit volitelny text k radku/artiklu.
// Volano ze dvou mist (ACalledFrom):
//   getStoreCardInfoSql - Volano z informaci o artiklu, volnych scenaru a v nekterych pripadech pri dohledavani radku v
//                          ve scenarich dle dokladu - tam se ale na tento sloupec nebere zretel
//   getRowsSql          -  Volano pri otevreni dokladu (scenare podle dokladu)
// Dale je pak potreba nastavit, kde se ma zobrazit (zobrazi se pokud do promenne nastavis True):
//   ORowList       - Seznam radku
//   ORowDetail     - Obrazovka radku
//   OStoreCardInfo - Obrazovka Informace ze skladu
function StoreCardAuxText(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ACalledFrom: String;
  var ORowList, ORowDetail, OStoreCardInfo: Boolean): String;
begin
  Result := QuotedStr('');
  if ACalledFrom = 'getRowsSql' then begin
    Result := 'SC.Code';
    oRowList:= True;
  end;
end;

// Celkova hodnota a nadpis vlastni hodnoty v obrazovce Informace o skladu. Vždy by mělo vracet množství v hlavní jednotce artiklu.
// AType urcuje pro kterou cast se vola:
//   0 - Vola se pri zobrazeni artiklu (ID artiklu je ve sloupci SC.ID)
//   1 - Vola se pri zobrazeni sarze (ID sarze je ve sloupci SB.ID)
function AvailableInStock_SummaryCustomValue(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var ATitle: String; AType: Integer): String;
begin
  ATitle := QuotedStr('Ve výdeji');

  if AType = 0 then
    Result := '(select sum(SSC.BookedQuantity) / SU.UnitRate from StoreSubCards SSC where SSC.StoreCard_ID = SC.ID)'
  else
    Result := '(select sum(SSB.BookedQuantity) / SU.UnitRate from StoreSubBatches SSB where SSB.StoreBatch_ID = SB.ID)';
end;

// Hodnota pro jednotlive sklady v obrazovce Informace o skladu. Vždy by mělo vracet množství v hlavní jednotce artiklu.
// Doplnuje se do puvodniho dotazu a lze tedy pouzivat napr SSC.StoreCard_ID nebo SSC.Store_ID
// AType urcuje pro kterou cast se vola:
//   0 - Vola se pri zobrazeni artiklu (ID artiklu je ve sloupci SC.ID, vola se z tabulky StoreSubCards s aliasem SSC)
//   1 - Vola se pri zobrazeni sarze (ID sarze je ve sloupci SB.ID, vola se z tabulky StoreSubBatches s aliasem SSB)
function AvailableInStock_ByStoreCustomValue(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AType: Integer): String;
var
  mSql: String;
begin
  if AType = 0 then
    Result := 'SSC.BookedQuantity / SU.UnitRate'
  else
    Result := 'SSB.BookedQuantity / SU.UnitRate';
end;

// omezeni SQL dotazu vracejiciho dispozici na jednotlivych skladech
// SQL aliasy (Tabulka = Alias) -> Stores = S, StoreSubCards = SSC
function get_StoreCardInfo_ExtendedInfo_Where(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// Vola se po zjisteni dostupneho mnozstvi. Lze zde do fieldu Available vlozit vlastni dostupne mnozstvi, ktere se ve ctecce
// porovna se zadanym mnozstvim. Porovnani probiha v jednicove jednotce (tedy v hodnote, ktere je ulozenav poli Quantity
// v tabulkach StoreSubCards, LogStoreContents.
// AEnteredQuantityDifference indikuje rozdil mezi mnozstvim na radku a uzivatelem zadanym mnozstvim
// -1  - Zadane mnozstvi je mensi nez mnozstvi na radku
//  0  - Zadane mnozstvi je stejne jako mnozstvi na radku
//  1  - Zadane mnozstvi je vetsi nez mnozstvi na radku
// ASerialNumbers obsahuje seznam seriovych cisel na radku - tj. cisla pro ktera se bude hledat dostupne mnozstvi (fieldy: SerNum_ID, isProcessed)
// ASerialNumbersQuantity obsahuje seznam seriovych cisel se ziskanym dostupnym mnozstvim s fieldy: id, available
procedure get_AvailableQuantityHook(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, AStore_ID, AStorePosition_ID, AStorePositionTo_ID, AStoreCard_ID,
  AStoreBatch_ID, AStoreDocument2_ID: String; ASerialNumbers, ASerialNumbersQuantity: TMemTable; var ADS: TMemTable; AEnteredQuantityDifference: Integer; AEnteredQuantity: Double);
begin
end;

// Zda se ptat na vytvoreni dokladu pro nepotvrzene mnozstvi
function askForNewDocumentCreation(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// Zda vytvorit doklad na nezpracovane polozky v pripade, ze se ctecka nema ptat
function createNewDocument(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  if (AModule = 'STD_RefundedBillOfDeliveryQueue') and useBillOfDeliveryForRefunding then
    Result := False
  else
    Result := True;
end;

// seznam skladovych dokladu - hodnota pro zobrazeni v poli "Description"
function listDocQueue_Field_Description(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  if ADocType = DOC_JOBORDER then
  begin
    if not ABRA then
      Result := 'SD.CodeID';
  end
  else
    Result := 'SD.Description';
  if ADocType = DOC_BillOfDelivery then Result := 'coalesce(SD.X_LP_ExpeditionNote, '''')' ;
end;

// seznam skladovych dokladu - hodnota pro zobrazeni v poli "FirmName"
function listDocQueue_Field_FirmName(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := 'F.Name';
end;

// pridani vlastniho JOINu k hlavicce odesilane do ctecky
function putQueueDocDetailStartPicking_HeaderJoin(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// pridani vlastniho GROUP BY k hlavicce odesilane do ctecky
function putQueueDocDetailStartPicking_HeaderGroupBy(AOS: TnxCustomObjectSpace; AModule, AUser_ID: String): String;
begin
  Result := '';
end;

// SQL sloupce, ktere se pridaji k radkum (pouziti pro specialy) - na konci musi byt carka
function putQueueDocDetailStartPicking_rowsAuxFields(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// pridani vlastniho JOINu k radkum odesilanym do ctecky
function putQueueDocDetailStartPicking_Join(AOS: TnxCustomObjectSpace; AModule, AUser_ID: String): String;
begin
  Result := '';
end;

// pole urcujici kategorii artiklu (1 - Ser. cisla, 2 - Sarze)
// ACalledFrom - Misto, odkud je volano: getStoreCardInfoSql, getRowsSql (zde jsou dostupne i udaje z radku dokladu)
function putQueueDocDetailStartPicking_StoreCardCategory(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ACalledFrom: String): String;
begin
  Result := 'SC.Category';
end;

//
function get_StoreBatchInfo_customSql(ASql, AStoreCard_ID, AStoreBatch_ID: String;): String;
begin
  Result := ASql;
end;

// Hacek volany pred ulozenim dokladu (pred vytvarenim PRP, polohovaku a noveho oddeleneho dokladu se zbytkem polozek)
// ASDType je typ ukladaneho dokladu: 0 - puvodni doklad, 1 - oddeleny doklad na nezpracovane radky nebo nova prijemka z OV
// AJson obsahuje cely vstupni JSON (doklad vcetne radku)
// ARows obsahuje radky ze ctecky
procedure beforeSaveHook(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; ASD: TNxCustomBusinessObject; ASDType: Integer; AJson: TJSONSuperObject;
  ARows: TMemTable);
begin
end;

// Hacek volany pred ulozenim nove sarze
procedure putNewStoreBatch_beforeSaveHook(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; ABatch: TNxCustomBusinessObject);
begin
end;

// Hacek volany ihned po ulozeni dokladu
// ASDType je typ ukladaneho dokladu: 0 - puvodni doklad, 1 - oddeleny doklad na nezpracovane radky, PRV pri prevodu apod
procedure afterSaveHook(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; ADocument: TNxCustomBusinessObject; ASDType: Integer;
  AJson: TJSONSuperObject; ARows: TMemTable);
begin
end;

// umoznuje rucne zmenit doklad pred zmenou stavu do Vyskladneno. V pripade, ze vrati True, je stav zmenen, v pripade False stav jiz zmenen neni.
// ASDType je typ dokladu u ktereho se meni stav: 0 - puvodni doklad, 1 - oddeleny doklad na nezpracovane radky
// POZOR, v pripade ASDType = 0 neni ASDNew nacteny (je nil), takze je potreba si ho pripadne rucne nacist
function putQueueDocDetailStopPicking_changeSDStatus(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ASDNew_ID: String;
  ASDType: Integer; ASD, ASDNew: TNxCustomBusinessObject): Boolean;
begin
  Result := True;
end;

// vlastni ulozeni seriovych cisel
function putQueueDocDetailStopPicking_FillSerialNumbers(AOS: TNxCustomObjectSpace; mModule: String;
  AJsonSerNums: TJSONSuperObjectArray; ARow: TNxCustomBusinessObject; ADocRowBatches: TNxCustomBusinessMonikerCollection): Boolean;
var
  i: Integer;
begin
  Result := False;
end;

// zda je mozne editovat jiz potvrzenou polozku
function putQueueDocDetailStartPicking_isEditingProcessedItemAllowed(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// zda při příjmu nejdříve zkusit dohledat již existující sér. číslo před vytvořením nového
function isUsingExistingSerNumberAllowed: Boolean;
begin
  Result := True;
end;

// SQL sloupce, ktere se pridaji k hlavicce (pouziti pro specialy) - na konci musi byt carka
function HeaderAuxFields(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// SQL sloupec, ktery se doplni do promene AuxText2
// Volano ze dvou mist (ACalledFrom):
//   getStoreCardInfoSql - Volano z informaci o artiklu, volnych scenaru a v nekterych pripadech pri dohledavani radku v
//                          ve scenarich dle dokladu - tam se ale na tento sloupec nebere zretel
//   getRowsSql          -  Volano pri otevreni dokladu (scenare podle dokladu)
//   GetPartialInvProtocolsRowsSql - Volano pri nacitani radku scenare Inventarizace dle DIP
// Standardne se nikde nezobrazuje, urceno pro specialy nebo pro prenaseni udaju mezi ukladanym a oddelenym dokladem
function rowAuxText2(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ACalledFrom: String): String;
begin
  Result := '''''';
end;

// vlastni dohledavani artiklu v pripade, ze cStoreCardInfoSearchIn obsahuje X
// vracena hodnota by mela byt ID nalezeneho artiklu (pripadne muze vratit jejich seznam a aplikace pak vybere prvni, nebo da uzivateli na vyber)
// AWithStoreUnit urcuje, zda byla karta dohledana pres EAN nektere z jednotek. Pokud bude True
// bude informace o teto jednotce predana do aplikace a ta jednotku na radku zmeni (AG-2528)
function StoreCard_CustomSearch(ABarcode: String; var AWithStoreUnit: Boolean): String;
begin
  Result :=
    'select ' + FIRST_TOP(1) + ' SU.Parent_ID ' +
    'from StoreUnits SU ' +
    'join StoreEANs SE on SE.Parent_ID = SU.ID ' +
    'join StoreCards SC on SC.ID = SU.Parent_ID ' +
    'where SC.Hidden = ''N'' and SE.EAN = ' + QuotedStr(ABarcode);

  // priklad - hledani v X poli
  {Result:=
    'select ' + FIRST_TOP(1) + ' SC.ID ' +
    'from StoreCards SC ' +
    'where SC.Hidden = ''N'' and SC.X_EAN = ' + QuotedStr(ABarcode);}
end;

// Zda se ve scenarich Prevod vydej a Prevod volny jednofazovy ma vytvorit PRP. Pokud PRP jiz existuje, tak se aktualizuje
// podle upravene PRV
// Vklada se jako SQL fragment
function CreateTransferIn(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := QuotedStr('N');
end;

// Zda se ma zobrazit pole pro zadavani carovych kodu
function putQueueDocDetailStartPicking_showBarecodeField(AModule: String): boolean;
begin
  Result := True;
end;

// Vraci moduly, ve kterych se pouzije specialni parsovani, oddelene strednikem.
function specialBarcodeHandling(AUser_ID: String): String;
begin
  Result:= 'STD_BillOfDeliveryQueueEshop;STD_InfoFromStores;STD_ReceiptCardQueue;STD_BillOfDeliveryQueue;STD_ReceiptCardWithoutDoc;STD_BillOfDeliveryWithoutDoc;STD_InventorizationFree;STD_TransferQueue;STD_TransferInQueue;STD_TransferBetweenPositions;STD_InventorizationByDIP;STD_TransferWithoutDoc';
end;

// AG-14045
// Specialni parsovani EANu. K vracenemu ID karty a sarze se automaticky dohledaji vsechna potrebna pole
// U scenaru s doklady, se radek dohledava podle ID artiklu. Pokud ID artiklu zadane neni, radek se dohledava podle sarze / ser. cisla. Aby bylo mozne dohledat radek
// dle ser. cisla, musi byt na radku pouze jedno ser. cislo a stejne tak musi byt pouze jedno ser. cislo vraceno z tohoto skriptu.
// AInputValues - Dataset z aktualnimi hodnotami radku (pokud v na nem uz jsem). Obsahuje fieldy:
//   Document_ID=S10 - ID dokladu
//   Row_ID=S10 - ID radku
//   Firm_ID=S10 - ID firmy
//   StoreCard_ID=S10 - ID artiklu
//   StoreCardNew_ID=S10 - ID ciloveho artiklu pri zamene
//   StoreFrom_ID=S10 - ID skladu
//   StoreTo_ID=S10 - ID skladu
//   StorePositionFrom_ID=S10 - ID pozice
//   StorePositionTo_ID=S10 - ID pozice na
//   StoreBatch_ID=S10 - ID sarze
//   StoreBatchNew_ID=S10 - ID cilove sarze pri zamene
//   UnitCode=S10 - jednotka
//   UnitQuantityOriginal=F - puvodni mnozstvi
//   UnitQuantityActual=F - aktualne zadane mnozstvi
// OOutputValues - Dataset z výstupními hodnotami. Pokud vrátí více řádků, tak uživatel dostane ve čtečce na výběr, který řádek chce použít.
//     Pokud je vice radku, kazdy musi mit vyplneny artikl. Obsahuje fieldy:
//   StoreCard_ID=S10 - ID artiklu
//   StoreCardNew_ID=S10 - ID ciloveho artiklu pri zamene (pri vyplneni je potreba vracet i zdrojovy artikl v StoreCard_ID)
//   StoreBatch_ID=S10 - ID sarze
//   StoreBatchNew_ID=S10 - ID cilove sarze pri zamene (pri vyplneni je potreba vracet i zdrojovy artikl v StoreCard_ID)
//   StoreFrom_ID=S10 - ID skladu
//   StoreTo_ID=S10 - ID skladu na
//   StorePositionFrom_ID=S10 - ID pozice
//   StorePositionTo_ID=S10 - ID pozice na
//   UnitQuantity=F - mnozstvi
//   UnitCode=S5 - jednotka - zmeni se pouze u scenaru bez dokladu
//   StoreBatchAux=S500 - doplnkova informace k sarzi
//   StoreBatchExpirationDate=C - datum expirace sarze
//   DialogText=S500 - text dialogu zobrazeneho pri otevreni radku
//   DialogType=I - typ tohoto dialogu: 0 - Upozorneni s tlacitkem OK, 1 - Ano/ne, kdy vyber ne obrazovku radku zavre a vrati skladknika do detailu dokladu
//   NextStoreCardBarcode=S500 - pokud je vyplneno, pokusi se ctecka ulozit aktualni radek a zavola zpracovani retezce z tohoto fieldu (AG-10655)
//   SaveRow=B - umoznuje rovnou ulozit radek (AG-14495)
//   ShowUnitConversion=B - zobrazi zobrazeni prepoctu do zadane jednotky (AG-16359)
//   AuxJson=S1000 - prida se k informaci o artiklu, vyuziva se pouze u special
// POZOR - musis si sam ohlidat konzistenci -> napr. nemel bys vracet sklad pro frontove doklady
// AStoreBatchDataset, AStorePosition muze vratit kompletni objekt, aby se jiz nemusel dohledavat (napr. u prijmu, kdyz sarze jeste neexistuje.
//   ID ma ale vzdy prednost)
// OSerialNumbers slouží k vrácení sériových čísel (Fieldy: SerNum_ID, SerNumName, AuxText). Pokud se bude vytvářet nové sér. číslo (SerNum_ID bude prázdne),
//   tak se informace v AuxText ulozi do pole urceneho funkci putQueueDocDetailStopPicking_AuxInfoForSerNumField.
// funkce se pouziva take ve scenari ABRA_OneCodeQueue - v tomto pripade se ID dokladu vraci v promene OStoreCard_ID
procedure parseBarcodeForRowSpecial(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ABarcode: String;
  AInputValues, ACurrentSerialNumbers: TMemTable;
  OOutputValues: TMemTable;
  var AStoreBatchDataset, AStorePositionFromDataset, OSerialNumbers: TMemTable);
var
  mLogs: TStringList;
  mTempBarCodePrimary, mHIBCID, mExpirationDateStr, mSQLResult, mBarCode,mAIContent, mAICode,mDate,mStoreBatch_ID, mStoreCard_ID,mBatchName,mTempBarCode: String;
  mSerNumber,mBarCodeWithoutPrefix,mFirmPrefix,mOriginalStoreBatch_ID: string;
  mVelikostOddelovace, mStoreCardCategory, mDividing, mAILength, mPoziceOddelovace,mKoncovaPoziceOddelovace: integer;
  mUnitRate, mVaha, mQuantity,: extended;
  mStoreBatch, mStoreCardBO: TNxCustomBusinessObject;
  mExpirationDate: TDateTime;
  mIsSerNum: boolean;
begin
  //try
    //OUnitQuantity:= 1;
    OOutputValues.FieldByName('UnitQuantity').AsFloat:=  1;
    //mVaha:= 0;
    mQuantity:= 0;
    //mUnitRate:= 0;
    mBatchName:= '';
    mStoreCard_ID:= '';
    mStoreBatch_ID:= '';
    mOriginalStoreBatch_ID:= '';
    mExpirationDateStr:= '';
    mExpirationDate:= 0;

    mLogs:= TstringList.Create;
    mLogs.Add('Původní vstupní EAN: ' +ABarCode);

    mStoreCard_ID := MAVY_GetStoreCard_ID(AOS, ABarcode, False);
    if not NxIsEmptyOID(mStoreCard_ID) then
    begin
      mLogs.Add('Klasický EAN');
      OOutputValues.FieldByName('StoreCard_ID').AsString:=  mStoreCard_ID;
      OOutputValues.FieldByName('UnitQuantity').AsFloat:=  1;
      mLogs.Add('Nalezena karta: ' +mStoreCard_ID);
    end;

    //pokus o dohledání seriového čísla
    if NxIsEmptyOID(mStoreCard_ID) and ((ADocType = DOC_BillOfDelivery) or (ADocType = DOC_LogStoreTransfer) or (ADocType = DOC_PartialInvProtocol) or (ADocType = DOC_MainInvProtocol)) then
    begin
      mLogs.Add('Hledání podle šarže/ser.čísla');
      mSQLResult:= SQLSingleSelect(AOS, 'SELECT ID,StoreCard_ID,Name FROM StoreBatches WHERE Name =' + QuotedStr(ABarcode));
      mStoreBatch_ID:= NxToken(mSQLResult,';');
      mStoreCard_ID:= NxToken(mSQLResult,';');
      mBatchName:= mSQLResult;
      mLogs.Add('Skladová karta: '+mStoreCard_ID);
      mLogs.Add('šarže/ser.číslo: '+mStoreBatch_ID);
      mOriginalStoreBatch_ID:= AInputValues.FieldByName('StoreBatch_ID').AsString;
      if not NxIsEmptyOID(mStoreBatch_ID) then begin
        if not NxIsEmptyOID(mOriginalStoreBatch_ID) then begin
          if mOriginalStoreBatch_ID <> mStoreBatch_ID then
            RaiseException('Vybraná šarže neodpovídá vyplněné šarži na dokladu!')
          else begin
            OOutputValues.FieldByName('StoreCard_ID').AsString:=  mStoreCard_ID;
            OOutputValues.FieldByName('StoreBatch_ID').AsString:=  mStoreBatch_ID;
            OOutputValues.FieldByName('UnitQuantity').AsFloat:=  1;
          end;
        end
        else begin
          OOutputValues.FieldByName('StoreCard_ID').AsString:=  mStoreCard_ID;
          OOutputValues.FieldByName('StoreBatch_ID').AsString:=  mStoreBatch_ID;
          OOutputValues.FieldByName('UnitQuantity').AsFloat:=  1;
        end;
      end;
    end;

    // HIBC EAN začíná na +
    if ((Copy(ABarcode,1,1) = '*') or (Copy(ABarcode,1,1) = '+')or (Copy(ABarcode,1,3) = '%2B')or (Copy(ABarcode,1,3) = '%2A')) then
    begin
      mLogs.Add('HIBC EAN');
      mLogs.Add('***************************');
      mTempBarCode:= ABarcode;
      mLogs.Add('Původní vstup: ' + ABarCode);
      if (Copy(mTempBarCode,1,3) = '%2B')or (Copy(mTempBarCode,1,3) = '%2A') then
        mTempBarCode:= CFxInternet.URLDecode(mTempBarCode);
      mLogs.Add('Upravený EAN: '+mTempBarCode);


      //ořezání * ze začátku a konce kódu
      if Copy(mTempBarCode,1,1) = '*' then begin
        mLogs.Add('Byla nalezena hvězdička na ZAČÁTKU, ořezávám');
        mTempBarCode:= Copy(mTempBarCode,2,Length(mTempBarCode));
      end;
      if Copy(mTempBarCode,Length(mTempBarCode)-1,1) = '*' then begin
        mLogs.Add('Byla nalezena hvězdička na KONCI, ořezávám');
        mTempBarCode:= Copy(mTempBarCode,1,Length(mTempBarCode)-1);
      end;

      //validní HIBC musí začínat +
      if (Copy(mTempBarCode,1,1) = '+') then begin
        mTempBarCode:= Copy(mTempBarCode,2,Length(mTempBarCode)); // ořezání znaku + na začátku
        // zjištění typu HIBC - složený, primární, sekundární
        // musí obsahovat /, ale nesmí být na konci, takže i druhá podmínka
        if (not (Copy(mTempBarCode,1,1) = '$')) and (NxSearch(mTempBarCode, '/', [srAll],0) > 0) and (NxSearch(mTempBarCode, '/', [srAll],0) <> Length(mTempBarCode)) then begin
          mLogs.Add('Složený HIBC - obsahuje /');
          mTempBarCodePrimary:= mTempBarCode;
          mKoncovaPoziceOddelovace:= NxSearch(mTempBarCodePrimary, '/', [srAll],0);
          //mBarCode:= Copy(mTempBarCodePrimary,1, mKoncovaPoziceOddelovace-1);   //Schafferová neořezávat poslední číslo, které značí jednotku
          mBarCode:= Copy(mTempBarCodePrimary,1, mKoncovaPoziceOddelovace-2);

          mLogs.Add('Hledání podle původního EAN: ' +mBarCode);
          mStoreCard_ID := MAVY_GetStoreCard_ID(AOS, mBarCode, False);      //zde používám původní funkci pro dohledání EAN kódu, ale musel jsem si ji přejmenovat a vložit do této knihovny
          mLogs.Add('ID Skladové karty: ' +mStoreCard_ID);

          if NxIsEmptyOID(mStoreCard_ID) then begin
            mLogs.Add('Nenalezeno, hledání podle prefixu firmy.');
            mFirmPrefix:= Copy(mBarCode,1,4);
            mBarCodeWithoutPrefix:= Copy(mBarCode,5,Length(mBarCode));
            mLogs.Add('mFirmPrefix: '+mFirmPrefix);
            mLogs.Add('mBarCodeWithoutPrefix: '+mBarCodeWithoutPrefix);
            mStoreCard_ID:= SQLSingleSelect(AOS,'select ' + FIRST_TOP(1) + ' SU.Parent_ID ' +
                                                'from StoreUnits SU ' +'join StoreEANs SE on SE.Parent_ID = SU.ID ' +
                                                'join StoreCards SC on SC.ID = SU.Parent_ID ' +
                                                'where SC.Hidden = ''N'' and SE.X_HIBC_FirmPrefix = '+QuotedStr(mFirmPrefix)+
                                                ' and SE.EAN = ' + QuotedStr(mBarCodeWithoutPrefix));
          end;

          if NxIsEmptyOID(mStoreCard_ID) then begin
            mLogs.Add('Nenalezeno zkouším oříznout nulu na začátku');
            if Copy(mBarCode,1,1) = '0' then mBarCode:= NxTrimL(mBarCode,'0');                                 //GASTRO mají zadané všechny EANy bez 0 na začátku, tak ořežu
            mLogs.Add('Oříznutí nuly u nového EAN: ' +mBarCode);
            mStoreCard_ID := MAVY_GetStoreCard_ID(AOS, mBarCode, False);      //zde používám původní funkci pro dohledání EAN kódu, ale musel jsem si ji přejmenovat a vložit do této knihovny
            mLogs.Add('ID Skladové karty: ' +mStoreCard_ID);
          end;
          OOutputValues.FieldByName('StoreCard_ID').AsString:=  mStoreCard_ID;      //ID karty vkládám rovnou, pokud nenajde, tak vyhodí klasickou hlášku jako při nenalezené skladové kartě

          mKoncovaPoziceOddelovace:= NxSearch(mTempBarCode, '/', [srAll],0);
          mLogs.Add('mTempBarCode před ořezáním: ' + mTempBarCode);
          mTempBarCode:= Copy(mTempBarCode,mKoncovaPoziceOddelovace + 1,Length(mTempBarCode));
          mTempBarCode:= Copy(mTempBarCode,1,Length(mTempBarCode)-1);
          mLogs.Add('mTempBarCode po ořezáním: ' + mTempBarCode);

          //TODO: načítání data výroby - nachází se za /
          //pokud následujce další dělící /, musíme ořezat - to co je za ním, nás zatím nezajímá
          mKoncovaPoziceOddelovace:= NxSearch(mTempBarCode, '/', [srAll],0);
          if mKoncovaPoziceOddelovace > 0 then  mTempBarCode:= Copy(mTempBarCode,1,mKoncovaPoziceOddelovace - 1);

          mLogs.Add('Secondary mTempBarCode: ' + mTempBarCode);
          mHIBCID:= GetHIBCBatchAndExpiryDate(mTempBarCode, mIsSerNum, mBatchName, mExpirationDate);
          mLogs.Add('mHIBCID: ' + mHIBCID);
          mLogs.Add('mIsSerNumber: ' + BoolToStr(mIsSerNum));
          mLogs.Add('mBatchName: ' + mBatchName);
          mLogs.Add('mExpirationDate: ' + DateToStr(mExpirationDate));

          mLogs.Add('šarže | S/N: ' +mBatchName);
          if not NxIsBlank(mStoreCard_ID) then begin
            mStoreCardBO:= AOS.CreateObject(Class_StoreCard);
            mStoreCardBO.Load(mStoreCard_ID,nil);
            mStoreCardCategory:= mStoreCardBO.GetFieldValueAsInteger('Category');
            mStoreCardBO.Free;
            if (mStoreCardCategory = 1) or (mStoreCardCategory = 2) then begin
              if not NxIsBlank(mBatchName) then begin

                {if (AModule = 'STD_InfoFromStores') then begin
                  mLogs.Add('**MODUL: info o skladu **');
                  mSQLResult:= SQLSingleSelect(AOS, 'SELECT ID FROM StoreBatches WHERE StoreCard_ID = '+QuotedStr(oStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
                  mStoreBatch_ID:= mSQLResult;
                  mLogs.Add('Nalezená šarže | S/N: '+mStoreBatch_ID);
                  if not NxIsEmptyOID(mStoreBatch_ID) then begin
                    oStoreBatch_ID:= mStoreBatch_ID;
                  end;
                end;}

                //if ADocType IN [DOC_BillOfDelivery, DOC_OutgoingTransfer, DOC_IncomingTransfer, DOC_LogStoreTransfer, DOC_PartialInvProtocol] then begin
                if (ADocType = DOC_BillOfDelivery) or (ADocType = DOC_OutgoingTransfer) or (ADocType = DOC_IncomingTransfer) or (ADocType = DOC_LogStoreTransfer) or (ADocType = DOC_PartialInvProtocol) or (ADocType = DOC_MainInvProtocol) then begin
                  mLogs.Add('**Doklad je dodací list**');
                  if mStoreCardCategory = 2 then begin
                    mLogs.Add('Hledání podle šarže');
                    mSQLResult:= SQLSingleSelect(AOS, 'SELECT ID FROM StoreBatches WHERE StoreCard_ID = '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
                    mStoreBatch_ID:= mSQLResult;
                    mLogs.Add('Nalezená šarže: '+mStoreBatch_ID);
                    if not NxIsEmptyOID(mStoreBatch_ID) then begin
                      OOutputValues.FieldByName('StoreBatch_ID').AsString:=  mStoreBatch_ID;
                    end;
                  end
                  else begin
                    mLogs.Add('Hledání podle S/N');
                    mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
                    if not NxIsEmptyOID(mStoreBatch_ID) then begin
                      mLogs.Add('S/N nalezeno, odesílám data do čtečky');
                      AOS.SQLSelect2('SELECT ID,Name,'+QuotedStr('')+' FROM StoreBatches WHERE ID= ' + QuotedStr(mStoreBatch_ID),OSerialNumbers);
                    end;
                  end;
                end;

                if (ADocType = DOC_ReceiptCard)  then begin
                  mLogs.Add('**Doklad je příjemka**');
                  if mStoreCardCategory = 2 then begin
                    mLogs.Add('Hledání podle šarže');
                    mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
                    if NxIsEmptyOID(mStoreBatch_ID) then begin
                      mLogs.Add('Zakládám novou šarži ('+mBatchName+')');
                      mStoreBatch := AOS.CreateObject(Class_StoreBatch);
                      try
                        mStoreBatch.New;
                        mStoreBatch.Prefill;
                        mStoreBatch.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
                        mStoreBatch.SetFieldValueAsString('Name', mBatchName);
                        mStoreBatch.SetFieldValueAsBoolean('SerialNumber', False);
                        if mExpirationDate>0 then
                          mStoreBatch.SetFieldValueAsDateTime('ExpirationDate$DATE', mExpirationDate)
                        else
                          mStoreBatch.SetFieldValueAsDateTime('ExpirationDate$DATE', StrToDate('01.01.2100'));
                        mStoreBatch.Save;
                        OOutputValues.FieldByName('StoreBatch_ID').AsString:=  mStoreBatch.OID;
                        mLogs.Add('Byla vytvořena nová šarže ('+mBatchName+'): '+mStoreBatch.OID);
                      finally
                        mStoreBatch.Free;
                      end;
                    end
                    else begin
                      mLogs.Add('Šarže nalezena, odesílám do čtečky: ' +mStoreBatch_ID);
                      OOutputValues.FieldByName('StoreBatch_ID').AsString:=  mStoreBatch_ID;
                    end;
                  end
                  else begin
                    mLogs.Add('Hledání podle S/N');
                    mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
                    if not NxIsEmptyOID(mStoreBatch_ID) then begin
                      mLogs.Add('S/N nalezeno, odesílám data do čtečky');
                      AOS.SQLSelect2('SELECT ID,Name,'+QuotedStr('')+' FROM StoreBatches WHERE ID= ' + QuotedStr(mStoreBatch_ID),OSerialNumbers);
                    end
                    else begin
                      mLogs.Add('Zakládám nové S/N ('+mBatchName+')');
                      try
                        OSerialNumbers.Append;
                        OSerialNumbers.FieldByName('SerNum_ID').AsString:=  '';
                        OSerialNumbers.FieldByName('SerNumName').AsString:=  mBatchName;
                        OSerialNumbers.FieldByName('AuxText').AsString:=  '';
                        OSerialNumbers.Post;

                        mLogs.Add('Bylo vytvořeno nové S/N ('+mBatchName+')');
                      finally

                      end;
                    end;
                  end;
                end;
              end
              else begin
                mLogs.Add('V HIBC nebyla nalezena šarže!');
              end;
            end
            else begin
              mLogs.Add('Skladová karta není se šaržemi nebo S/N.');
            end;
          end;
        end
        else if Copy(mTempBarCode,1,1) = '$' then begin
          mLogs.Add('Sekundární HIBC - obsahuje $');
          mKoncovaPoziceOddelovace:= NxSearch(mTempBarCode, '/', [srAll],0);
          //pokud je v sekundárním kodu / brán jako oddělovač doplňkové informace (datum výroby), tak sekundární usekneme před znakem /
          //nutno ošetřit situaci, kdy je / pouze na konci a nic neznamená, potom je potřeba s ním naložit jako s každým jiným znakem, ořezáváme 2 poslední znaky
          if (mKoncovaPoziceOddelovace > 0) and (mKoncovaPoziceOddelovace < Length(mTempBarCode)) then
            mTempBarCode:= Copy(mTempBarCode,1,mKoncovaPoziceOddelovace-1)
          else
            mTempBarCode:= Copy(mTempBarCode,1,Length(mTempBarCode)-2);
          mHIBCID:= GetHIBCBatchAndExpiryDate(mTempBarCode, mIsSerNum, mBatchName, mExpirationDate);
          mLogs.Add('mIsSerNumber: ' + BoolToStr(mIsSerNum));
          mLogs.Add('mBatchName: ' + mBatchName);
          mLogs.Add('mExpirationDate: ' + DateToStr(mExpirationDate));

          mLogs.Add('šarže | S/N: ' +mBatchName);
          if not NxIsEmptyOID(AInputValues.FieldByName('StoreCard_ID').AsString) then begin
            mLogs.Add('Skladová karta načtená ze čtečky: '+AInputValues.FieldByName('StoreCard_ID').AsString);
            //získání třídy karty
            mStoreCardBO:= AOS.CreateObject(Class_StoreCard);
            mStoreCardBO.Load(AInputValues.FieldByName('StoreCard_ID').AsString,nil);
            mStoreCardCategory:= mStoreCardBO.GetFieldValueAsInteger('Category');
            mStoreCardBO.Free;

            if (mStoreCardCategory = 1) or (mStoreCardCategory = 2) then begin
              //if ADocType IN [DOC_BillOfDelivery, DOC_OutgoingTransfer, DOC_IncomingTransfer, DOC_LogStoreTransfer, DOC_PartialInvProtocol] then begin
              if (ADocType = DOC_BillOfDelivery) or (ADocType = DOC_OutgoingTransfer) or (ADocType = DOC_IncomingTransfer) or (ADocType = DOC_LogStoreTransfer) or (ADocType = DOC_PartialInvProtocol) or (ADocType = DOC_MainInvProtocol) then begin
                mLogs.Add('**Doklad je dodací list**');
                if mStoreCardCategory = 2 then begin
                  mLogs.Add('Hledání podle šarže');
                  mSQLResult:= SQLSingleSelect(AOS, 'SELECT ID FROM StoreBatches WHERE StoreCard_ID = '+QuotedStr(AInputValues.FieldByName('StoreCard_ID').AsString)+' and Name =' + QuotedStr(mBatchName));
                  mStoreBatch_ID:= mSQLResult;
                  mLogs.Add('Nalezená šarže: '+mStoreBatch_ID);
                  if not NxIsEmptyOID(mStoreBatch_ID) then begin
                    OOutputValues.FieldByName('StoreBatch_ID').AsString:= mStoreBatch_ID;
                    OOutputValues.FieldByName('StoreCard_ID').AsString:= AInputValues.FieldByName('StoreCard_ID').AsString;
                    //oUnitQuantity:= 1;
                  end;
                end
                else begin
                  mLogs.Add('Hledání podle S/N');
                  mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(AInputValues.FieldByName('StoreCard_ID').AsString)+' and Name =' + QuotedStr(mBatchName));
                  if not NxIsEmptyOID(mStoreBatch_ID) then begin
                    mLogs.Add('S/N nalezeno, odesílám data do čtečky');
                    AOS.SQLSelect2('SELECT ID,Name,'+QuotedStr('')+' FROM StoreBatches WHERE ID= ' + QuotedStr(mStoreBatch_ID),OSerialNumbers);
                  end;
                end;
              end;

              if ADocType = DOC_ReceiptCard then begin
                mLogs.Add('**Doklad je příjemka**');
                if not NxIsBlank(mBatchName) then begin
                  if mStoreCardCategory = 2 then begin
                    mLogs.Add('Hledání podle šarže');
                    mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(AInputValues.FieldByName('StoreCard_ID').AsString)+' and Name =' + QuotedStr(mBatchName));
                    if NxIsEmptyOID(mStoreBatch_ID) then begin
                      mLogs.Add('Zakládám novou šarži ('+mBatchName+')');
                      mStoreBatch := AOS.CreateObject(Class_StoreBatch);
                      try
                        mStoreBatch.New;
                        mStoreBatch.Prefill;
                        mStoreBatch.SetFieldValueAsString('StoreCard_ID', AInputValues.FieldByName('StoreCard_ID').AsString);
                        mStoreBatch.SetFieldValueAsString('Name', mBatchName);
                        mStoreBatch.SetFieldValueAsBoolean('SerialNumber', False);
                        if mExpirationDate>0 then
                          mStoreBatch.SetFieldValueAsDateTime('ExpirationDate$DATE', mExpirationDate)
                        else
                          mStoreBatch.SetFieldValueAsDateTime('ExpirationDate$DATE', StrToDate('01.01.2100'));
                        mStoreBatch.Save;
                        OOutputValues.FieldByName('StoreBatch_ID').AsString:= mStoreBatch.OID;
                        OOutputValues.FieldByName('StoreCard_ID').AsString:= AInputValues.FieldByName('StoreCard_ID').AsString;
                        OOutputValues.FieldByName('UnitQuantity').AsFloat:= 1;
                        mLogs.Add('Byla vytvořena nová šarže ('+mBatchName+'): '+mStoreBatch.OID);
                      finally
                        mStoreBatch.Free;
                      end;
                    end
                    else begin
                      mLogs.Add('Šarže nalezena, odesílám do čtečky:' +mStoreBatch_ID);
                      OOutputValues.FieldByName('StoreBatch_ID').AsString:= mStoreBatch_ID;
                      OOutputValues.FieldByName('StoreCard_ID').AsString:= AInputValues.FieldByName('StoreCard_ID').AsString;
                    end;
                  end
                  else begin
                    mLogs.Add('Hledání podle S/N');
                    mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(AInputValues.FieldByName('StoreCard_ID').AsString)+' and Name =' + QuotedStr(mBatchName));
                    if not NxIsEmptyOID(mStoreBatch_ID) then begin
                      mLogs.Add('S/N nalezeno, odesílám data do čtečky');
                      AOS.SQLSelect2('SELECT ID,Name,'+QuotedStr('')+' FROM StoreBatches WHERE ID= ' + QuotedStr(mStoreBatch_ID),OSerialNumbers);
                    end
                    else begin
                      mLogs.Add('Zakládám nové S/N ('+mBatchName+')');
                      try
                        OSerialNumbers.Append;
                        OSerialNumbers.FieldByName('SerNum_ID').AsString:=  '';
                        OSerialNumbers.FieldByName('SerNumName').AsString:=  mBatchName;
                        OSerialNumbers.FieldByName('AuxText').AsString:=  '';
                        OSerialNumbers.Post;

                        mLogs.Add('Bylo vytvořeno nové S/N ('+mBatchName+')');
                      finally

                      end;
                    end;
                  end;
                end
                else begin
                  mLogs.Add('V HIBC nebyla nalezena šarže!');
                end;
              end;
            end
            else begin
              mLogs.Add('Skladová karta není se šaržemi nebo ser. čísly.');
            end;
          end;
        end
        else begin
          mLogs.Add('Primární HIBC - neobsahuje $ na začátku');

          //mBarCode:= Copy(mTempBarCode,1, Length(mTempBarCode)); //Schafferová - neořezávat poslední dva znaky (jednotka + kontrolní číslo)
          mBarCode:= Copy(mTempBarCode,1, Length(mTempBarCode)-2);
          mLogs.Add('mBarCode: '+mBarCode);
          mStoreCard_ID := MAVY_GetStoreCard_ID(AOS, mBarcode, False);
          mLogs.Add('ID Skladové karty: ' +mStoreCard_ID);

          if NxIsEmptyOID(mStoreCard_ID) then begin
            mLogs.Add('Nenalezeno, hledání podle prefixu firmy.');
            mFirmPrefix:= Copy(mBarCode,1,4);
            mBarCodeWithoutPrefix:= Copy(mBarCode,5,Length(mBarCode));
            mLogs.Add('mFirmPrefix: '+mFirmPrefix);
            mLogs.Add('mBarCodeWithoutPrefix: '+mBarCodeWithoutPrefix);
            mStoreCard_ID:= SQLSingleSelect(AOS,'select ' + FIRST_TOP(1) + ' SU.Parent_ID ' +
                                                'from StoreUnits SU ' +'join StoreEANs SE on SE.Parent_ID = SU.ID ' +
                                                'join StoreCards SC on SC.ID = SU.Parent_ID ' +
                                                'where SC.Hidden = ''N'' and SE.X_HIBC_FirmPrefix = '+QuotedStr(mFirmPrefix)+
                                                ' and SE.EAN = ' + QuotedStr(mBarCodeWithoutPrefix));
          end;

          if NxIsEmptyOID(mStoreCard_ID) then begin
            mLogs.Add('Nenalezeno zkouším oříznout nulu na začátku');
            if Copy(mBarCode,1,1) = '0' then mBarCode:= NxTrimL(mBarCode,'0');
            mLogs.Add('Oříznutí nuly u nového EAN: ' +mBarCode);
            mStoreCard_ID := MAVY_GetStoreCard_ID(AOS, mBarCode, False);      //zde používám původní funkci pro dohledání EAN kódu, ale musel jsem si ji přejmenovat a vložit do této knihovny
            mLogs.Add('ID Skladové karty: ' +mStoreCard_ID);
          end;

          if not NxIsEmptyOID(mStoreCard_ID) then
          begin
            OOutputValues.FieldByName('StoreCard_ID').AsString:= mStoreCard_ID;
            OOutputValues.FieldByName('UnitQuantity').AsFloat:= 1;
            mLogs.Add('Nalezena karta: ' +mStoreCard_ID);
          end;
        end;
      end
      else begin
        mLogs.Add('HIBC není validní, neobsahuje na začátku +')
      end;
    end;

    // pokud začíná na 02 nebo 01, tak předpokládám, že se jedná o GS1 kód
    if (NxIsEmptyOID(mStoreCard_ID)) and ((Copy(ABarcode,1,2) = '02') or (Copy(ABarcode,1,2) = '01')) then
    begin
      mLogs.Add('GS1 EAN');
      mLogs.Add('***************************');
      mTempBarCode:= ABarCode;
      while not NxIsBlank(mTempBarCode)  do begin
        mLogs.Add('TempBarCode: ' + mTempBarCode);
        mKoncovaPoziceOddelovace:= 0;
        mAILength:= GetAILength(mTempBarCode, mAICode);
        mLogs.Add('AI: ' + mAICode);
        mLogs.Add('AI délka: ' + IntToStr(mAILength));
        mTempBarCode:= Copy(mTempBarCode, Length(mAICode)+1, Length(mTempBarCode));
        mLogs.Add('TempBarCode: ' + mTempBarCode);
        mKoncovaPoziceOddelovace:= NxSearch(mTempBarCode,'%1D',[srAll],0);
        mVelikostOddelovace:= 3;
        //nová verze čteček již neposílá v URL, ale v těle požadavku a tam se nyní vrací jiný string
        if mKoncovaPoziceOddelovace = 0 then begin
          mKoncovaPoziceOddelovace:= NxSearch(mTempBarCode,'\u001d',[srAll],0);
          mVelikostOddelovace:= 6;
        end;
        //nová verze čteček posílá 001d hexa (5.11.1)
        if mKoncovaPoziceOddelovace = 0 then begin
          mKoncovaPoziceOddelovace:= NxSearch(mTempBarCode,chr(29),[srAll],0);
          mVelikostOddelovace:= 1;
        end;
        mLogs.Add('Koncová pozice oddělovače: ' + IntToStr(mKoncovaPoziceOddelovace));
        if (mKoncovaPoziceOddelovace > 0) and (mKoncovaPoziceOddelovace-1<= mAILength) then begin
          mAILength := mKoncovaPoziceOddelovace;
          mAIContent:= Copy(mTempBarCode,1,mAILength-1);
          mLogs.Add('Podmínka je true');
          mTempBarCode:= Copy(mTempBarcode,mAILength + mVelikostOddelovace ,Length(mTempBarCode));
        end
        else begin
          mAIContent:= Copy(mTempBarCode,1,mAILength);
          mLogs.Add('Podmínka je false');
          mTempBarCode:= Copy(mTempBarcode,mAILength + 1 ,Length(mTempBarCode));
        end;
        mLogs.Add('AI obsah: '+ mAIContent);

        mLogs.Add('TempBarCode: '+ mTempBarCode);
        mLogs.Add('------------------------------');

        //získávání dat z parsování do proměnných
        if (mAICode = '01') or (mAICode = '02') then mBarCode:= mAIContent;
        {if Copy(mAICode,1,3) = '310' then begin
          case Copy(mAICode,4,1) of
            '0' : mDividing:= 1;
            '1' : mDividing:= 10;
            '2' : mDividing:= 100;
            '3' : mDividing:= 1000;
            '4' : mDividing:= 10000;
            '5' : mDividing:= 100000;
            '6' : mDividing:= 1000000;
            '7' : mDividing:= 10000000;
            '8' : mDividing:= 100000000;
            '9' : mDividing:= 1000000000;
          end;
          mVaha:= StrToFloat(mAIContent) / mDividing;
        end; }
        //if mAICode = '37' then mQuantity:= StrToFloat(mAIContent);
        if mAICode = '10' then mBatchName:= mAIContent;
        if mAICode = '21' then mSerNumber:= mAIContent;
        if mAICode = '17' then mExpirationDateStr:= mAIContent;

      end;
      mLogs.Add('*********************');
      mLogs.Add('Datum Expirace string: ' +mExpirationDateStr);
      mLogs.Add('Hledání podle původního EAN: ' +mBarCode);
      mStoreCard_ID := MAVY_GetStoreCard_ID(AOS, mBarCode, False);      //zde používám původní funkci pro dohledání EAN kódu, ale musel jsem si ji přejmenovat a vložit do této knihovny
      mLogs.Add('ID Skladové karty: ' +mStoreCard_ID);
      if NxIsEmptyOID(mStoreCard_ID) then begin
        mLogs.Add('Nenalezeno zkouším oříznout nulu na začátku');
        if Copy(mBarCode,1,1) = '0' then mBarCode:= Copy(mBarCode,2,Length(mBarCode));                                 //GASTRO mají zadané všechny EANy bez 0 na začátku, tak ořežu
        mLogs.Add('Oříznutí nuly u nového EAN: ' +mBarCode);
        mStoreCard_ID := MAVY_GetStoreCard_ID(AOS, mBarCode, False);      //zde používám původní funkci pro dohledání EAN kódu, ale musel jsem si ji přejmenovat a vložit do této knihovny
        mLogs.Add('ID Skladové karty: ' +mStoreCard_ID);
      end;
      OOutputValues.FieldByName('StoreCard_ID').AsString:= mStoreCard_ID;  //ID karty vkládám rovnou, pokud nenajde, tak vyhodí klasickou hlášku jako při nenalezené skladové kartě

      {
      if mQuantity > 0 then begin
        mLogs.Add('Množství ze segmentu 37: ' +FloatToStr(mQuantity));
        OUnitQuantity:= mQuantity;
      end;
      }
      mLogs.Add('šarže: ' +mBatchName);
      mLogs.Add('S/N: ' +mSerNumber);
      if not NxIsBlank(mStoreCard_ID) then begin
        mStoreCardBO:= AOS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mStoreCard_ID,nil);
        mStoreCardCategory:= mStoreCardBO.GetFieldValueAsInteger('Category');
        mStoreCardBO.Free;
        if (mStoreCardCategory = 1) or (mStoreCardCategory = 2) then begin
          if not NxIsBlank(mBatchName) or not NxIsBlank(mSerNumber) then begin

            {if (AModule = 'STD_InfoFromStores') then begin
              mLogs.Add('**MODUL: info o skladu **');
              mSQLResult:= SQLSingleSelect(AOS, 'SELECT ID FROM StoreBatches WHERE StoreCard_ID = '+QuotedStr(oStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
              mStoreBatch_ID:= mSQLResult;
              mLogs.Add('Nalezená šarže | S/N: '+mStoreBatch_ID);
              if not NxIsEmptyOID(mStoreBatch_ID) then begin
                oStoreBatch_ID:= mStoreBatch_ID;
              end;
            end;   }

            //if ADocType IN [DOC_BillOfDelivery, DOC_OutgoingTransfer, DOC_IncomingTransfer, DOC_LogStoreTransfer, DOC_PartialInvProtocol] then begin
            if (ADocType = DOC_BillOfDelivery) or (ADocType = DOC_OutgoingTransfer) or (ADocType = DOC_IncomingTransfer) or (ADocType = DOC_LogStoreTransfer) or (ADocType = DOC_PartialInvProtocol) or (ADocType = DOC_MainInvProtocol) then begin
              mLogs.Add('**Doklad je dodací list**');
              if mStoreCardCategory = 2 then begin
                if not NxIsBlank(mBatchName) then begin
                  mLogs.Add('Hledání podle šarže');
                  mSQLResult:= SQLSingleSelect(AOS, 'SELECT ID FROM StoreBatches WHERE StoreCard_ID = '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
                  mStoreBatch_ID:= mSQLResult;
                  mLogs.Add('Nalezená šarže: '+mStoreBatch_ID);
                  if not NxIsEmptyOID(mStoreBatch_ID) then begin
                    OOutputValues.FieldByName('StoreBatch_ID').AsString:= mStoreBatch_ID;
                  end;
                end;
              end
              else begin
                mLogs.Add('Hledání podle S/N');
                if not NxIsBlank(mSerNumber) then begin
                  mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mSerNumber));
                  if not NxIsEmptyOID(mStoreBatch_ID) then begin
                    mLogs.Add('S/N nalezeno, odesílám data do čtečky');
                    AOS.SQLSelect2('SELECT ID,Name,'+QuotedStr('')+' FROM StoreBatches WHERE ID= ' + QuotedStr(mStoreBatch_ID),OSerialNumbers);
                  end;
                end;
              end;
            end;

            if ADocType = DOC_ReceiptCard then begin
              mLogs.Add('**Doklad je příjemka**');
              if mStoreCardCategory = 2 then begin
                if not NxIsBlank(mBatchName) then begin
                  mLogs.Add('Hledání podle šarže');
                  if not NxIsBLank(mExpirationDateStr) then
                    //mExpirationDate:= StrToDateTime(Copy(mExpirationDateStr,5,2)+'.'+Copy(mExpirationDateStr,3,2)+'.'+Copy(mExpirationDateStr,1,2));
                    mExpirationDate:= MAVY_FormatDate(mExpirationDateStr);
                  mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mBatchName));
                  if NxIsEmptyOID(mStoreBatch_ID) then begin
                    mLogs.Add('Zakládám novou šarži ('+mBatchName+')');
                    mStoreBatch := AOS.CreateObject(Class_StoreBatch);
                    try
                      mStoreBatch.New;
                      mStoreBatch.Prefill;
                      mStoreBatch.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
                      mStoreBatch.SetFieldValueAsString('Name', mBatchName);
                      mStoreBatch.SetFieldValueAsBoolean('SerialNumber', False);
                        if mExpirationDate>0 then
                          mStoreBatch.SetFieldValueAsDateTime('ExpirationDate$DATE', mExpirationDate)
                        else
                          mStoreBatch.SetFieldValueAsDateTime('ExpirationDate$DATE', StrToDate('01.01.2100'));
                      mStoreBatch.Save;
                      OOutputValues.FieldByName('StoreBatch_ID').AsString:= mStoreBatch.OID;
                      mLogs.Add('Byla vytvořena nová šarže ('+mBatchName+'): '+mStoreBatch.OID);
                    finally
                      mStoreBatch.Free;
                    end;
                  end
                  else begin
                    mLogs.Add('Šarže nalezena, odesílám do čtečky');
                    OOutputValues.FieldByName('StoreBatch_ID').AsString:= mStoreBatch_ID;
                  end;
                end;
              end
              else begin
                if not NxIsBlank(mSerNumber) then begin
                  mLogs.Add('Hledání podle S/N');
                  mStoreBatch_ID := SQLSelectStr(AOS, 'select ID from StoreBatches where StoreCard_ID= '+QuotedStr(mStoreCard_ID)+' and Name =' + QuotedStr(mSerNumber));
                  if not NxIsEmptyOID(mStoreBatch_ID) then begin
                    mLogs.Add('S/N nalezeno, odesílám data do čtečky');
                    AOS.SQLSelect2('SELECT ID,Name,'+QuotedStr('')+' FROM StoreBatches WHERE ID= ' + QuotedStr(mStoreBatch_ID),OSerialNumbers);
                  end
                  else begin
                    mLogs.Add('Zakládám nové S/N ('+mSerNumber+')');
                    try
                      OSerialNumbers.Append;
                      OSerialNumbers.FieldByName('SerNum_ID').AsString:=  '';
                      OSerialNumbers.FieldByName('SerNumName').AsString:=  mSerNumber;
                      OSerialNumbers.FieldByName('AuxText').AsString:=  '';
                      OSerialNumbers.Post;

                      mLogs.Add('Bylo vytvořeno nové S/N ('+mSerNumber+')');
                    finally

                    end;
                  end;
                end;
              end;
            end;
          end
          else begin
            mLogs.Add('V GS1 nebyla nalezena šarže | S/N!');
          end;
        end
        else begin
          mLogs.Add('Skladová karta není se šaržemi nebo ser. čísly.');
        end;
      end;
    end;

    DateTimeToString(mDate,'YYYY-MM-DD hh.nn.ss',Now);
    mLogs.SaveToFile('C:\Flores\log-'+mDate+'.txt', TEncoding.UTF8 );
    mLogs.Free;

  {except
    DateTimeToString(mDate,'YYYY-MM-DD hh.nn.ss',Now);
    mLogs.Add('!!!!!!!!!!!!!!!ExceptionMessage: '+ ExceptionMessage);
    mLogs.SaveToFile('C:\Flores\log-'+mDate+'.txt', TEncoding.UTF8 );
    mLogs.Free;
  end;  }
end;

function MAVY_FormatDate(AISODateTime: string): TDateTime;
var
  mY, mM, mD: Integer;
begin;
  mY := StrToInt('20'+Copy(AISODateTime, 1, 2));
  mM := StrToInt(Copy(AISODateTime, 3, 2));
  mD := StrToInt(Copy(AISODateTime, 5, 2));
  if mD = 0 then
    Result:= EndOfAMonth(mY,mM)
  else
    Result := EncodeDate(mY, mM, mD);
end;

// MAVY: HIBC parsování šarže + data expirace
function GetHIBCBatchAndExpiryDate(ABarCode: String;var AIsSerNum: boolean; var ABatch:string; var AExpiryDate: TDateTime): String;
var
  mFirstChar, mSecondChar, mThirdChar, mFourthChar: string;
begin
  Result:='';
  try
    mFirstChar:= Copy(ABarcode,1,1);
    mSecondChar:= Copy(ABarcode,2,1);
    mThirdChar:= Copy(ABarcode,3,1);
    mFourthChar:= Copy(ABarcode,4,1);
    if mFirstChar = '$' then begin
      if mSecondChar = '$' then begin
        if mThirdChar = '7' then begin
          AIsSerNum:= false;
          ABatch:= Copy(ABarCode,4,Length(ABarCode));
          AExpiryDate:= 0;
          Result:= '$$7';
        end
        else if mThirdChar = '6' then begin
          AIsSerNum:= false;
          ABarCode:= Copy(ABarCode,4,Length(ABarCode));
          ABatch:= Copy(ABarCode,8,Length(ABarCode));
          AExpiryDate:= 0;  //YYJJJHH
          Result:= '$$6';
        end
        else if mThirdChar = '5' then begin
          AIsSerNum:= false;
          ABarCode:= Copy(ABarCode,4,Length(ABarCode));
          ABatch:= Copy(ABarCode,6,Length(ABarCode));
          AExpiryDate:= 0;   //YYJJJ
          Result:= '$$5';
        end
        else if mThirdChar = '4' then begin
          AIsSerNum:= false;
          ABarCode:= Copy(ABarCode,4,Length(ABarCode));
          ABatch:= Copy(ABarCode,9,Length(ABarCode));
          try
            AExpiryDate:= MAVY_FormatDate(ABarCode); // StrToDate(Copy(ABarCode,5,2)+'.'+Copy(ABarCode,3,2)+'.'+Copy(ABarCode,1,2)); //YYMMDDHH - hodiny ořežeme
          except
            AExpiryDate:= 0;
          end;
          Result:= '$$4';
        end
        else if mThirdChar = '3' then begin
          AIsSerNum:= false;
          ABarCode:= Copy(ABarCode,4,Length(ABarCode));
          ABatch:= Copy(ABarCode,7,Length(ABarCode));
          try
            AExpiryDate:= MAVY_FormatDate(ABarCode); //StrToDate(Copy(ABarCode,5,2)+'.'+Copy(ABarCode,3,2)+'.'+Copy(ABarCode,1,2));      //YYMMDD
          except
            AExpiryDate:= 0;
          end;
          Result:= '$$3';
        end
        else if mThirdChar = '2' then begin
          AIsSerNum:= false;
          ABarCode:= Copy(ABarCode,4,Length(ABarCode));
          ABatch:= Copy(ABarCode,7,Length(ABarCode));
          try
            //AExpiryDate:= StrToDate(Copy(ABarCode,3,2)+'.'+Copy(ABarCode,1,2)+'.'+Copy(ABarCode,5,2));   //MMDDYY
            AExpiryDate:= MAVY_FormatDate(Copy(ABarCode,5,2)+Copy(ABarCode,1,2)+Copy(ABarCode,3,2))
          except
            AExpiryDate:= 0;
          end;
          Result:= '$$2';
        end
        else if mThirdChar = '+' then begin
          if mFourthChar = '7' then begin
            AIsSerNum:= true;
            ABatch:= Copy(ABarCode,4,Length(ABarCode));
            AExpiryDate:= 0;
            Result:= '$$+7';
          end
          else if mFourthChar = '6' then begin
            AIsSerNum:= true;
            ABarCode:= Copy(ABarCode,5,Length(ABarCode));
            ABatch:= Copy(ABarCode,8,Length(ABarCode));
            AExpiryDate:= 0;
            Result:= '$$+6';
          end
          else if mFourthChar = '5' then begin
            AIsSerNum:= true;
            ABarCode:= Copy(ABarCode,5,Length(ABarCode));
            ABatch:= Copy(ABarCode,6,Length(ABarCode));
            AExpiryDate:= 0;
            Result:= '$$+5';
          end
          else if mFourthChar = '4' then begin
            AIsSerNum:= true;
            ABarCode:= Copy(ABarCode,5,Length(ABarCode));
            ABatch:= Copy(ABarCode,9,Length(ABarCode));
            AExpiryDate:= 0; //YYMMDDHH
            Result:= '$$+4';
          end
          else if mFourthChar = '3' then begin
            AIsSerNum:= true;
            ABarCode:= Copy(ABarCode,5,Length(ABarCode));
            ABatch:= Copy(ABarCode,7,Length(ABarCode));
            AExpiryDate:= 0;     //YYMMDD
            Result:= '$$+3';
          end
          else if mFourthChar = '2' then begin
            AIsSerNum:= true;
            ABarCode:= Copy(ABarCode,5,Length(ABarCode));
            ABatch:= Copy(ABarCode,7,Length(ABarCode));
            AExpiryDate:= 0;   //MMDDYY
            Result:= '$$+2';
          end
          else begin
            AIsSerNum:= true;
            ABarCode:= Copy(ABarCode,4,Length(ABarCode));
            ABatch:= Copy(ABarCode,5,Length(ABarCode));
            AExpiryDate:= 0;   //MMYY
            Result:= '$$+';
          end;
        end
        else begin
          AIsSerNum:= false;
          ABarCode:= Copy(ABarCode,3,Length(ABarCode));
          ABatch:= Copy(ABarCode,5,Length(ABarCode));
          try
            //AExpiryDate:= StrToDate('01.'+Copy(ABarCode,1,2) + '.' + Copy(ABarCode,3,2));   //MMYY
            AExpiryDate:= EndOfAMonth(StrToInt('20'+Copy(ABarCode,3,2)),StrToInt(Copy(ABarCode,1,2)));   //MMYY   + poslední den v měsíci
          except
            AExpiryDate:= 0;
          end;
          Result:= '$$';
        end;
      end
      else if mSecondChar = '+' then begin
        AIsSerNum:= true;
        ABatch:= Copy(ABarCode,3,Length(ABarCode));
        AExpiryDate:= 0;
        Result:= '$+';
      end
      else begin
        AIsSerNum:= false;
        ABatch:= Copy(ABarCode,2,Length(ABarCode));
        AExpiryDate:= 0;
        Result:= '$';
      end;
    end;
  finally
  end;
end;


// MAVY: zjištění délky AI pro GS1
function GetAILength(ABarCode: String;var AAI:string): Integer;
var
  mFirstChar, mSecondChar, mThirdChar, mFourthChar: string;
begin
  try
    mFirstChar:= Copy(ABarcode,1,1);
    mSecondChar:= Copy(ABarcode,2,1);
    if mFirstChar = '0' then begin
      if mSecondChar = '0' then begin
        AAI:= '00';
        Result:= 18;
      end;
      if mSecondChar = '1' then begin
        AAI:= '01';
        Result:= 14;
      end;
      if mSecondChar = '2' then begin
        AAI:= '02';
        Result:= 14;
      end;
    end;
    if mFirstChar = '1' then begin
      if mSecondChar = '0' then begin
        AAI:= '10';
        Result:= 20;
      end;
      if mSecondChar = '1' then begin
        AAI:= '11';
        Result:= 6;
      end;
      if mSecondChar = '2' then begin
        AAI:= '12';
        Result:= 6;
      end;
      if mSecondChar = '3' then begin
        AAI:= '13';
        Result:= 6;
      end;
      if mSecondChar = '5' then begin
        AAI:= '15';
        Result:= 6;
      end;
      if mSecondChar = '7' then begin
        AAI:= '17';
        Result:= 6;
      end;
    end;
    if mFirstChar = '2' then begin
      if mSecondChar = '0' then begin
        AAI:= '20';
        Result:= 2;
      end;
      if mSecondChar = '1' then begin
        AAI:= '21';
        Result:= 20;
      end;
    end;
    if mFirstChar = '3' then begin
      if mSecondChar = '0' then begin
        AAI:= '30';
        Result:= 8;
      end;
      if mSecondChar = '1' then begin
        mThirdChar:= Copy(ABarcode,3,1);
        if mThirdChar = '0' then begin
          mFourthChar:= Copy(ABarcode,4,1);
          AAI:= '310'+mFourthChar;
          Result:= 6;
        end;
      end;
      if mSecondChar = '7' then begin
        AAI:= '37';
        Result:= 8;
      end;
    end;

    if Result = 0 then begin
      AAI:= 'Nenalezeno';
      Result:= 1;
    end;
  finally
  end;
end;

// MAVY: musím si přidat vyhledávání EAN, protože nejde použít knihovna v REST_SkladTerm.U_StoreCard
function MAVY_GetStoreCard_ID(AOS: TNxCustomObjectSpace; ABarcode: String; AIsId: Boolean): String;
var
  mResult: String;

  function iGetStoreCardBySQL(APreviousSC_ID: String; ASQL: String): String;
  begin
    // pokud bylo ID nalezeno v nejakem drivejsim dotazu, uz zadny dalsi dotaz nezkousime a vracime predchozi ID
    if CFxOID.IsEmpty(APreviousSC_ID) then
      Result := SQLSelectStr(AOS, ASQL)
    else
      Result := APreviousSC_ID;
  end;
begin
  mResult := '';
  // pokud mame predane primo ID artiklu, jen overime, ze existuje
  if AIsId then
  begin
    mResult := iGetStoreCardBySQL(mResult,
      'select ' + FIRST_TOP(1) + ' SC.ID ' +
      'from StoreCards SC ' +
      'where SC.ID = ' + QuotedStr(ABarcode));
  end
  // jinak hledame v dalsich udajich podle konfigurace
  else begin
    // hledame v EAN
    if pos('E', cStoreCardInfoSearchIn) <> 0 then
      mResult := iGetStoreCardBySQL(mResult,
        'select ' + FIRST_TOP(1) + ' SU.Parent_ID ' +
        'from StoreUnits SU ' +
        'join StoreEANs SE on SE.Parent_ID = SU.ID ' +
        'join StoreCards SC on SC.ID = SU.Parent_ID ' +
        'where SC.Hidden = ''N'' and SE.EAN = ' + QuotedStr(ABarcode) +
        ' ' + FIRST_TOP_ORACLE(1));

    // hledame ve vyrobnich prikazech, bereme artikl prvniho produktu
    if pos('V', cStoreCardInfoSearchIn) <> 0 then
      mResult := iGetStoreCardBySQL(mResult,
        'select ' + FIRST_TOP(1) + ' JOP.StoreCard_ID ' +
        'from PRFJobOrders JO ' +
        'join PRFContainerProducts JOP on JOP.Parent_ID = JO.ID ' +
        'where JO.CodeID = ' + QuotedStr(ABarcode) + ' and JOP.DocumentType = ''JP'' ' +
        'order by JOP.PosIndex ' +
        ' ' + FIRST_TOP_ORACLE(1));

    // hledame v kodu artiklu
    if pos('C', cStoreCardInfoSearchIn) <> 0 then
      mResult := iGetStoreCardBySQL(mResult,
        'select ' + FIRST_TOP(1) + ' SC.ID ' +
        'from StoreCards SC ' +
        'where SC.Hidden = ''N'' and SC.Code = ' + QuotedStr(ABarcode) +
        ' ' + FIRST_TOP_ORACLE(1));

    // hledame ve vlastnim hledani
    if pos('X', cStoreCardInfoSearchIn) <> 0 then
      mResult := iGetStoreCardBySQL(mResult,
        StoreCard_CustomSearch(ABarcode, False));
  end;

  Result := mResult;
end;

// Predvyplneni pozice na radku - ID skladu (10znaku) + ID pozice (10 znaku) + nazev pozice
function putQueueDocDetailStartPicking_defaultPosition(): String;
begin
  Result := '';
end;

// jestli pri ziskavani dostupneho mnozstvi na pozici odecitat rezervovane mnozstvi
function checkReservedQuantityInPositions: Boolean;
begin
  Result := True;
end;

// zapnuti logovano do souboru - nelze pouzit pro obecne logovani
function enableLogging(AOS: TNxCustomObjectSpace; AUser_ID: String): Boolean;
begin
  Result := False;
end;

function customGetHeaderSql(AOS: TNxCustomObjectSpace; AModule, ADoc_ID, ADocType, AAuxField: String; AAuxReadOnly: Boolean; AChangeableFields: String): String;
begin
  Result := '';
end;

function customGetRowsSql(AOS: TNxCustomObjectSpace; AModule, AUser_Id, ADocType, AOriginalSql: String; var AWhere: String): String;
begin
  Result := '';
end;

// Hacek volany po vytvoreni rozpadleho dokladu a nastaveni poli v jeho hlavicce
// AJson obsahuje kompletni JSON ze ctecky, ARows obsahuje radky z tohoto JSONu prevedene do datasetu
procedure putQueueDocDetailStopPicking_afterSDNewCreateHook(AOS: TNxCustomObjectSpace; AModule: String; ASD, ASDNew: TNxCustomBusinessObject;
  AJson: TJSONSuperObject; ARows: TMemTable);
begin
end;

function canAddNewBatch(AOS: TNxCustomObjectSpace; AModule: String): String;
begin
  Result := '''true''';
end;

// v kterych scenarich se ma zobrazit nabizet rucni vyber ze ser. cisel
function showSerNumberSelection(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  if ADocType in [DOC_ReceiptCard, DOC_LogStoreInput, DOC_RefundedBillOfDelivery, DOC_IncomingTransfer] then
    Result := False
  else
    Result := True;
end;

// AG-11868
// Umoznuje zobrazit dialog pri ukladani radku (repektive pri volani kontroly dostupneho mnozstvi)
// Parametry k vyplneni:
//   ODialogTitle - Text dialogu (max. 50 znaku)
//   ODialogText - Text dialogu (max. 500 znaku)
//   ODialogType - Typ dialogu:
//     0 - Pouze tlacitko OK (po stisku aplikace bezi standardne dale)
//     1 - Tlacitka ANO (aplikace bezi standardne dale) a NE (uzivatel se vrati do obrazovky radku)
procedure DialogOnRowSave(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, AStoreDocument2_ID, AStoreCard_ID, AStoreBatch_ID, AStore_ID,
  AStorePosition_ID, AStorePositionTo_ID: String; AEnteredQuantity: Double; AIsEditing: Boolean; var ODialogTitle, ODialogText: String;
  var ODialogType: Integer);
begin
end;

// AG-10790
// umoznuje ve scenarich po stisku Ok zobrazit dialog pro vyplneni hodnot. Dataset je v Edit modu.
// ARow - JSON s informacemi o aktuálně ukládaném řádku. POZOR - v pripade, ze se zavola ze zakaznickeho scenare, muze zde byt
//   pouze pole seriovych cisel.
// OValues obsahuje jednoliva zadavatelna pole dialogu - dataset ma nasledujici fieldy:
//   type         - typ pole: number,decimalNumber,text,roll
//   label        - popisek pole
//   field        - pole na BO, do ktereho se ulozi zadana hodnota
//   dbValue      - nazev sloupce z DB, kterym se ma predvyplnit hodnota pole (napr. SC.Description) - nefunguje pro vyber z ciselniku (roll)
//   intValue     - hodnota pole v pripade typu number
//   doubleValue  - hodnota pole v pripade typu decimalNumber
//   stringValue  - hodnota pole v pripade typu text, nebo roll - v pripade typu roll je zde ulozen kod vybraneho zaznamu
//   rollValueId  - pouzivano pouze v pripade typu roll - je zde ulozeno ID vybraneho zaznamu
//   rollName     - pouzivano pouze v pripade typu roll - ciselnik, ktery se ma otevrit v pripade klepnuti (hodnota se preda do funkce REST_SkladTerm_Special.U_DialogRolls)
//
// vzdy musi byt vyplnena vsechna pole (tedy v pripade pouziti typu number musi byt stejne vyplnen rollName atd. - toto plati minimalne pro FLORES, ktery
// nevyplnenim polim pri prevodu do JSON dava nesmyslne hodnoty
//
// hodnoty pro ciselniky se zadavaji v REST_SkladTerm_Special.U_DialogRolls, je zde i ukazka
procedure RowDialog(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; ARow: TJSONSuperObject; var OValues: TMemTable);
begin
end;

// umoznuje ve scenarich po stisku Ulozit zobrazit dialog - dialog se zobrazi, pokud je vracen neprazdny retezec
// nebo pokud je v datasetu OValues alespon jeden radek
// Result obsahuje text zobrazeneho dialogu
// OValues obsahuje jednoliva zadavatelna pole dialogu - dataset ma nasledujici fieldy:
//   type         - typ pole: number,text,roll
//   label        - popisek pole
//   field        - pole na BO, do ktereho se ulozi zadana hodnota
//   intValue     - hodnota pole v pripade typu number
//   stringValue  - hodnota pole v pripade typu text, nebo roll - v pripade typu roll je zde ulozen kod vybraneho zaznamu
//   rollValueId  - pouzivano pouze v pripade typu roll - je zde ulozeno ID vybraneho zaznamu
//   rollName     - pouzivano pouze v pripade typu roll - ciselnik, ktery se ma otevrit v pripade klepnuti (hodnota se preda do funkce REST_SkladTerm_Special.U_DialogRolls)
//
// vzdy musi byt vyplnena vsechna pole (tedy v pripade pouziti typu number musi byt stejne vyplnen rollName atd. - toto plati minimalne pro FLORES, ktery
// nevyplnenim polim pri prevodu do JSON dava nesmyslne hodnoty
//
// hodnoty pro ciselniky se zadavaji v REST_SkladTerm_Special.U_DialogRolls, je zde i ukazka
function DialogOnDocSave(AOS: TNxCustomObjectSpace; ADocType, AModule, AUser_ID, ADoc_ID: String; var OValues: TMemTable): String;
begin
  Result := '';

  // priklad pouziti pro vsechna pole
  {OValues.Edit;

  OValues.Append;
  OValues.FieldByName('type').AsString := 'number';
  OValues.FieldByName('label').AsString := 'Číslo:';
  OValues.FieldByName('field').AsString := 'X_Integer';
  OValues.FieldByName('intValue').AsInteger := 5;

  OValues.FieldByName('stringValue').AsString := '';
  OValues.FieldByName('rollValueId').AsString := '';
  OValues.FieldByName('rollName').AsString := '';

  OValues.Append;
  OValues.FieldByName('type').AsString := 'text';
  OValues.FieldByName('label').AsString := 'Text:';
  OValues.FieldByName('field').AsString := 'Description';
  OValues.FieldByName('stringValue').AsString := 'string2';

  OValues.FieldByName('intValue').AsInteger := 0;
  OValues.FieldByName('rollValueId').AsString := '';
  OValues.FieldByName('rollName').AsString := '';

  OValues.Append;
  OValues.FieldByName('type').AsString := 'roll';
  OValues.FieldByName('label').AsString := 'Způs. dopravy:';
  OValues.FieldByName('field').AsString := 'TransportationType_ID';
  OValues.FieldByName('stringValue').AsString := 'O1';
  OValues.FieldByName('rollValueId').AsString := '00000O1000';
  OValues.FieldByName('rollName').AsString := 'Transport';

  OValues.FieldByName('intValue').AsInteger := 0;

  // vsechna dostupna pole
  OValues.FieldByName('type').AsString := '';
  OValues.FieldByName('label').AsString := '';
  OValues.FieldByName('field').AsString := '';
  OValues.FieldByName('intValue').AsInteger := 0;
  OValues.FieldByName('stringValue').AsString := '';
  OValues.FieldByName('rollValueId').AsString := '';
  OValues.FieldByName('rollName').AsString := '';
  OValues.Post;}
end;

// umoznuje vypnout editaci mnozstvi radku
function DisableQuantityEdit(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '''false''';
end;

// umozni pri ukladani dokladu ignorovat nektere radky. Pokud je vraceno true, je radek pri ukladani ignorovan (nic se na nem nemeni)
function putQueueDocDetailStopPicking_IgnoreRow(AOS: TNxCustomObjectSpace; AModule: String; ARow: TNxCustomBusinessObject): Boolean;
begin
  Result := False;
end;

// vraci JSON s definicemi vlastnich poli, ktere se zobrazi pro zadani v radku
// podporovane vlastnosti jsou:
// - label    - Zobrazeny popisek (povinne)
// - field    - Pole, do ktereho hodnota ulozi (podporovany pole primo na radku dokladu)
// - type     - typ zadavane hodnoty, aktualne podporovano
//              - text - zadavani textu
//              - number - zadavani celého čísla
// - modules  - v kterem modulu se pole pro zadavani zobrazi, pokud je prazdne, tak ve vsech modulech
//            - pokud obsahuje vice modulu, odeluje se ;
// - minValue - minimalni hodnota. U textu delka retezce.
// - maxValue - maximalni hodnota. U textu delka retezce.
function customFields(AOS: TNxCustomObjectSpace; AUser_ID: String): String;
begin
  Result := '';
  // priklad v poznamce skriptu
end;

// funkce volana pri nacteni dokladu nebo zmene artiklu na radku. Urcuje, ktera pole se maji zobrazit
// zadava se seznam fieldu (hodnota field) oddelenych strednikem. Pokud je prazdne, jsou povolene vsechny
// Jde o SQL fragment, takze tabulka artiklu je dostupna pod aliasem SC.
function enabledCustomFields(AOS: TNxCustomObjectSpace; AUser_ID, AModule: String): String;
begin
  Result := QuotedStr('');

  // priklad
  {if AStoreCard_ID = '' then
    Result := 'case when SC.ID = ''1N00000101'' then ''X_Note=Rychle;X_Cislo=5'' when SC.Code = '''' then ''X_Note;X_Cislo'' else '''' end';
  }
end;

// vola se pred zpracovanim dalsiho radku, slouzi napriklad pro vyplneni vlastnich poli. Vola se pouze ve volnych scenarich
// ARow - aktualne pridavany radek
// ADataset - Dataset s daty ze ctecky. Aktualni pozice je na aktualne pridavanem radku
procedure BeforeRowSave(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; ARow: TNxCustomBusinessObject;
  ARowsDataset: TMemTable; AJson: TJSONSuperObject);
begin
end;

// umoznuje vypnout virtualni klavesnici v poli pro zadani mnozstvi. Klavesnice bude vypnuta ve scenarich, ktere se touto funkci vrati
function disableSoftInputKeyboard(AOS: TNxCustomObjectSpace; AUser_ID: String): String;
begin
  Result := '';
end;

function putQueueDocDetailStartPicking_openSerNumberScreenAutomatically(AOS: TNxCustomObjectSpace; AModule, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// jake mnozstvi se prevyplni novemu radku. Predpoklada se hodnota 0 nebo 1.
// aktualne funguje pouze pro frontove doklady a inventury
function newRowDefaultValue(AOS: TNxCustomObjectSpace; AModule, AUser_ID: String): Integer;
begin
  Result := 0;
end;

// umoznuje nastavit vlastni barvu radku v seznamu dokladu
// uvadi se ve formatu "RRGGBB,RRGGBB" - prvni barva urcuje barvu dokladu ve fronte, druha urcuje barvu rozpracovaneho dokladu
// lze uvest i pouze prvni barvu - priklady: QuotedStr('FF0000,0000FF'), QuotedStr('FF0000')
// vklada se jako SQL fragment, takze se lze odkazat na doklad (alias SD)
function listDocQueue_customRowColor(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result:=  'case when (select max(bo.parent_ID) from storedocuments2 sd2 left join busorders bo on bo.id=sd2.busorder_id where sd2.parent_id=sd.id)=''5BE0000101'' then ''ffd699'' '+
               'when SD.TransportationType_ID = ''3000000102'' then ''01b1ed'' ' +
               'when SD.TransportationType_ID = ''1000000102'' then ''01b1ed'' ' +
               'when SD.TransportationType_ID = ''3200000101'' then ''01b1ed'' ' +
               'else '''' end';
end;

// umoznuje nastavit vlastni barvu radku. Urcuje se barva pro nezpracovany a zpracovany radek (oddelene carkou)
// vklada se do SQL dotazu vracejiciho radky
function putQueueDocDetailStartPicking_customRowColor(AOS: TNxCustomObjectSpace; AModule, AUser_ID: String): String;
begin
  Result := QuotedStr('');
end;

// Urci, ktera pole se navic oproti tem standardnim prenesou z JSONu do datasetu radku. Musi zacinat carkou.
function RowsDatasetFields(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// Vola se po nastaveni sarze zpracovavaneho radku. NEvola se, pokud jde o ser. cisla, nebo pokud se sarze vytvari generatorem
procedure afterDocRowBatchFill(AOS: TNxCustomObjectSpace; AModule: String; ADocRowBatch, ARow, ASD: TNxCustomBusinessObject;
  ARows: TMemTable);
begin
end;

// vola se po pridani noveho radku ve frontovych scenarich. Vola se na konci pridani radku (jsou vyplnene vsechny udaje, ktere standard vyplnuje) (ST-728)
procedure putQueueDocDetailStopPicking_afterNewRowFill(AOS: TNxCustomObjectSpace;  AModule, ADocType, AUser_ID: String; ARow, ASD: TNxCustomBusinessObject;
  ARows: TNxCustomBusinessMonikerCollection; ARowsDataset: TMemTable);
begin
end;

// zda se ma jako fronta pro Vraceni vydejek maji pouzivat Vydejky (True) nebo Vratky vydejek(False)
// pokud je nastaveno na True, melo by byt take nastaveno, ze nevznika kopie dokladu (funkce createNewDocument)
function useBillOfDeliveryForRefunding: Boolean;
begin
  Result := False;
end;

// volitelne hodnota predana do ctecky pri prihlaseni (pouziva se pouze ve specialech)
function LoginObjectAuxField(AOS: TNxCustomObjectSpace; AUser_ID: String): String;
begin
  Result := '';
end;

// vlastni cesta k obrazkum. Napriklad, pokud webove sluzby bezi jinde nez webove sluzby a je tedy potreba cestu zmenit
function get_StoreCardPicture_customPath(AOS: TNxCustomObjectSpace; AModule, AFilePath: String;): String;
begin
  Result := AFilePath;
end;

// v pripade, ze je ve ctecce zaskrtnuto prihlasovani kodem se vola tato funkce. Vysledkem je uspesne prihlaseni (nalezeni uzivatele)
// a jeho ID
function CustomCodeLogin(AOS: TNxCustomObjectSpace; ALoginCode: String): String;
begin
  Result := '';
end;

// Seznam scenaru, ve kterych se namisto pole pro zadani kodu zobrazi tlacitko, ktere spusti fotoaparat pro nacitani kodu
// Scenare musi byt oddeleny strednikem (napr STD_Prijem;STD_Neco)
function ShowBarcodeButton(AUser_ID: String): String;
begin
  Result := '';
end;

// Mnozstvi pouzite pro pricitani v scenarich rychleho nacitani
// vyplni se jako sloupec do SQL dotazu. Lze použít sql alias SC pro tabulku StoreCards
function DefaultUnitQuantity(AOS: TNxCustomObjectSpace; AModule: String): String;
begin
  Result := '''0''';
end;

function putQueueDocDetailStopPicking_NewRowsToSeperateDoc(AOS: TNxCustomObjectSpace; AModule, ADocType: String): Boolean;
begin
  // standard
  Result := False;
end;

// zda se ma ve volnych dokladech zadavat osoba. AField urci, do ktereho pole se ID osoby ulozi
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterPerson(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var AField: String; var OMandatory: Boolean): Boolean;
begin
  Result := False;
  AField := '';
end;

// zda se ma ve volnych dokladech zadavat rada
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterDocQueue(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  if AModule = 'STD_TransferWithoutDoc' then
    Result:= True
  else
    Result:= False;
end;

// zda se ma ve volnych dokladech zadavat provozovna
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterFirmOffice(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  Result := False;
end;

// zda se ma ve volnych dokladech zadavat zakazka
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterBusOrder(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  Result := False;
end;

// zda se ma ve volnych dokladech zadavat stredisko
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterDivision(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  Result := False;
end;

// zda se ma ve volnych dokladech zadavat obchodni pripad
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterBusTransaction(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  if AModule = 'STD_TransferWithoutDoc' then
    Result:= True
  else
    Result:= False;
end;

// zda se ma ve volnych dokladech zadavat projekt
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterBusProject(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  Result := False;
end;

// zda se ma v dokladech zadavat zpusob dopravy (volne i frontove scenare)
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterTransportationType(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  Result := False;
end;

// pole oddeleneho dokladu, do ktereho se ulozi ID dokladu puvodniho
function putQueueDocDetailStopPicking_OriginStoreDocumentField(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// zda je mozne zmenit jednotku na radku (pouze volne doklady a volna inventura)
function CanEditRowUnit(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// zda je mozne zadavat neexistujici cisla - tato cisla se pak pri ulozeni dokladu vytvori
function CanCreateNewSerialNumbers(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ADocument_ID: String): Boolean;
begin
  Result := False;
  if ADocType in [DOC_ReceiptCard, DOC_IssuedOrder, DOC_LogStoreInput, DOC_MainInvProtocol, DOC_PartialInvProtocol] then
    Result := True;
end;

// zda je povinne zadavani ser. cisel a sarzi
// 0 - Povinne zadavat, 1 - Nepovinne, ale musi byt nastavena struktura sarzi, 2 - Nepovinne, doklad bude bez sarze
function IsStoreBatchEnteringRequired(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Integer;
begin
  Result := 0;
  //if ADocType in [DOC_ReceiptCard, DOC_IssuedOrder] then
  //  Result := 1;
end;

// zda se kontroluje dostupne mnozstvi pri ukladani radku
function IsAvailableQuantityCheckActive(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := True;
end;

// vlastni vytvoreni polohovaciho dokladu, Pokud je vraceno True, je reseno standardne, pokud False, neudela standard nic
// u prevodu se pouzije pouze pro PRV
// ARows - dataset radku ze ctecky, ADataset - Dataset podle ktereho se vytvari standardne polohovaci doklad (funkce REST_Create_LogStoreDocument)
function CreateLogStoreDocument(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ALSD_ID: String;
  ADocument: TNxCustomBusinessObject; AJson: TJSONSuperObject; ARows, ADataset: TMemTable): Boolean;
begin
  Result := True;
end;

// AG-24266
// zda se ve cteckach maji pouzivat hlavni jednotky (s predpokladem, ze hlavni jednotka ma vztah 1)
// (tzn. pokud ma radek dokladu jinou nez hlavni jednotku, zobrazi se ve ctece mnozstvi prepoctene do hlavni jednotky)
// pri pouziti musi byt doklady kompletně potvrzovány! Nemusí fungovat ve všech scénářích, vždy nejdříve otestovat!
function useMainUnits(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// umoznuje zobrazit v obrazovce radku tlacitko Tisk
// Funkce dle navratove hodnoty:
// 0 - tlacitko se nezobrazuje
// 1 - tlacitko se zobrazi - po stisku se zobrazi dialog, kde je predvyplneno mnozstvi radku a po potvrzeni odesle informace o radku
//     do funkce PrintFunction, kde lze provest tisk
// 2 - tlacitko se zobrazi - po stisku se v systemu dohledaji definice stitku ulozene na artiklu (X_LabelDefinition) a uzivateli se zobrazi
//     jejich seznam. Po vybrani se definice tiskne na primo na sparovanou BT tiskarnu
function showPrintRowButton(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Integer;
begin
  Result := 0;
  if ADocType = DOC_ReceiptCard then
    Result := 1;
end;

// AG-20457
// funkce volana tlacitkem TISK z obrazovky radku.
// ADataType obsahuje typ dat v AJson
//   ROW - řádek
//   QUEUE_DOCUMENT - dokument ze seznamu dokladu
// AJson obsahuje JSON s daty ze ctecky
procedure PrintFunction(AOS: TnxCustomObjectSpace; AModule, ADocType, AUser_ID, ADataType: String; AJson: TJSONSuperObject);
var
  mCLSID: String;
  mIDs: TStringList;
  i:integer;
  mContext: TNxContext;
  mBO: TNxCustomBusinessObject;
  mExpirationDate: TDateTime;
begin
  if ADataType = 'ROW' then begin
    mIDs := TStringList.Create;
    try
      if not NxIsEmptyOID(AJson.S['StoreBatch_ID']) then begin
        mIDs.Add(AJson.S['StoreBatch_ID']);
        mContext:= NxCreateContext(AOS);
        //MAVY - datum expirace u nové šarže se uloží až s celým dokladem, ale je potřeba tisknout z řádku příjemky dříve. Proto jej změním rovnou na BO.
        mBO:= AOS.CreateObject(Class_StoreBatch);
        mBO.Load(AJson.S['StoreBatch_ID'],nil);
        mExpirationDate:= CFxDateTime.ISO8601ToDateTime(AnsiLeftStr(AJson.S['StoreBatchExpirationDate'],10));
        if mBO.GetFieldValueAsDateTime('ExpirationDate$DATE') <> mExpirationDate then begin
          mBO.SetFieldValueAsDateTime('ExpirationDate$DATE', mExpirationDate);
          mBO.Save;
        end;
        mBO.Free;
        try
          CFxReportManager.PrintByIDs(mContext, mIDs, 'O1YGCLIJUNDL342X01C0CX3FCC', '4YW0000101', rtoPrint,pekPDF, 'Zebra_Abra_Štítky', '', AJson.I['UnitQuantity']);
        finally
          mContext.free;
        end;
      end
      else begin
        mIDs.Add(AJson.S['StoreCard_ID']);
        mContext:= NxCreateContext(AOS);
        try
          CFxReportManager.PrintByIDs(mContext, mIDs, 'OGQQA2C25JDL342N01C0CX3FCC', '3YW0000101', rtoPrint,pekPDF, 'Zebra_Abra_Štítky', '', AJson.I['UnitQuantity']);
        finally
          mContext.free;
        end;
      end;
    finally
      mIDs.Free;
    end;
  end;
end;

// zda se ma zadavat datum expirace pro sarzi. Vyplnuje se do SQL dotazu, kde je pod aliasem SC dostupna tabulka artiklu
// pokud vrati true, tak je v radku zobrazeno pole pro zadani data expirace a je nutne ho vyplnit.
// Funguje pouze u scénářů dle dokladu
// OEnterType urcuje typ zadavani data expirace:
//   0 - Kalendar (výchozí)
//   1 - Textove pole
//   2 - Posuvnik pro kazdou cast data
// OField urcuje pole, do ktereho se datum vyplni - standardne se vyplnuje do ExpirationDate$DATE
//   pole se muze zmenit, i kdyz funkce vraci False
function EnterStoreBatchExpirationDate(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OEnterType: Integer; var OField: String): String;
begin
  Result := '''True''';
  OEnterType := 0;
end;

// formatovani data expirace. V pripade, ze funkce EnterStoreBatchExpirationDate ma nastaveny typ zadavani jako textove pole,
// je kazde zadani zaslano do teto funkce, ktera musi z textu ziskat a vratit datum
function FormatExpirationDate(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, AExpirationDate: String): TDateTime;
begin
  Result := nil;
end;

// vlastni nahrazovani promennych v definici stitku. Funkce se pouzije v pripade, ze funkce showPrintRowButton vraci 2 - tj. tiskne se primo na BT tiskarnu
// APrintLabel je definice stitku, kde jsou jiz nahrazene promenne hodnotami z artiklu
// ARowJson obsahuje JSON s aktualnim radkem ve ctecce (pole radku lze vycist v REST_SkladTerm.U_SQLQueries.getRowsSql)
function PrintLabelCustomReplace(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, AStoreCard_ID, APrintLabel_ID: String;
  APrintLabel: String; ARowJson: TJSONSuperObject): String;
begin
  Result := APrintLabel;
end;

// umoznuje k jednotlivym tlacitkum v hlavnim menu pridat informaci o poctu dokladu ve fronte
// vstupni dataset je prazdny a lze do nej vyplnit zaznamy s fieldy:
//   Module - nazev modulu (napr. STD_ReceiptCardsQueue)
//   Count  - pocet zaznamu ve fronte - pokud je zaporne, nic se nezobrazi
// vysledny dataset se pote preplni do datasetu obsahujiciho pocty standardnich scenaru - pokud chci prepsat standardni pocet, staci vlozit do datasetu zaznam pro scenar
// priklad vyplneni je v poznamce skriptu
procedure VisibleModulesDocumentCount(AOS: TNxCustomObjectSpace; AUser_ID: String; var AModules: TMemTable);
begin
end;

// zapnuti kontroly dostupnosti na pozici ihned pri jejim nacteni nebo vybrani. V parametrech je dostupny nacteny artikl a pozice
// kontrola vzdy probiha pouze u skladu z u scenaru s typem dokladu DOC_VYD a DOC_PREV (vydejky, prevodky)
function StorePosition_CheckAvailableQuantityImmediately(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, AStoreCard, AStorePosition: String): Boolean;
begin
  Result := False;
end;

// pokud funkce vraci True, tak se ve scenari Informace ze skladu, pri vyberu pozice, zobrazi v seznamu krome artiklu take rovnou i sarze
function AvailableInStockActivity_Position_ShowBatches(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := True;
end;

// Urci, zda se bude ve scenarich bez dokladu drzet (prenaset) pozice
// 0 - Nedrzet zadnou pozici
// 1 - Drzet pozici z
// 2 - Drzet pozici na
// 3 - drzet obe pozice
function KeepSelectedPosition(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Integer;
begin
  Result := 1;
end;

// Umoznuje urcit, ktere hodnoty muze skladnik menit. Ovlivnuje chovani pouze ve scenarich s doklady. Nepodporovano v rychlych scenarich.
// Potvzeni hodnoty musi byt vzdy provedeno nactenim kodu (vybrani rucne nestaci)
// Hodnoty jednotlivych parametru - umyslne jde o STRING, aby bylo mozne vkladat fragmenty SQL - vysledkem ale nakonec musi byt INT!!:
// 0 - Skladnik muze hodnotu zmenit a NEmusi ji potvzovat (standardni chovani)
// 1 - Skladnik muze hodnotu zmenit, ale musi ji potvrdit (nacist kódem)
// 2 - Skladnik NEmuze hodnotu zmenit, ale NEmusi ji potvrzovat - zatím nepodporováno
// 3 - Skladnik NEmuze hodnotu menit a musi ji potvrdit nactenim kodu
// POZOR - artikl nelze menit nikdy, zde lze pouze vynutit jeho potvrzovani (tedy rezim 3)
// V pripade pouziti v kombinaci s funkci specialBarecodeHandling se pri nacitani v radku musi konzultant sam postarat o kontrolu, zda nacteny
// odpovida udaji na radku a pripadne zobrazit chybu
procedure EnteredFieldsBehavior(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OStoreCard, OStoreBatch, OStorePosition,
  OStorePositionTo: String);
begin
  if ((ADocType= DOC_BillOfDelivery) or (ADocType= DOC_OutgoingTransfer)) and not(AUser_ID in ['I000000102','K000000102','4K00000101']) then OStoreBatch:='3';
end;

// AG-12405
// Urcuje, zda je mozne k dokladum pridavat fotky. Ty se pak ulozi jako dokumenty a pripoji se k dokladu.
// Podporovano je nyni pouze ukladani fotek na disk
function CanTakePhotos(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '''N''';
end;

// AG-2594
// Umoznuje zmenit filtrovani jednotlivych seznamu v aplikaci (artikly, pozice, ....).
// AParameters obsahuje seznam parametru volaneho SQL dotazu. Parametry obsahujici casti dotazu (dostupine pro vsechny dotazy):
//   select
//   from
//   join
//   where
//   groupby
//   orderby
//
//  Zaroven muze mit kazdy seznam sve vlastni parametry. Napriklad seznam osob muze mit parameter firm_id pro omezeni za firmu.
//  Seznam parametru je dale v seznamu podporovanych seznamu.
//
// AListName je prave volany seznam:
//   - get_ListBusOrders - seznam zakazek
//   - get_ListBusProjects - seznam projektu
//   - get_ListBusTransactions - seznam obchodnich pripadu
//   - get_ListDivisions - seznam stredisek
//   - get_ListPersons - seznam osob (firm_id)
//   - get_ListStoreBatches - seznam sarzi (onlyAvailable, store_id, storeCard_id, storePosition_id)
//   - listStoreCards - seznam artiklu (firm_id, store_id, storePosition_id, allowedIds, busOrderId)
procedure FilterList(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AListName: String; var AParameters: TStringList);
begin
end;

// Vraci seznam scenaru (oddelene strednikem), ve kterych se ma fokus drzet pouze v poli pro nacitani carovych kodu
function BarcodeFocusOnly(AOS: TNxCustomObjectSpace; AUser_ID: String): String;
begin
  Result := '';
end;

// AG-2877, AG-2879
// Zda se ma zobrazovat poznamka k sarzi. Vyplnuje se do SQL dotazu, kde je pod aliasem SC dostupna tabulka artiklu
// OVisibility urcuje typ zobrazeni (prenasi se k nactenemu radku nebo artiklu) - musi byt String!:
//   0 - Nezobrazovat
//   1 - Zobrazovat bez editace
//   2 - Zobrazit a umoznit editaci
//   3 - Zobrazit, umoznit editaci a vyzadovat vyplneni
// OField je pak pole, ze ktereho se poznamka k sarzi cte (pripadne kam se uklada) (prenasi se ze sarze) - MUSI byt primo na objektu sarze
//   a maximální délka je nyní omezena na 100 znaků
procedure StoreBatchNoteVisibility(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OVisibility, OField: String);
begin
end;

// AG-2878
// Umoznuje zobrazit prepocet do dalsich dvou jednotek. Zobrazi se pod zadavanym mnozstvim. Jednotky jsou vybrany
// dle PosIndexu. Vysledek se vklada se SQL dotazu. Funguje pouze ve scenarich dle dokladu
function ShowOtherUnitsUnitRate(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '''N''';
end;

// AG-3871
// Zda lze potvrdit nulove mnozství.
function EnableZeroQuantity(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := QuotedStr('N');
end;

// AG-2534
// Zda se ma oddeleny radek zaradit na konec seznamu (pokud ne, tak se zaradi za prave potvrzeny)
function AddSplittedRowAtTheEnd(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := QuotedStr('A');
end;

// AG-5145
// Funkce pouzivana pro scenar STD_CustomCall. Pokud funkce vrati text, je tento text zobrazen uzivateli ve ctecce.
function CustomCall(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ABody: String): String;
begin
  Result := '';
end;

// AG-7214
// Umoznuje ve volnych scenarich zobrazit množství dostupné na skladě
function ShowStoreAvailability(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OWithPosition: Boolean): String;
begin
  Result := QuotedStr('N');
end;

// AG-8209
// Umoznuje zavolat vlastni ukladani dokladu. Vola se pred jakoukoliv akci nad doklady. Pokud vrati True, provede se i standardni ukladani.
function putQueueDocDetailStopPicking_beforeSaveStart(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ADocument_ID: String;
  AJson: TJSONSuperObject): Boolean;
begin
  Result := True;
end;

// AG-10567
// Urcuje zda se maji potvrzene radky ve volnych scenarich pridavat na konec, nebo na zacatek seznamu radku.
function NewRowToTheEnd(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// AG-10521
// Zda se ma potvrdit polohovaci doklad
function MakeExecuteLogStoreDocument(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ADocument_ID: String): Boolean;
begin
  Result := True;
end;

// AG-12721
// Vraci sloupec, ktery se ma zobrazit jako dodatkova informace v seznamu artiklu (typicky napr. SC.ForeignName)
function StoreCardListAuxText(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := QuotedStr('');
end;

// AG-15927
// Urcuje cestu, do ktere se budou ukladat soubory s daty z tabulky REST_TemporaryStorage (max. cca 250 znaku).
// Musi koncit lomitkem!
function TemporaryStoragePath(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): String;
begin
  Result := '';
end;

// AG-16388
// Urcuje, zda je mozne ulozit doklad bez toho, aby byly potvrzene vsechny radky.
function CanSaveWithoutProcessingAllRows(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := True;
  if ADocType in [DOC_MaterialDistribution, DOC_ProductReception] then
    Result := False;
end;

// AG-20162
// Zavola se po komitnuti transakce pri ukladani dokladu
procedure AfterTransactionHook(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; AJson: TJSONSuperObject);
begin
end;

// AG-23030
// Umoznuje zrusit povinne zadavani pozice:
//   0 - Pozice musi byt zadana
//   1 - Pozice nemusi byt zadana, ale uzivatel bude pri ulozeni dokladu vyzvan k jejimu hromadnemu doplneni
//   2 - Pozice nemusi byt zadana vubec, radky nebudou napolohovany
function IsPositionEnteringRequired(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Integer;
begin
  Result := 0;

  if ADocType in [DOC_OrdersGeneration, DOC_ReceivedOrder] then
    Result := 2;
end;

// AG-23673
// Umoznuje zmenit kam se posune seznam po potvrzeni polozky ve scenarich dle dokladu.
// Pokud vrati False, seznam se po potvrzeni polozky posune tak, ze je zobrazena prvni nepotvrzeni polozka v seznamu
// Pokud vrati True, je zobrazena prvni nepotvrzeni polozka po prave potvrzene
function ScrollToNextNotProcessedRow(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String): Boolean;
begin
  Result := False;
end;

// AG-24016
// Vola se pri zmene stavu zaznamu v tabulce REST_TemporaryStorage
// ATemId obsahuje ID meneneho zaznamu
// ANewStatus obsahuje novy stav (jejich popis je v konstantach v REST_SkladTerm.U_TemporaryStorage a v tasku)
procedure OnTemporaryStorageStatusChange(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; ATempId, ANewStatus: Integer);
begin
end;

// AG-24081
// Umoznuje zobrazit pole pro vybrani skladu na hlavicce dokladu Prevodky vydej. Vybrany sklad se zapise do pole PlannedReverseDocumentStore_ID
// OMandatory urcuje, jestli je povinne pole zadat - vychozi hodnota je False
function EnterPlannedReverseDocumentStore(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID: String; var OMandatory: Boolean): Boolean;
begin
  Result := False;
end;

// AG-24037
// Vola se pri pridavani noveho EAN k artiklu. Umoznuje napriklad dekodovat EAN z nejakejho delsiho nacteneho retezce (napr. GTIN)
function ParseEan(AOS: TNxCustomObjectSpace; AModule, ADocType, AUser_ID, ABarcode: String): String;
begin
  Result := ABarcode;
end;

begin
end.