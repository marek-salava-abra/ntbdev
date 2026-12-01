const
  cMQPrep_PMStateClassID = '15ZXNPOHLIH4TG30HXYJX0CL3W';
  cMQPrep_StoreCardCategoryClassID = 'K00Q4IS15VDL342P01C0CX3FCC';
  cMQPrep_SystemStateUnspecified = 7;
  cMQPrep_TransportCategoryCode = '#DS';
  cMQPrep_TransportCategoryName = '#DOPRAVA SLUŽBA';
  cMQPrep_TransportCategoryAnalyticalAccount = '003';

function MQPrep_EnsureReceivedOrderState(AOS: TNxCustomObjectSpace; ACode: String): String;
var
  mState: TNxCustomBusinessObject;
begin
  // Zahrnúť aj skryté stavy, lebo unikátny kľúč CLSID + Code platí aj pre ne.
  Result := AOS.SQLSelectFirstAsString(
    ' SELECT ID FROM PMStates '+
    ' WHERE CLSID = ' + QuotedStr(Class_ReceivedOrder) +
    ' AND Code = ' + QuotedStr(ACode), '');

  mState := AOS.CreateObject(cMQPrep_PMStateClassID);
  try
    if not NxIsEmptyOID(Result) then begin
      mState.Load(Result, nil);
      if mState.GetFieldValueAsBoolean('Hidden') then
        RaiseException('Procesní stav "' + ACode + '" (' + Result +
          ') je skrytý. Obnovte jej v číselníku procesních stavů a spusťte přípravu znovu.');
      Exit;
    end;

    mState.New;
    mState.SetFieldValueAsString('CLSID', Class_ReceivedOrder);
    mState.SetFieldValueAsString('Code', ACode);
    mState.SetFieldValueAsInteger('SystemState', cMQPrep_SystemStateUnspecified);
    mState.SetFieldValueAsBoolean('CountStatus', False);
    mState.Save;
    Result := mState.OID;
  finally
    mState.Free;
  end;
end;

procedure MQPrep_AddStateConstant(AOS: TNxCustomObjectSpace; ALines: TStringList; AConstantSuffix, ACode: String);
var
  mID: String;
begin
  mID := MQPrep_EnsureReceivedOrderState(AOS, ACode);
  ALines.Add('  cMQ_RO_PMState_ID_' + AConstantSuffix + ' = ' + QuotedStr(mID) + ';');
end;

function MQPrep_PrepareReceivedOrderStates(AOS: TNxCustomObjectSpace): String;
var
  mLines: TStringList;
begin
  mLines := TStringList.Create;
  try
    MQPrep_AddStateConstant(AOS, mLines, 'ZALOZENA', '## Založená ##');
    MQPrep_AddStateConstant(AOS, mLines, 'ADRESA_OVERENA', '## Adresa overená ##');
    MQPrep_AddStateConstant(AOS, mLines, 'ADRESA_NEOVERENA', '## Adresa neoverená ##');
    MQPrep_AddStateConstant(AOS, mLines, 'CEKA_NA_PLATBU', '#Čeká na platbu#');
    MQPrep_AddStateConstant(AOS, mLines, 'UVOLNENA', '## Uvoľnená ##');
    MQPrep_AddStateConstant(AOS, mLines, 'SYNC_PROCESSING', '[SK] Sync-Processing');
    MQPrep_AddStateConstant(AOS, mLines, 'SYNC_ERROR', '[SK] Sync-Error');
    MQPrep_AddStateConstant(AOS, mLines, 'OBJEDNANA_V_CZ', '## Objednaná v CZ ##');
    MQPrep_AddStateConstant(AOS, mLines, 'ZPRACOVAVA_SE', '## Spracováva sa ##');
    MQPrep_AddStateConstant(AOS, mLines, 'VYFAKTUROVANA', '## Vyfakturovaná ##');
    MQPrep_AddStateConstant(AOS, mLines, 'POZASTAVENA', '## Pozastavená ##');
    MQPrep_AddStateConstant(AOS, mLines, 'STORNOVANA', '## Stornovaná ##');
    Result := mLines.Text;
  finally
    mLines.Free;
  end;
end;

function MQPrep_PrepareTransportStoreCardCategory(AOS: TNxCustomObjectSpace): String;
var
  mCategory: TNxCustomBusinessObject;
  mID: String;
