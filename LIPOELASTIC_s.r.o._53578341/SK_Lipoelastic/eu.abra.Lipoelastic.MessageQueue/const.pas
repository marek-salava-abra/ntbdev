const
  // Spojení ABRA SK → CZ a formát zpráv
  cServiceName = 'AbraGen SK';
  cMQ_API_MessageQueue_Endpoint = 'MessageQueue';
  cMQ_BeautifyJSON = True;

  // Klíče SecureStore pro ABRA API
  cAPI_SECURESTORE_KEY_PREFIX = 'LIPOELASTIC_';
  cAPI_URL_SECURESTORE_KEY_SUFFIX = '_URL';
  cAPI_AUTHENTICATION_SECURESTORE_KEY_SUFFIX = '_AUTHENTICATION';
  cURL_SECURESTORE_KEY = 'LIPOELASTIC_CZ_URL';
  cMQ_CZ_AUTHENTICATION_SECURESTORE_KEY = 'LIPOELASTIC_CZ_AUTHENTICATION';

  // Ověřování kontaktů a adres přes Foxentry
  cFOXENTRY_TOKEN_SECURESTORE_KEY = 'FOXENTRY_TOKEN';
  cFOXENTRY_API_URL = 'https://api.foxentry.com/';
  cFOXENTRY_API_VERSION = '2.1';

  // Dokladové řady v HUB
  //TODO nastavit pro SK
  cMQ_RO_DocQueue_ID_OPDS = '~S00000I01';
  cMQ_IO_DocQueue_ID_OVDS = '~S00000I04';
  cMQ_RC_DocQueue_ID_SPDS = 'G7N1000101';
  cMQ_BOD_DocQueue_ID_SDDS = '4752000101';
  cMQ_II_DocQueue_ID_SFDS = '5752000101';

  // Dodavatel a doprava na vydané objednávce
  cMQ_IO_Firm_OrgIdentNumber = '26730804';
  cMQ_IO_Country_ID_CZ = '00000CZ000';
  cMQ_IO_TransportStoreCardCategory_ID = '~000000002';

  // Druhy a stav platby
  cMQ_PaymentKind_PREVOD = 0;
  cMQ_PaymentKind_DOBIRKA = 3;
  cMQ_PaymentKind_KARTA = 8;
  cMQ_PaymentState_ZAPLACENO = 1;

  // Procesní stavy dokladů v CZ
  cMQ_CZ_RO_PMState_ID_VYFAKTUROVANA = '~000000802';
  cMQ_CZ_BOD_PMState_ID_SYNC_PROCESSING = '~000000806';
  cMQ_CZ_BOD_PMState_ID_SYNC_OK = '~000000805';

  // Procesní stavy přijaté objednávky v HUB
  cMQ_RO_PMState_ID_ZALOZENA = '~S00000201';
  cMQ_RO_PMState_ID_ADRESA_OVERENA = '~S00000202';
  cMQ_RO_PMState_ID_ADRESA_NEOVERENA = '~S00000203';
  cMQ_RO_PMState_ID_CEKA_NA_PLATBU = '~000000407';
  cMQ_RO_PMState_ID_UVOLNENA = '~S00000204';
  cMQ_RO_PMState_ID_SYNC_PROCESSING = '~S00000205';
  cMQ_RO_PMState_ID_SYNC_ERROR = '~S00000206';
  cMQ_RO_PMState_ID_OBJEDNANA_V_CZ = '~S00000207';
  cMQ_RO_PMState_ID_ZPRACOVAVA_SE = '~S00000208';
  cMQ_RO_PMState_ID_VYFAKTUROVANA = '~000000903';
  cMQ_RO_PMState_ID_POZASTAVENA = '~S0000020A';
  cMQ_RO_PMState_ID_STORNOVANA = '~000000803';

  // Automatický výběr uvolněných objednávek OPDS
  cMQ_RO_AutoSelectSQL = Format(
    ' SELECT ID FROM ReceivedOrders '+
    ' WHERE X_MQ_SyncState = 0 '+
    ' AND DocQueue_ID = ''%s'' '+
    ' AND PMState_ID = ''%s'' ',
    [cMQ_RO_DocQueue_ID_OPDS, cMQ_RO_PMState_ID_UVOLNENA]);
begin
end.
