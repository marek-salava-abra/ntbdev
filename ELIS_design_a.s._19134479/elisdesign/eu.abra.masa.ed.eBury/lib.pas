const
  cEBuryAuthURL = 'https://auth.ebury.io';
  cEBuryApiURL = 'https://api.ebury.io';
  cEBuryAuthClientID = 'jLAxeyxQ0tyW9ZjMlLbqdfUVXWPZj2qx';
  cEBuryAuthClientSecret = 'd9Hh8Bx2uMxuHsBo8Wpjxv2y8lnhr13M';
  cEBuryApiKey = '';
  // Vyplnit, pokud má kontakt více klientů nebo klient více aktivních účtů HUF.
  cEBuryClientID = '';
  cEBuryAccountID = '';
  cEBuryBankAccountID = '50F0000101';
  cEBuryArchiveDirectory = 'c:\abra\bs';
  cEBuryLogDivider = '--------------------------------------------------';

function EBuryFormEncode(AValue: string): string;
var
  mBytes: TBytes;
  mByte, I: Integer;
begin
  Result := '';
  mBytes := TEncoding.UTF8.GetBytes(AValue);
  for I := 0 to Length(mBytes) - 1 do begin
    mByte := mBytes[I];
    if ((mByte >= 48) and (mByte <= 57)) or
       ((mByte >= 65) and (mByte <= 90)) or
       ((mByte >= 97) and (mByte <= 122)) or
       (mByte = 45) or (mByte = 46) or (mByte = 95) or (mByte = 126) then
      Result := Result + Chr(mByte)
    else
      Result := Result + '%' + IntToHex(mByte, 2);
  end;
end;

function EBuryOpenRequest(AMethod, AURL, AAccept: string): Variant;
var
  mHTTP: Variant;
begin
  mHTTP := CreateOleObject('WinHttp.WinHttpRequest.5.1');
  mHTTP.Open(AMethod, AURL, False);
  mHTTP.SetTimeouts(5000, 10000, 10000, 30000);
  mHTTP.Option(6) := False; // WinHttpRequestOption_EnableRedirects
  mHTTP.SetRequestHeader('Accept', AAccept);
  Result := mHTTP;
end;

procedure EBuryCheckStatus(AHTTP: Variant; AExpected: Integer; AAction: string);
var
  mStatus: Integer;
begin
  mStatus := AHTTP.Status;
  if mStatus <> AExpected then
    RaiseException(AAction + ' – HTTP ' + IntToStr(mStatus) + '.');
end;

procedure EBuryReadIdentity(AResponse: string; var AToken, AContactID, AClientID: string);
var
  mJSON, mIdentity, mClients, mClient: TJSONSuperObject;
  mJWT, mPayload: string;
  mSeparator, I: Integer;
begin
  try
    mJSON := TJSONSuperObject.ParseString(AResponse, True);
    try
      AToken := mJSON.S['access_token'];
      mJWT := mJSON.S['id_token'];
    finally
      mJSON.Free;
    end;
    mSeparator := Pos('.', mJWT);
    mPayload := Copy(mJWT, mSeparator + 1, Length(mJWT));
    mSeparator := Pos('.', mPayload);
    if mSeparator = 0 then RaiseException('Neplatný formát ID tokenu.');
    mPayload := Copy(mPayload, 1, mSeparator - 1);
    mPayload := StringReplace(mPayload, '-', '+', [rfReplaceAll]);
    mPayload := StringReplace(mPayload, '_', '/', [rfReplaceAll]);
    while Length(mPayload) mod 4 <> 0 do
      mPayload := mPayload + '=';
    mIdentity := TJSONSuperObject.ParseString(TEncoding.UTF8.GetString(DecodeBase64(mPayload)), True);
    try
      AContactID := mIdentity.S['sub'];
      AClientID := '';
      mClients := mIdentity.O['clients'];
      if mClients <> nil then begin
        for I := 0 to mClients.AsArray.Length - 1 do begin
          mClient := mClients.AsArray.O[I];
          if ((cEBuryClientID = '') and (mClients.AsArray.Length = 1)) or
             ((cEBuryClientID <> '') and (mClient.S['client_id'] = cEBuryClientID)) then
            AClientID := mClient.S['client_id'];
        end;
      end;
    finally
      mIdentity.Free;
    end;
  except
    RaiseException('Ebury vrátilo neplatnou odpověď při získání tokenu.');
  end;
  if (AToken = '') or (AContactID = '') then
    RaiseException('V odpovědi Ebury chybí přístupový token nebo ID kontaktu.');
  if AClientID = '' then
    RaiseException('Nelze jednoznačně určit klienta Ebury. Ověřte cEBuryClientID.');
