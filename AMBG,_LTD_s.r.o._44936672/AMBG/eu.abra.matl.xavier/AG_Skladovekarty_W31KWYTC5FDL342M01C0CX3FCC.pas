const
  cXavierPriceListID = '1000000101';
  cTargetPricesSQL =
    'SELECT pd.ID, CASE WHEN c.Code = ''CZK'' THEN 1725 ELSE 69 END AS TargetAmount ' +
    'FROM PriceDefinitions pd JOIN Currencies c ON c.ID = pd.Currency_ID ' +
    'WHERE pd.Hidden = ''N'' AND (' +
    '  (c.Code = ''CZK'' AND pd.Code IN (''1'', ''16'')) OR ' +
    '  (c.Code = ''EUR'' AND pd.Code IN (' +
    '    ''18'', ''19'', ''20'', ''21'', ''22'', ''23'', ''24'', ''25'', ' +
    '    ''26'', ''27'', ''28'', ''29'', ''30'', ''31'', ''32'', ''33'', ' +
    '    ''34'', ''35'', ''36'', ''37'', ''38'', ''39'', ''40'', ''41'')))';

function FillXavierPrice(APriceRows: TNxCustomBusinessMonikerCollection;
  const APriceID, AMainUnit: String; AMainUnitRate, AAmount: Extended): Boolean;
var
  mRow, mMainRow: TNxCustomBusinessObject;
  i: Integer;
begin
  Result := False;
  mMainRow := nil;
  for i := 0 to APriceRows.Count - 1 do
  begin
    mRow := APriceRows.BusinessObject[i];
    if mRow.GetFieldValueAsString('Price_ID') <> APriceID then Continue;
    // ABRA může cenu hlavní jednotky dopočítat z jiné jednotky téže definice.
    if mRow.GetFieldValueAsFloat('Amount') <> 0 then Exit;
    if mRow.GetFieldValueAsBoolean('TieredPrice') then Exit;
    if mRow.GetFieldValueAsString('QUnit') = AMainUnit then
      mMainRow := mRow;
  end;

  // Nezadanou (nulovou) cenu ABRA běžně neukládá jako řádek.
  if not Assigned(mMainRow) then
  begin
    mMainRow := APriceRows.AddNewObject;
    mMainRow.Prefill;
    mMainRow.SetFieldValueAsString('Price_ID', APriceID);
    mMainRow.SetFieldValueAsString('QUnit', AMainUnit);
    mMainRow.SetFieldValueAsFloat('UnitRate', AMainUnitRate);
  end;
  mMainRow.SetFieldValueAsFloat('Amount', AAmount);
  Result := True;
end;

function FillXavierCardPrices(AOS: TNxCustomObjectSpace; ADefinitions: TMemoryDataset;
  const ACardID, AValidityID: String; AToday: Integer): Integer;
var
  mSource, mEditableCopy, mTarget, mCard: TNxCustomBusinessObject;
  mPriceRows: TNxCustomBusinessMonikerCollection;
  mSourceID, mSourceValidityID, mMainUnit: String;
  mMainUnitRate: Extended;
  mCreatePriceItem: Boolean;
begin
  Result := 0;
  // Ukončená položka musí zůstat ve výběru, aby se nesáhlo po její starší ceně.
  mSourceID := AOS.SQLSelectFirstAsString(
    'SELECT TOP 1 sp.ID FROM StorePrices sp ' +
    'LEFT JOIN PriceListValidities pv ON pv.ID = sp.PriceListValidity_ID AND pv.Parent_ID = sp.PriceList_ID ' +
    'WHERE sp.PriceList_ID = ' + QuotedStr(cXavierPriceListID) +
    ' AND sp.StoreCard_ID = ' + QuotedStr(ACardID) +
    ' AND (pv.ValidFromDate$Date <= ' + IntToStr(AToday) +
    ' OR sp.PriceListValidity_ID IS NULL OR sp.PriceListValidity_ID = ''0000000000'') ' +
    'ORDER BY pv.ValidFromDate$Date DESC, sp.ID DESC', '');

  mSource := AOS.CreateObject(Class_StorePrice);
  mEditableCopy := nil;
  mTarget := mSource;
  try
    mCreatePriceItem := NxIsEmptyOID(mSourceID);
    if not mCreatePriceItem then
    begin
      mSource.Load(mSourceID, nil);
      mSourceValidityID := mSource.GetFieldValueAsString('PriceListValidity_ID');
      // Starší ukončení zůstane v historii. Pro dnešní platnost vznikne nová položka.
      mCreatePriceItem := mSource.GetFieldValueAsBoolean('DeletedFromPriceList') and
        not NxIsEmptyOID(AValidityID) and (mSourceValidityID <> AValidityID);
    end;

    if mCreatePriceItem then
    begin
      mSource.New;
      mSource.Prefill;
      mSource.SetFieldValueAsString('StoreCard_ID', ACardID);
      mSource.SetFieldValueAsString('PriceList_ID', cXavierPriceListID);
      if not NxIsEmptyOID(AValidityID) then
        mSource.SetFieldValueAsString('PriceListValidity_ID', AValidityID);
      mSource.Save;
      // Uložená instance je do konce transakce ve stavu osSaving.
      mEditableCopy := AOS.CreateObject(Class_StorePrice);
      mEditableCopy.Load(mSource.OID, nil);
      mTarget := mEditableCopy;
    end;

    mPriceRows := mTarget.GetLoadedCollectionMonikerForFieldCode(mTarget.GetFieldCode('PriceRows'));

    mCard := AOS.CreateObject(Class_StoreCard);
    try
      mCard.Load(ACardID, nil);
      mMainUnit := mCard.GetFieldValueAsString('MainUnitCode');
      mMainUnitRate := mCard.GetFieldValueAsFloat('MainUnitRate');
    finally
      mCard.Free;
    end;
    if NxIsBlankEx(mMainUnit) or (mMainUnitRate <= 0) then
      RaiseException('Skladová karta nemá platnou hlavní jednotku.');

    if not mCreatePriceItem and not NxIsEmptyOID(AValidityID) and
      (mSourceValidityID <> AValidityID) then
    begin
      // Převzetí celé položky zachová ostatní ceny i jejich odstupňování.
      mEditableCopy := mSource.Clone;
      mTarget := mEditableCopy;
      mTarget.SetFieldValueAsString('PriceListValidity_ID', AValidityID);
      mPriceRows := mTarget.GetLoadedCollectionMonikerForFieldCode(mTarget.GetFieldCode('PriceRows'));
    end;

    ADefinitions.First;
    while not ADefinitions.Eof do
    begin
      if FillXavierPrice(mPriceRows, ADefinitions.FieldByName('ID').AsString, mMainUnit,
        mMainUnitRate, ADefinitions.FieldByName('TargetAmount').AsInteger) then
        Inc(Result);
      ADefinitions.Next;
    end;
    if Result > 0 then
    begin
      if mTarget.GetFieldValueAsBoolean('DeletedFromPriceList') then
        mTarget.SetFieldValueAsBoolean('DeletedFromPriceList', False);
      mTarget.Save;
    end;
  finally
    mEditableCopy.Free;
    mSource.Free;
  end;
