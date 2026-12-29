procedure InitSite_Hook(Self: TSiteForm);
var
  Action: TAction;
begin
  Action := Self.GetNewAction;
  Action.ShowControl := True;
  Action.ShowMenuItem := True;
  Action.Caption := 'Storno platby';
  Action.ShortCut := TextToShortCut('Ctrl+K');
  Action.Hint := 'Stornuje poslední dosud nestornovanou platbu OSPE nebo PPZeshop bez komunikace s terminálem';
  Action.Category := 'tabPays';
  Action.KeepApart := True;
  Action.OnExecute := @CancelEET;
end;

// Klíč obsahuje typ, ID a verzi platby. Vazba je v doplňkovém čísle storna.
function PaymentSQL(ATable, AQueue, AKind, AInvoiceID: string): string;
begin
  Result := 'select ' + QuotedStr(AKind) + ' || p.ID || cast(p.ObjVersion as varchar(12)) as PayKey, ' +
    'p.CreatedAt$DATE as CreatedAt, p.DocDate$DATE as PayDate, p.Amount as PayAmount ' +
    'from ' + ATable + ' p join DocQueues q on q.ID=p.DocQueue_ID ' +
    'where p.PDocumentType=''03'' and p.PDocument_ID=' + QuotedStr(AInvoiceID) +
    ' and q.Code=' + QuotedStr(AQueue) + ' and p.Amount<>0 ' +
    'and not exists (select 1 from ' + ATable + ' s where s.PDocument_ID=p.PDocument_ID ' +
    'and s.PDocumentType=p.PDocumentType and s.DocQueue_ID=p.DocQueue_ID ' +
    'and s.Currency_ID=p.Currency_ID and s.Amount=-p.Amount and ' +
    '((p.Amount>0 and s.ExternalNumber=''STORNO-'' || p.ID) or ' +
    '(p.Amount<0 and p.ExternalNumber=''STORNO-'' || s.ID)))';
end;

function LastPayment(AOS: TNxCustomObjectSpace; AInvoiceID: string; var AError: string): string;
var
  SQL, PaidInvoice: string;
begin
  Result := '';
  AError := '';
  PaidInvoice := ' where PDocumentType=''03'' and PDocument_ID=' + QuotedStr(AInvoiceID);
  if AOS.SQLSelectFirstAsString('select ID from CashPaid' + PaidInvoice +
    ' union all select ID from OtherExpenses' + PaidInvoice, '') <> '' then begin
    AError := 'Faktura má výdajovou platbu. Zkontrolujte ručně, zda již nešlo o storno.';
    Exit;
  end;

  // Nepřiřazenou zápornou platbu řešíme přednostně, nikdy ji znovu nestornujeme.
  SQL := 'select first 1 x.PayKey from (' +
    PaymentSQL('OtherIncomes', 'OSPE', 'O', AInvoiceID) + ' union all ' +
    PaymentSQL('CashReceived', 'PPZeshop', 'P', AInvoiceID) + ') x ' +
    'order by case when x.PayAmount<0 then 0 else 1 end, ' +
    'x.CreatedAt desc, x.PayDate desc, x.PayKey desc';
  Result := Trim(AOS.SQLSelectFirstAsString(SQL, ''));
end;

function SaveReversal(ASource, AReverse: TNxCustomBusinessObject; ACard: Boolean): string;
var
  SourceRows, NewRows: TNxCustomBusinessMonikerCollection;
  SourceRow, NewRow: TNxCustomBusinessObject;
  LabelText, Link, PriceField: string;
  I: Integer;