end;

procedure EBuryAuthenticate(var AToken, AContactID, AClientID: string);
var
  mHTTP: Variant;
  mData, mResponse: TJSONSuperObject;
  mFile: TStringList;
  mTokenFile, mRefresh, mNewFile, mBackup, mLock: string;
  mNow, mLifetime: Integer;
begin
  // Složka musí mít omezená práva i pro nově vytvořené soubory.
  mTokenFile := cEBuryArchiveDirectory + '\ebury_token.txt';
  mNewFile := mTokenFile + '.new';
  mBackup := mTokenFile + '.bak';
  mLock := mTokenFile + '.lock';
  if not CreateDir(mLock) then
    RaiseException('Nelze vytvořit zámek Ebury. Ověřte souběžný běh a práva ke složce tokenu.');
  try
    if FileExists(mNewFile) or FileExists(mBackup) then
      RaiseException('Nedokončené uložení tokenu Ebury. Ověřte soubory .new a .bak.');
    mFile := TStringList.Create;
    try
      mFile.LoadFromFile(mTokenFile);
      EBuryReadIdentity(mFile.Text, AToken, AContactID, AClientID);
      mData := TJSONSuperObject.ParseString(mFile.Text, True);
      try
        if mData.S['client_id'] <> AClientID then
          RaiseException('Klient v souboru neodpovídá identitě Ebury.');
        mNow := DateTimeToUnix(Now, False);
        // Rezerva na načtení pohybů za celé období.
        if StrToIntDef(mData.S['expires_at'], 0) > mNow + 900 then Exit;
        mRefresh := mData.S['refresh_token'];
        if mRefresh = '' then RaiseException('Chybí refresh token Ebury.');
        // Před rotací tokenu ověřit, že lze ve složce vytvořit a odstranit soubor.
        mFile.Clear;
        mFile.SaveToFile(mNewFile);
        if not DeleteFile(mNewFile) then
          RaiseException('Nelze odstranit zkušební soubor .new ve složce Ebury.');
        mHTTP := EBuryOpenRequest('POST', cEBuryAuthURL + '/token', 'application/json');
        mHTTP.SetRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
        mHTTP.SetRequestHeader('Authorization', 'Basic ' +
          EncodeBase64(TEncoding.UTF8.GetBytes(cEBuryAuthClientID + ':' + cEBuryAuthClientSecret)));
        mHTTP.Send('grant_type=refresh_token&refresh_token=' + EBuryFormEncode(mRefresh));
        EBuryCheckStatus(mHTTP, 200, 'Obnova tokenu Ebury');
        try
          mResponse := TJSONSuperObject.ParseString(mHTTP.ResponseText, True);
          try
            if mResponse.S['access_token'] = '' then RaiseException('Chybí access_token.');
            mData.S['access_token'] := mResponse.S['access_token'];
            if mResponse.S['refresh_token'] <> '' then
              mData.S['refresh_token'] := mResponse.S['refresh_token'];
            if mResponse.S['id_token'] <> '' then
              mData.S['id_token'] := mResponse.S['id_token'];
            mLifetime := StrToIntDef(mResponse.S['expires_in'], 3600);
            mData.S['expires_at'] := IntToStr(mNow + mLifetime);
            mData.S['refreshed_at'] := IntToStr(mNow);
            mFile.Text := mData.AsJson;
          finally
            mResponse.Free;
          end;
        except
          RaiseException('Neplatná odpověď při obnově tokenu Ebury.');
        end;
        mFile.SaveToFile(mNewFile);
        mFile.LoadFromFile(mNewFile);
        if Trim(mFile.Text) <> Trim(mData.AsJson) then
          RaiseException('Kontrola zápisu nového tokenu Ebury selhala. Ověřte soubor .new.');
        if not RenameFile(mTokenFile, mBackup) then
          RaiseException('Nelze přejmenovat původní soubor. Nový token je v .new.');
        if not RenameFile(mNewFile, mTokenFile) then begin
          RenameFile(mBackup, mTokenFile);
          RaiseException('Nelze dokončit uložení tokenu Ebury. Nový token je v .new.');
        end;
        if not DeleteFile(mBackup) then RaiseException('Nelze odstranit starý token Ebury z .bak.');
        EBuryReadIdentity(mFile.Text, AToken, AContactID, AClientID);
        if AClientID <> mData.S['client_id'] then
          RaiseException('Po obnově tokenu se změnil klient Ebury.');
      finally
        mData.Free;
      end;
    finally
      mFile.Free;
    end;
  finally
    RemoveDir(mLock);
  end;