end;

procedure XavierFillPricesClick(Sender: TBasicAction);
var
  mSite: TBusRollSiteForm;
  mOS: TNxCustomObjectSpace;
  mIDs, mErrors: TStringList;
  mDefinitions: TMemoryDataset;
  mValidityID, mMessage: String;
  i, mToday, mChanged, mCardPrices, mPriceCount, mFailed: Integer;
begin
  mSite := TBusRollSiteForm(Sender.Site);
  if mSite.Edit then
  begin
    NxShowSimpleMessage('Nejprve ukončete editaci skladové karty.', mSite);
    Exit;
  end;

  mIDs := TStringList.Create;
  try
    mSite.List.GetSelectedId(mIDs);
    if mIDs.Count = 0 then
    begin
      NxShowSimpleMessage('Označte skladové karty, kterým chcete doplnit ceny.', mSite);
      Exit;
    end;

    mOS := mSite.BaseObjectSpace;
    if mOS.InTransaction then
    begin
      NxShowSimpleMessage('Nejprve dokončete probíhající změny v agendě.', mSite);
      Exit;
    end;

    mToday := Trunc(Date);
    mValidityID := mOS.SQLSelectFirstAsString(
      'SELECT TOP 1 ID FROM PriceListValidities WHERE Parent_ID = ' + QuotedStr(cXavierPriceListID) +
      ' AND ValidFromDate$Date <= ' + IntToStr(mToday) + ' ORDER BY ValidFromDate$Date DESC, ID DESC', '');

    mDefinitions := TMemoryDataset.Create(nil);
    try
      mOS.SQLSelect2(cTargetPricesSQL, mDefinitions);
      if mDefinitions.IsEmpty then
      begin
        NxShowSimpleMessage('V ABRA nejsou dostupné požadované definice cen v CZK ani EUR.', mSite);
        Exit;
      end;

      mErrors := TStringList.Create;
      try
        mChanged := 0;
        mPriceCount := 0;
        mFailed := 0;
        WaitWin.StartProgress('Doplnění nulových cen', '', mIDs.Count);
        try
          for i := 0 to mIDs.Count - 1 do
          begin
            try
              mOS.StartTransaction(taReadCommited);
              try
                mCardPrices := FillXavierCardPrices(mOS, mDefinitions, mIDs[i], mValidityID, mToday);
                if mCardPrices > 0 then
                  mOS.Commit;
              finally
                if mOS.InTransaction then
                  mOS.RollBack;
              end;
              if mCardPrices > 0 then Inc(mChanged);
              mPriceCount := mPriceCount + mCardPrices;
            except
              Inc(mFailed);
              mMessage := 'Karta ' + mIDs[i] + ': ' + ExceptionMessage;
              OutputDebugString('Xavier – doplnění cen: ' + mMessage);
              if mErrors.Count < 10 then mErrors.Add(mMessage);
            end;
            WaitWin.StepIt;
          end;
        finally
          WaitWin.Stop;
        end;

        mMessage := 'Doplněno ' + IntToStr(mPriceCount) + ' cen. Upraveno ' +
          IntToStr(mChanged) + ' z ' + IntToStr(mIDs.Count) + ' označených karet.';
        if mFailed > 0 then
          mMessage := mMessage + NxCrLf + 'Počet chyb je ' + IntToStr(mFailed) + '.' + NxCrLf + mErrors.Text;
        if mFailed > mErrors.Count then
          mMessage := mMessage + 'Úplný výpis chyb je v ladicím výstupu ABRA Gen.';
        if mChanged > 0 then
        begin
          try
            mSite.RefreshData;
          except
            mMessage := mMessage + NxCrLf + 'Seznam se nepodařilo obnovit.' + NxCrLf + ExceptionMessage;
          end;
        end;
        NxShowSimpleMessage(mMessage, mSite);
      finally
        mErrors.Free;
      end;
    finally
      mDefinitions.Free;
    end;
  finally
    mIDs.Free;
  end;
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name := 'actXavierFillZeroPrices';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '# Doplnit nulové ceny #';
  mAction.Hint := 'Doplní nulové ceny označených karet v aktuální platnosti ceníku';
  mAction.Category := 'tabList';
  mAction.OnExecute := @XavierFillPricesClick;
end;

begin
end.
