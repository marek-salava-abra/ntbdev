const
  // MessageQueue a ABRA API
  cMQ_SourceInstanceKey = 'CZ';
  cServiceName = 'AbraGen CZ';
  cMQ_API_MessageQueue_Endpoint = 'MessageQueue';
  cAPI_SCRIPT_PATH = 'script/eu.abra.alec.Lipoelastic.API_Sync/lib/';
  cMQ_BeautifyJSON = True;

  // Klíče SecureStore pro ABRA API
  // Mezi prefix a příponu se vkládá kód cílové instance.
  // Pro SK vznikne LIPOELASTIC_SK_URL a LIPOELASTIC_SK_AUTHENTICATION.
  cAPI_SECURESTORE_KEY_PREFIX = 'LIPOELASTIC_';
  cAPI_URL_SECURESTORE_KEY_SUFFIX = '_URL';
  cAPI_AUTHENTICATION_SECURESTORE_KEY_SUFFIX = '_AUTHENTICATION';

  // Výchozí tiskárny
  cPrinterNameA4 = '"T69"';
  cPrinterNameLabel = '"T88"';

  // Dokladové řady v CZ
  cRO_DocQueue_ID_OPDS = '~000000V03';
  cMQ_BOD_DocQueue_ID_DLDS = '~000000V02';
  cMQ_II_DocQueue_ID_FVE = '2F10000101';

  // Procesní stavy přijatých objednávek v CZ
  cMQ_RO_PMState_ID_ZPRACOVAVA_SE = '~000000801';
  cMQ_RO_PMState_ID_VYFAKTUROVANA = '~000000802';
  cMQ_RO_PMState_ID_STORNOVANA = '~000000803';
 
  // Procesní stavy dodacích listů v CZ
  cMQ_BOD_PMState_ID_VYRIZENO = 'SDDEF00000';
  cMQ_BOD_PMState_ID_SYNC_READY = '~000000804';
  cMQ_BOD_PMState_ID_ZPRACOVAVA_SE = '~000000806';
  cMQ_BOD_PMState_ID_SYNC_OK = '~000000805';

  // Cílové procesní stavy zdrojových objednávek v SK
  // Stav OBJEDNANA_V_CZ se nastavuje po vytvoření objednávky v CZ.
  cMQ_SK_RO_PMState_ID_OBJEDNANA_V_CZ = '~S00000207';
  cMQ_SK_RO_PMState_ID_ZPRACOVAVA_SE = '~S00000208';
  cMQ_SK_RO_PMState_ID_VYFAKTUROVANA = '~S00000209';
  cMQ_SK_RO_PMState_ID_STORNOVANA = '~S0000020B';

begin
end.