end;

function EBuryAPIRequest(AMethod, APath, AAccept, AToken, AContactID: string): Variant;
var
  mHTTP: Variant;
begin
  mHTTP := EBuryOpenRequest(AMethod, cEBuryApiURL + APath, AAccept);
  mHTTP.SetRequestHeader('Authorization', 'Bearer ' + AToken);
  mHTTP.SetRequestHeader('X-Contact-ID', AContactID);
  if cEBuryApiKey <> '' then
    mHTTP.SetRequestHeader('x-api-key', cEBuryApiKey);
  Result := mHTTP;
end;

function EBuryFindAccount(AToken, AContactID, AClientQuery: string): string;
var
  mHTTP: Variant;
  mJSON, mAccount: TJSONSuperObject;
  mID: string;
  I: Integer;
begin
  Result := '';
  mHTTP := EBuryAPIRequest('GET', '/accounts' + AClientQuery + '&currencies=HUF',
    'application/json', AToken, AContactID);
  mHTTP.Send();
  EBuryCheckStatus(mHTTP, 200, 'Načtení účtů Ebury');
  mJSON := TJSONSuperObject.ParseString(mHTTP.ResponseText, True);
  try
    for I := 0 to mJSON.AsArray.Length - 1 do begin
      mAccount := mJSON.AsArray.O[I];
      mID := mAccount.S['account_id'];
      if (mAccount.S['currency'] = 'HUF') and (mAccount.S['status'] = 'Enabled') and
         (mID <> '') and ((cEBuryAccountID = '') or (mID = cEBuryAccountID)) then begin
        if Result <> '' then
          RaiseException('Ebury vrátilo více aktivních účtů HUF. Vyplňte cEBuryAccountID.');
        Result := mID;
      end;
    end;
  finally
    mJSON.Free;
  end;
  if Result = '' then RaiseException('Ebury nevrátilo odpovídající aktivní účet HUF.');
end;

function EBuryCSVText(AValue: string): string;
var
  mFirst: string;