begin
  Result := '';
  Link := 'STORNO-' + ASource.OID;
  LabelText := 'Storno ' + ASource.DisplayName;
  AReverse.New;
  AReverse.Prefill;
  AReverse.SetFieldValueAsString('DocQueue_ID', ASource.GetFieldValueAsString('DocQueue_ID'));
  if not ACard then
    AReverse.SetFieldValueAsString('CashDesk_ID', ASource.GetFieldValueAsString('CashDesk_ID'));
  AReverse.SetFieldValueAsBoolean('VATDocument', False);
  AReverse.SetFieldValueAsString('Firm_ID', ASource.GetFieldValueAsString('Firm_ID'));
  AReverse.SetFieldValueAsString('Currency_ID', ASource.GetFieldValueAsString('Currency_ID'));
  AReverse.SetFieldValueAsString('PDocumentType', '03');
  AReverse.SetFieldValueAsString('PDocument_ID', ASource.GetFieldValueAsString('PDocument_ID'));
  AReverse.SetFieldValueAsString('ExternalNumber', Link);
  AReverse.SetFieldValueAsString('Description', Copy(LabelText, 1, 50));
  AReverse.SetFieldValueAsBoolean('EET', ASource.GetFieldValueAsBoolean('EET'));

  // Elektronickou platbu určí řada. Nepřebíráme autorizaci ani nevoláme terminál.
  if ACard then PriceField := 'TAmount' else PriceField := 'TotalPrice';
  SourceRows := ASource.GetLoadedCollectionMonikerForFieldCode(ASource.GetFieldCode('Rows'));
  NewRows := AReverse.GetCollectionMonikerForFieldCode(AReverse.GetFieldCode('Rows'));
  for I := 0 to SourceRows.Count - 1 do begin
    SourceRow := SourceRows.BusinessObject[I];
    if not ACard then
      if SourceRow.GetFieldValueAsInteger('RowType') <> 1 then begin
        Result := 'Platba obsahuje jiný typ řádku než text s částkou.';
        Exit;
      end;
    NewRow := NewRows.AddNewObject;
    if not ACard then NewRow.SetFieldValueAsInteger('RowType', 1);
    NewRow.SetFieldValueAsString('Text', LabelText);
    NewRow.SetFieldValueAsString('Division_ID', SourceRow.GetFieldValueAsString('Division_ID'));
    NewRow.SetFieldValueAsString('IncomeType_ID', SourceRow.GetFieldValueAsString('IncomeType_ID'));
    NewRow.SetFieldValueAsFloat(PriceField, -SourceRow.GetFieldValueAsFloat(PriceField));
  end;
  AReverse.Save;
  if (Abs(AReverse.GetFieldValueAsFloat('Amount') + ASource.GetFieldValueAsFloat('Amount')) > 0.001)
    or (AReverse.GetFieldValueAsString('DocQueue_ID') <> ASource.GetFieldValueAsString('DocQueue_ID'))
    or (AReverse.GetFieldValueAsString('Currency_ID') <> ASource.GetFieldValueAsString('Currency_ID'))
    or (AReverse.GetFieldValueAsString('ExternalNumber') <> Link)
    or (AReverse.GetFieldValueAsString('PDocument_ID') <> ASource.GetFieldValueAsString('PDocument_ID'))
    or (AReverse.GetFieldValueAsBoolean('EET') <> ASource.GetFieldValueAsBoolean('EET'))
    or (AReverse.GetFieldValueAsBoolean('ElectronicPayment') <> ACard)
    or AReverse.GetFieldValueAsBoolean('ElectronicPaymentPaid') then begin
    Result := 'Kontrola storna po uložení selhala. Storno nebude zapsáno.';
    Exit;
  end;
  if ASource.GetFieldValueAsBoolean('EET') then
    if NxIsEmptyOID(AReverse.GetFieldValueAsString('EETTurnover_ID')) then
      Result := 'Nevznikla tržba EET. Storno nebude zapsáno.';
end;

function SendReversalEET(AReverse: TNxCustomBusinessObject): string;
var
  Turnover: TNxCustomBusinessObject;
  Msg: string;
begin
  Result := '';
  Turnover := AReverse.ObjectSpace.CreateObject(Class_EETTurnover);
  try
    Turnover.Load(AReverse.GetFieldValueAsString('EETTurnover_ID'), nil);
    if Turnover.GetFieldValueAsInteger('TurnoverState') <> 2 then begin
      Msg := '';
      if not TNxEETTurnover(Turnover).Process(Msg) then begin
        Result := Msg;
        if Result = '' then Result := 'ABRA nepotvrdila odeslání tržby.';
      end;
    end;
  finally
    Turnover.Free;
  end;
end;

procedure RunReversal(Site: TDynSiteForm);
var
  OS: TNxCustomObjectSpace;
  Invoice, Payment, Reversal: TNxCustomBusinessObject;
  InvoiceID, PayKey, Question, Info, ErrorText: string;
  Card: Boolean;