begin
  mCategory := AOS.CreateObject(cMQPrep_StoreCardCategoryClassID);
  try
    // Viditeľný typ má prednosť pred skrytým záznamom s rovnakým kódom.
    mID := AOS.SQLSelectFirstAsString(
      ' SELECT ID FROM StoreCardCategories '+
      ' WHERE Code = ' + QuotedStr(cMQPrep_TransportCategoryCode) +
      ' ORDER BY Hidden, ID', '');

    if NxIsEmptyOID(mID) then begin
      mCategory.New;
      mCategory.SetFieldValueAsString('Code', cMQPrep_TransportCategoryCode);
      mCategory.SetFieldValueAsString('Name', cMQPrep_TransportCategoryName);
      mCategory.SetFieldValueAsBoolean('ToAccountReceiptCard', True);
      mCategory.SetFieldValueAsBoolean('ToAccountTransfer', True);
      mCategory.SetFieldValueAsBoolean('ToAccountBillOfDelivery', True);
      mCategory.SetFieldValueAsBoolean('ToAccountInventory', False);
      mCategory.SetFieldValueAsString('AnalyticalAccount', cMQPrep_TransportCategoryAnalyticalAccount);
      mCategory.SetFieldValueAsBoolean('ToESL', False);
      mCategory.SetFieldValueAsString('ESLIndicator_ID', '');
      mCategory.SetFieldValueAsBoolean('ToIntrastat', False);
      mCategory.SetFieldValueAsBoolean('IntrastatTransport', False);
      mCategory.SetFieldValueAsBoolean('SplitIntrastat', False);
      mCategory.Save;
      mID := mCategory.OID;
    end else begin
      mCategory.Load(mID, nil);
      if mCategory.GetFieldValueAsBoolean('Hidden') then
        RaiseException('Skladový typ ' + cMQPrep_TransportCategoryCode + ' (' + mID +
          ') je skrytý. Obnovte jej v číselníku skladových typů a spusťte přípravu znovu.');

      if (mCategory.GetFieldValueAsString('Name') <> cMQPrep_TransportCategoryName) or
         (Trim(mCategory.GetFieldValueAsString('AnalyticalAccount')) <> cMQPrep_TransportCategoryAnalyticalAccount) or
         not mCategory.GetFieldValueAsBoolean('ToAccountReceiptCard') or
         not mCategory.GetFieldValueAsBoolean('ToAccountTransfer') or
         not mCategory.GetFieldValueAsBoolean('ToAccountBillOfDelivery') or
         mCategory.GetFieldValueAsBoolean('ToAccountInventory') or
         mCategory.GetFieldValueAsBoolean('ToESL') or
         not NxIsEmptyOID(mCategory.GetFieldValueAsString('ESLIndicator_ID')) or
         mCategory.GetFieldValueAsBoolean('ToIntrastat') or
         mCategory.GetFieldValueAsBoolean('IntrastatTransport') or
         mCategory.GetFieldValueAsBoolean('SplitIntrastat') then
        RaiseException('Skladový typ ' + cMQPrep_TransportCategoryCode + ' (' + mID +
          ') má odlišné nastavení. Zkontrolujte název, účtování, analytiku, ESL a INTRASTAT.');
    end;
    Result := '  cMQ_IO_TransportStoreCardCategory_ID = ' + QuotedStr(mID) + ';';
  finally
    mCategory.Free;
  end;
end;

function MQPrep_EnsureDocQueue(AOS: TNxCustomObjectSpace; ADocumentType, ACode, AName: String): String;
var
  mQueue: TNxCustomBusinessObject;
  mID, mPeriodID, mToday: String;
begin
  mID := AOS.SQLSelectFirstAsString(
    'SELECT ID FROM DocQueues WHERE DocumentType = ' + QuotedStr(ADocumentType) +
    ' AND Code = ' + QuotedStr(ACode) + ' ORDER BY Hidden, OutOfUse, ID', '');

  mQueue := AOS.CreateObject(Class_DocQueue);
  try
    if NxIsEmptyOID(mID) then begin
      mToday := IntToStr(Trunc(Date));
      mPeriodID := AOS.SQLSelectFirstAsString(
        'SELECT ID FROM Periods WHERE DateFrom$DATE <= ' + mToday +
        ' AND DateTo$DATE > ' + mToday, '');
      if NxIsEmptyOID(mPeriodID) then
        RaiseException('Řadu ' + ACode + ' nelze založit, protože chybí aktuální účetní období.');

      mQueue.New;
      mQueue.SetFieldValueAsString('DocumentType', ADocumentType);
      mQueue.SetFieldValueAsString('Code', ACode);
      mQueue.SetFieldValueAsString('Name', AName);
      mQueue.SetFieldValueAsString('FirstOpenPeriod_ID', mPeriodID);
      mQueue.Save;
      mID := mQueue.OID;
    end else begin
      mQueue.Load(mID, nil);
      if mQueue.GetFieldValueAsBoolean('Hidden') or mQueue.GetFieldValueAsBoolean('OutOfUse') then
        RaiseException('Řada dokladů ' + ACode + ' (' + mID + ') je skrytá nebo se nepoužívá.');
    end;

    Result := mID;
  finally
    mQueue.Free;
  end;
end;

function MQPrep_PrepareDocQueues(AOS: TNxCustomObjectSpace): String;
var
  mOPDS, mOVDS, mSPDS, mSDDS, mSFDS: String;
begin
  mOPDS := MQPrep_EnsureDocQueue(AOS, 'RO', 'OPDS', 'Objednávky prijaté DS');
  mOVDS := MQPrep_EnsureDocQueue(AOS, 'IO', 'OVDS', 'Objednávky vydané Dropshipping');
  mSPDS := MQPrep_EnsureDocQueue(AOS, '20', 'SPDS', 'Příjem - dropshipping');
  mSDDS := MQPrep_EnsureDocQueue(AOS, '21', 'SDDS', 'Dodací listy - dropshipping');
  mSFDS := MQPrep_EnsureDocQueue(AOS, '03', 'SFDS', 'Faktúra vydaná - dropshipping');

  Result := '  cMQ_RO_DocQueue_ID_OPDS = ' + QuotedStr(mOPDS) + ';' + NxCrLf +
            '  cMQ_IO_DocQueue_ID_OVDS = ' + QuotedStr(mOVDS) + ';' + NxCrLf +
            '  cMQ_RC_DocQueue_ID_SPDS = ' + QuotedStr(mSPDS) + ';' + NxCrLf +
            '  cMQ_BOD_DocQueue_ID_SDDS = ' + QuotedStr(mSDDS) + ';' + NxCrLf +
            '  cMQ_II_DocQueue_ID_SFDS = ' + QuotedStr(mSFDS) + ';';
end;

begin
end.