begin
  mFirst := Copy(TrimLeft(AValue), 1, 1);
  if (mFirst <> '') and (Pos(mFirst, '=+-@') > 0) then
    AValue := '''' + AValue;
  Result := '"' + StringReplace(AValue, '"', '""', [rfReplaceAll]) + '"';
end;

function EBuryCSVAmount(AAmount: Extended): string;
begin
  Result := StringReplace(FormatFloat('0.00', AAmount), '.', ',', [rfReplaceAll]);
end;

procedure EBurySaveCSV(ACSV: TStringList; AFileName: string);
var
  mStream: Variant;
begin
  // UTF-8 s BOM pro otevření v českém Excelu.
  mStream := CreateOleObject('ADODB.Stream');
  mStream.Charset := 'utf-8';
  mStream.Open();
  try
    mStream.WriteText(ACSV.Text);
    mStream.SaveToFile(AFileName, 2);
  finally
    mStream.Close();
  end;
end;

procedure EBuryAppendCSV(ACSV: TStringList; ATransaction: TJSONSuperObject;
  AAmount: Extended; AName, ABankAccount: string);
var
  mBalance, mBalanceAmount: TJSONSuperObject;
  mBalanceText: string;
  mValue: Extended;
begin
  mBalanceText := '';
  mBalance := ATransaction.O['balance'];
  if mBalance <> nil then begin
    mBalanceAmount := mBalance.O['amount'];
    if mBalanceAmount <> nil then begin
      if (mBalanceAmount.S['currency'] = 'HUF') and (mBalanceAmount.S['amount'] <> '') then begin
        mValue := NxIBStrToFloat(mBalanceAmount.S['amount']);
        if mBalance.S['credit_debit_indicator'] = 'Debit' then mValue := -Abs(mValue);
        mBalanceText := EBuryCSVAmount(mValue);
      end;
    end;
  end;
  ACSV.Add(EBuryCSVText(ATransaction.S['booking_datetime']) + ';' +
    EBuryCSVText(ATransaction.S['value_datetime']) + ';' +
    EBuryCSVAmount(AAmount) + ';HUF;' + mBalanceText + ';' +
    EBuryCSVText(ATransaction.S['credit_debit_indicator']) + ';' +
    EBuryCSVText(AName) + ';' + EBuryCSVText(ABankAccount) + ';' +
    EBuryCSVText(ATransaction.S['transaction_reference']) + ';' +
    EBuryCSVText(ATransaction.S['transaction_information']) + ';' +
    EBuryCSVText(ATransaction.S['additional_transaction_information']) + ';' +
    EBuryCSVText(ATransaction.S['status']) + ';' + EBuryCSVText(ATransaction.S['transaction_id']));
end;

procedure EBuryCounterparty(ATransaction: TJSONSuperObject; var mCredit: Boolean;
  var mName, mBankAccount: string);
var
  mAccount: TJSONSuperObject;
begin
  mCredit := ATransaction.S['credit_debit_indicator'] = 'Credit';
  if not mCredit and (ATransaction.S['credit_debit_indicator'] <> 'Debit') then
    RaiseException('Pohyb Ebury má neplatný směr platby.');
  if mCredit then begin
    mName := ATransaction.S['debtor_name'];
    mAccount := ATransaction.O['debtor_account'];
  end else begin
    mName := ATransaction.S['creditor_name'];
    mAccount := ATransaction.O['creditor_account'];
  end;
  mBankAccount := '';
  if mAccount <> nil then begin
    mBankAccount := mAccount.S['iban'];
    if mBankAccount = '' then mBankAccount := mAccount.S['account_number'];
  end;
end;

function EBuryCreditVarSymbol(AReference: string; ADay: TDateTime): string;
var
  I, mDigits: Integer;
  mCandidate, mPrefix, mPreviousPrefix: string;
begin
  Result := '';
  mPrefix := '2' + FormatDateTime('yy', ADay);
  mPreviousPrefix := '2' + FormatDateTime('yy', IncYear(ADay, -1));
  AReference := AReference + ' ';
  mDigits := 0;
  for I := 1 to Length(AReference) do begin
    if (AReference[I] >= '0') and (AReference[I] <= '9') then
      mDigits := mDigits + 1
    else begin
      if (mDigits >= 7) and (mDigits <= 10) then begin
        mCandidate := Copy(AReference, I - mDigits, mDigits);
        if (Copy(mCandidate, 1, 3) = mPrefix) or (Copy(mCandidate, 1, 3) = mPreviousPrefix) then begin
          // Při více různých kandidátech nechat párování na obsluze.
          if (Result <> '') and (Result <> mCandidate) then begin
            Result := '';
            Exit;
          end;
          Result := mCandidate;
        end;
      end;
      mDigits := 0;
    end;
  end;
end;

procedure EBuryAddRow(AStatement: TNxCustomBusinessObject; ATransaction: TJSONSuperObject;
  ADay: TDateTime; AExternalID: string; AAmount: Extended; mCredit: Boolean;
  mName, mBankAccount: string);
var
  mRows, mIDs: TNxCustomBusinessMonikerCollection;
  mRow, mID: TNxCustomBusinessObject;
  mReference, mVarSymbol: string;
begin
  mReference := ATransaction.S['transaction_reference'];
  if mReference = '' then mReference := ATransaction.S['transaction_information'];

  mRows := AStatement.GetLoadedCollectionMonikerForFieldCode(AStatement.GetFieldCode('Rows'));
  mRow := mRows.AddNewObject;
  mRow.Prefill;
  mRow.SetFieldValueAsBoolean('Credit', mCredit);
  mRow.SetFieldValueAsString('Currency_ID', AStatement.GetFieldValueAsString('BankAccount_ID.Currency_ID'));
  mRow.SetFieldValueAsDateTime('DocDate$Date', ADay);
  mRow.SetFieldValueAsFloat('Amount', Abs(AAmount));
  mRow.SetFieldValueAsString('Division_ID', AStatement.GetFieldValueAsString('BankAccount_ID.Division_ID'));
  mRow.SetFieldValueAsString('BankAccount', LeftStr(mBankAccount, 42));
  mRow.SetFieldValueAsString('FirmText', LeftStr(mName, 50));
  mRow.SetFieldValueAsString('Text', LeftStr('Ebury ' + mReference, 150));
  if mCredit then begin
    mVarSymbol := EBuryCreditVarSymbol(mReference, ADay);
    if mVarSymbol <> '' then
      mRow.SetFieldValueAsString('VarSymbol', mVarSymbol);
  end;
  if NxIsEmptyOID(mRow.GetFieldValueAsString('Firm_ID')) then
    mRow.SetFieldValueAsString('Firm_ID', 'AAA1000000');

  mIDs := mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('ExternalIDs'));
  mID := mIDs.AddNewObject;
  mID.Prefill;
  mID.SetFieldValueAsString('ExternalID', AExternalID);
end;

procedure EBuryImportTransactions(OS: TNxCustomObjectSpace; AAccountPath, AClientQuery, AToken, AContactID: string;
  ADay: TDateTime; ALogs, ACSV: TStringList);
var
  mHTTP: Variant;
  mStatement: TNxCustomBusinessObject;
  mSeen: TStringList;
  mCredit: Boolean;
  mName, mBankAccount: string;
  mJSON, mTransaction, mAmountJSON: TJSONSuperObject;
  mStatementID, mExistingID, mExternalID, mDayText, mValueDate, mPath, mTotalText, mWhere: string;
  mPage, mTotal, mExpectedTotal, mRead, mPageLength, mAdded, mExisting, mZero, I: Integer;
  mAmount: Extended;
begin
  ACSV.Clear;
  ACSV.Add('Zaúčtování;Valuta;Částka;Měna;Zůstatek HUF;Směr;Protistrana;Účet protistrany;' +
    'Reference;Informace;Doplňující informace;Stav;ID transakce');
  mDayText := FormatDateTime('yyyy-mm-dd', ADay);
  // Dotaz pokrývá obě hranice dne. Do výpisu patří pouze pohyby s value date daného dne (UTC).
  mPath := AAccountPath + '/transactions' + AClientQuery + '&page_size=50' +
    '&from_value_datetime=' + FormatDateTime('yyyy-mm-dd"T"hh":"nn', IncMinute(ADay, -1)) +
    '&to_value_datetime=' + FormatDateTime('yyyy-mm-dd', ADay + 1) + 'T00:00';
  mStatement := OS.CreateObject(Class_BankStatement);
  try
    mSeen := TStringList.Create;
    try
      mSeen.Sorted := True;
      mPage := 1;
      mExpectedTotal := -1;
      mRead := 0;
      mAdded := 0;
      mExisting := 0;
      mZero := 0;
      mWhere := ' FROM BankStatements WHERE BankAccount_ID=' + QuotedStr(cEBuryBankAccountID) +
        ' AND DocDate$Date=' + IntToStr(Trunc(ADay));
      if StrToIntDef(OS.SQLSelectFirstAsString('SELECT COUNT(*)' + mWhere, ''), -1) > 1 then
        RaiseException('Pro účet a den existuje více bankovních výpisů ABRA.');
      mStatementID := OS.SQLSelectFirstAsString('SELECT id' + mWhere, '');
      repeat
        mHTTP := EBuryAPIRequest('GET', mPath + '&page=' + IntToStr(mPage), 'application/json', AToken, AContactID);
        mHTTP.Send();
        EBuryCheckStatus(mHTTP, 200, 'Načtení pohybů Ebury, strana ' + IntToStr(mPage));
        mTotalText := mHTTP.GetResponseHeader('x-total-count');
        mTotal := StrToIntDef(mTotalText, -1);
        if mTotal < 0 then RaiseException('Ebury nevrátilo celkový počet pohybů.');
        if mPage = 1 then mExpectedTotal := mTotal;
        if mTotal <> mExpectedTotal then
          RaiseException('Počet pohybů Ebury se během stránkování změnil.');
        mJSON := TJSONSuperObject.ParseString(mHTTP.ResponseText, True);
        try
          mPageLength := mJSON.AsArray.Length;
          mRead := mRead + mPageLength;
          if (mRead > mTotal) or ((mPageLength = 0) and (mRead < mTotal)) then
            RaiseException('Ebury vrátilo nekonzistentní stránkování pohybů.');
          for I := 0 to mPageLength - 1 do begin
            mTransaction := mJSON.AsArray.O[I];
            mValueDate := Copy(mTransaction.S['value_datetime'], 1, 10);
            if Length(mValueDate) < 10 then RaiseException('Pohybu Ebury chybí value date.');
            if mValueDate = mDayText then begin
              mExternalID := mTransaction.S['transaction_id'];
              if mExternalID = '' then RaiseException('Pohybu Ebury chybí identifikátor.');
              if mSeen.IndexOf(mExternalID) >= 0 then
                RaiseException('Ebury vrátilo pohyb opakovaně v jednom výpisu.');
              mSeen.Add(mExternalID);
              mAmountJSON := mTransaction.O['amount'];
              if mAmountJSON = nil then RaiseException('Pohybu Ebury chybí částka.');
              if (mAmountJSON.S['currency'] <> 'HUF') or (mAmountJSON.S['amount'] = '') then
                RaiseException('Pohyb Ebury nemá platnou částku v HUF.');
              mAmount := NxIBStrToFloat(mAmountJSON.S['amount']);
              EBuryCounterparty(mTransaction, mCredit, mName, mBankAccount);
              mAmount := Abs(mAmount);
              if not mCredit then mAmount := -mAmount;
              // Archiv zahrnuje i pohyby dříve uložené v ABRA.
              EBuryAppendCSV(ACSV, mTransaction, mAmount, mName, mBankAccount);
              mExistingID := OS.SQLSelectFirstAsString(
                'SELECT MIN(r.ID) FROM BankStatementRowEIDS e JOIN BankStatements2 r ON r.ID=e.Parent_ID' +
                ' JOIN BankStatements s ON s.ID=r.Parent_ID WHERE s.BankAccount_ID=' + QuotedStr(cEBuryBankAccountID) +
                ' AND e.ExternalID=' + QuotedStr(mExternalID), '');
              if not NxIsEmptyOID(mExistingID) then
                mExisting := mExisting + 1
              else if mAmount = 0 then
                mZero := mZero + 1
              else begin
                if mAdded = 0 then begin
                  if NxIsEmptyOID(mStatementID) then begin
                    mStatement.New;
                    mStatement.Prefill;
                    mStatement.SetFieldValueAsString('BankAccount_ID', cEBuryBankAccountID);
                    mStatement.SetFieldValueAsDateTime('DocDate$Date', ADay);
                  end else
                    mStatement.Load(mStatementID);
                end;
                EBuryAddRow(mStatement, mTransaction, ADay, mExternalID, mAmount, mCredit, mName, mBankAccount);
                mAdded := mAdded + 1;
              end;
            end;
          end;
        finally
          mJSON.Free;
        end;
        mPage := mPage + 1;
      until mRead = mTotal;
      if mAdded > 0 then mStatement.Save;
      ALogs.Add(mDayText + ' – pohyby: ' + IntToStr(mSeen.Count) + ', nové: ' + IntToStr(mAdded) +
        ', již evidované: ' + IntToStr(mExisting) + ', nulové: ' + IntToStr(mZero));
    finally
      mSeen.Free;
    end;
  finally
    mStatement.Free;
  end;
end;

procedure GetEBuryStatementHUF(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mLogs, mCSV: TStringList;
  mToken, mContactID, mClientID, mClientQuery, mAccountPath, mFileName, mDayText, mStage: string;
  mDay, mToday: Integer;
begin
  Success := False;
  mToday := Trunc(Date);
  mLogs := TStringList.Create;
  try
    mLogs.Add(cEBuryLogDivider);
    mLogs.Add(DateTimeToStr(Now) + ' – začátek importu eBury HUF (účet ABRA ' + cEBuryBankAccountID + ')');
    try
      mStage := 'Příprava importu';
      if OS.SQLSelectFirstAsString(
        'SELECT c.Code FROM BankAccounts b JOIN Currencies c ON c.ID=b.Currency_ID' +
        ' WHERE b.ID=' + QuotedStr(cEBuryBankAccountID) + ' AND b.Hidden=''N''', '') <> 'HUF' then
        RaiseException('Účet ABRA ' + cEBuryBankAccountID + ' není dostupný účet v HUF.');
      if not ForceDirectories(cEBuryArchiveDirectory) then
        RaiseException('Složka archivu není dostupná: ' + cEBuryArchiveDirectory);
      mStage := 'Načtení nebo obnova tokenu';
      EBuryAuthenticate(mToken, mContactID, mClientID);
      mClientQuery := '?client_id=' + EBuryFormEncode(mClientID);
      mStage := 'Výběr účtu HUF';
      mAccountPath := '/accounts/' + EBuryFormEncode(EBuryFindAccount(mToken, mContactID, mClientQuery));
      Success := True;
      for mDay := mToday - 2 to mToday do begin
        mDayText := FormatDateTime('yyyy-mm-dd', mDay);
        mFileName := cEBuryArchiveDirectory + '\EBury_HUF_' + FormatDateTime('yyyymmdd', mDay) + '.csv';
        try
          mCSV := TStringList.Create;
          try
            mStage := 'Import pohybů';
            EBuryImportTransactions(OS, mAccountPath, mClientQuery, mToken, mContactID, mDay, mLogs, mCSV);
            mStage := 'Uložení CSV';
            EBurySaveCSV(mCSV, mFileName);
            mLogs.Add(mDayText + ' – uložen výpis ' + mFileName);
          finally
            mCSV.Free;
          end;
        except
          Success := False;
          mLogs.Add(mDayText + ' – ' + mStage + ': ' + ExceptionMessage);
        end;
      end;
    except
      Success := False;
      mLogs.Add(mStage + ': ' + ExceptionMessage);
    end;
    mLogs.Add(DateTimeToStr(Now) + ' – konec importu eBury HUF');
    mLogs.Add(cEBuryLogDivider);
    LogInfoStr := NxCrLf + mLogs.Text;
  finally
    mLogs.Free;
  end;
end;

begin
end.