begin
  Invoice := Site.CurrentObject;
  if not Assigned(Invoice) then Exit;
  InvoiceID := Invoice.OID;
  if NxIsEmptyOID(InvoiceID) then Exit;
  OS := Invoice.ObjectSpace;
  PayKey := LastPayment(OS, InvoiceID, ErrorText);
  if ErrorText <> '' then begin
    NxShowMessage('Storno platby', ErrorText, mdError, False, Site);
    Exit;
  end;
  if PayKey = '' then begin
    ShowMessage('Faktura nemá žádnou další platbu OSPE ani PPZeshop ke stornu.');
    Exit;
  end;
  Card := Copy(PayKey, 1, 1) = 'O';
  if Card then Payment := OS.CreateObject(Class_OtherIncome)
  else Payment := OS.CreateObject(Class_CashReceived);
  try
    Payment.Load(Copy(PayKey, 2, 10), nil);
    if (Payment.GetFieldValueAsString('PDocument_ID') <> InvoiceID) or
       (Payment.GetFieldValueAsString('PDocumentType') <> '03') then begin
      NxShowMessage('Storno platby', 'Vazba platby na fakturu se změnila. Obnovte fakturu.', mdError, False, Site);
      Exit;
    end;
    if Payment.GetFieldValueAsFloat('Amount') <= 0 then begin
      NxShowMessage('Storno platby', 'Na faktuře je záporná platba bez jednoznačné vazby. Zkontrolujte ' + Payment.DisplayName + '.', mdError, False, Site);
      Exit;
    end;
    if Payment.GetFieldValueAsString('Currency_ID.Code') <> 'CZK' then begin
      NxShowMessage('Storno platby', 'U cizí měny je nutné zkontrolovat kurz ručně.', mdError, False, Site);
      Exit;
    end;
    Question := 'Stornovat platbu ' + Payment.DisplayName + ' ve výši ' +
      FormatFloat('#,##0.00', Payment.GetFieldValueAsFloat('Amount')) + ' Kč na faktuře ' +
      Invoice.DisplayName + '?';
    if Card then Question := Question + #13#10 + 'Peníze se na kartu nevrátí.';
    if Payment.GetFieldValueAsBoolean('EET') then
      Question := Question + #13#10 + 'Záporná tržba se odešle do EET.';
    if MessageDlg(Question, mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;

    if Card then Reversal := OS.CreateObject(Class_OtherIncome)
    else Reversal := OS.CreateObject(Class_CashReceived);
    try
      if OS.InTransaction then begin
        NxShowMessage('Storno platby', 'Nejdříve dokončete rozpracované změny.', mdError, False, Site);
        Exit;
      end;
      OS.StartTransaction(taReadCommited);
      try
        // Firebird: dvě obsluhy nesmí současně stornovat stejnou platbu.
        if OS.SQLSelectFirstAsString('select ID from IssuedInvoices where ID=' +
          QuotedStr(InvoiceID) + ' with lock', '') <> InvoiceID then
          ErrorText := 'Fakturu se nepodařilo zamknout.'
        else if LastPayment(OS, InvoiceID, ErrorText) <> PayKey then begin
          if ErrorText = '' then
            ErrorText := 'Platby se mezitím změnily. Obnovte fakturu a zkuste akci znovu.';
        end else
          ErrorText := SaveReversal(Payment, Reversal, Card);
        if ErrorText = '' then OS.Commit;
      finally
        if OS.InTransaction then OS.Rollback;
      end;
      if ErrorText <> '' then begin
        NxShowMessage('Storno platby', ErrorText, mdError, False, Site);
        Exit;
      end;

      // Volání EET až po potvrzení databázové transakce.
      Info := 'Uloženo storno ' + Reversal.DisplayName + ' k platbě ' + Payment.DisplayName + '.';
      if Reversal.GetFieldValueAsBoolean('EET') then begin
        try
          ErrorText := SendReversalEET(Reversal);
        except
          ErrorText := ExceptionMessage;
          if ErrorText = '' then ErrorText := 'Chyba při komunikaci s EET.';
        end;
        if ErrorText = '' then Info := Info + #13#10 + 'Tržba byla zaevidována v EET.';
      end;
      if ErrorText <> '' then
        NxShowMessage('Storno platby', Info + #13#10 +
          'Odeslání EET nebylo potvrzeno. Storno neopakujte. Zkontrolujte doklad v agendě Tržby EET.' +
          #13#10 + ErrorText, mdError, False, Site)
      else
        ShowMessage(Info);
      Site.RefreshData;
    finally
      Reversal.Free;
    end;
  finally
    Payment.Free;
  end;
end;

procedure CancelEET(Sender: TComponent);
begin
  try
    RunReversal(TDynSiteForm(Sender.DynSite));
  except
    NxShowMessage('Storno platby', ExceptionMessage, mdError, False, Sender.Site);
  end;
end;

begin
end.
