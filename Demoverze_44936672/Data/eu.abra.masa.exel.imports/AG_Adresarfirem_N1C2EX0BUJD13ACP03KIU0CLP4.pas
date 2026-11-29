procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportXMLFirms';
  mAction.Caption := 'Import z XML Pohoda';
  mAction.Hint := 'XML';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportXMLFirms;
end;

function FirmXMLText(ANode: Variant; const AXPath: string): string;
var
  mNodes, mNode: Variant;
begin
  Result := '';
  mNodes := ANode.selectNodes(AXPath);
  if mNodes.Length > 0 then begin
    mNode := mNodes.Item(0);
    Result := mNode.text;
    Result := Trim(Result);
  end;
end;

function FindOrCreateDivision(AOS: TNxCustomObjectSpace; const ACode: string): string;
var
  mDivision: TNxCustomBusinessObject;
begin
  if Length(ACode) > 5 then
    RaiseException('Kód střediska je delší než 5 znaků: ' + ACode);

  Result := AOS.SQLSelectFirstAsString(
    'select ID from Divisions where Hidden=''N'' and Code=' + QuotedStr(ACode), '');
  if not NxIsEmptyOID(Result) then
    Exit;

  mDivision := AOS.CreateObject(Class_Division);
  try
    mDivision.New;
    mDivision.Prefill;
    mDivision.SetFieldValueAsString('Code', ACode);
    mDivision.SetFieldValueAsString('Name', ACode);
    mDivision.Save;
    Result := mDivision.OID;
  finally
    mDivision.Free;
  end;
end;

function NormalizeFirmAccount(const AAccount: string): string;
begin
  Result := UpperCase(StringReplace(Trim(AAccount), ' ', '', [rfReplaceAll]));
end;

procedure ImportFirmBankAccounts(AFirm: TNxCustomBusinessObject; AEntry: Variant);
var
  mNodes, mNode: Variant;
  mRows: TNxCustomBusinessMonikerCollection;
  mAccount: TNxCustomBusinessObject;
  mNumber, mBankCode, mValue: string;
  mIsIBAN, mDefault: Boolean;
  mPass, i, j: Integer;
begin
  mNodes := AEntry.selectNodes('./*[local-name()="addressbookAccount"]/*[local-name()="accountItem"]');
  if mNodes.Length = 0 then
    Exit;

  mRows := AFirm.GetLoadedCollectionMonikerForFieldCode(AFirm.GetFieldCode('Rows'));
  // Výchozí účet z POHODY přidáme první, aby se předvyplňoval u firmy bez účtů.
  for mPass := 0 to 1 do
    for i := 0 to mNodes.Length - 1 do begin
      mNode := mNodes.Item(i);
      mValue := LowerCase(FirmXMLText(mNode, './*[local-name()="defaultAccount"]'));
      mDefault := (mValue = 'true') or (mValue = '1');
      if mDefault <> (mPass = 0) then
        Continue;

      mNumber := NormalizeFirmAccount(FirmXMLText(mNode, './*[local-name()="accountNumber"]'));
      if mNumber = '' then
        Continue;

      mBankCode := FirmXMLText(mNode, './*[local-name()="bankCode"]');
      mIsIBAN := (Length(mNumber) >= 4)
        and (Pos(Copy(mNumber, 1, 1), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') > 0)
        and (Pos(Copy(mNumber, 2, 1), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') > 0)
        and (Pos(Copy(mNumber, 3, 1), '0123456789') > 0)
        and (Pos(Copy(mNumber, 4, 1), '0123456789') > 0);
      if (not mIsIBAN) and (Pos('/', mNumber) = 0) and (mBankCode <> '') then
        mNumber := mNumber + '/' + mBankCode;

      j := 0;
      while j < mRows.Count do begin
        mAccount := mRows.BusinessObject(j);
        if NormalizeFirmAccount(mAccount.GetFieldValueAsString('BankAccount')) = mNumber then
          Break;
        j := j + 1;
      end;
      if j < mRows.Count then
        Continue;

      mAccount := mRows.AddNewObject;
      mAccount.SetFieldValueAsString('BankAccount', mNumber);
      mAccount.SetFieldValueAsString('Name', FirmXMLText(mNode, './*[local-name()="bankName"]'));
      mAccount.SetFieldValueAsString('NameAccount', FirmXMLText(mNode, './*[local-name()="description"]'));
      mAccount.SetFieldValueAsString('SpecSymbol', FirmXMLText(mNode, './*[local-name()="symSpec"]'));
      mValue := FirmXMLText(mNode, './*[local-name()="bankStreet"]');
      if mValue <> '' then
        mAccount.SetFieldValueAsString('Address_ID.Street', mValue);
      mValue := FirmXMLText(mNode, './*[local-name()="bankCity"]');
      if mValue <> '' then
        mAccount.SetFieldValueAsString('Address_ID.City', mValue);
    end;
end;

procedure SaveImportedFirm(AOS: TNxCustomObjectSpace; AFirm: TNxCustomBusinessObject; AEntry: Variant);
var
  mCentreCode: string;
  mOwnTransaction: Boolean;
begin
  mCentreCode := FirmXMLText(AEntry,
    './*[local-name()="addressbookHeader"]/*[local-name()="centre"]/*[local-name()="ids"]');
  mOwnTransaction := not AOS.InTransaction;
  if mOwnTransaction then
    AOS.StartTransaction(taReadCommited);
  try
    if mCentreCode <> '' then
      AFirm.SetFieldValueAsString('X_Division_ID', FindOrCreateDivision(AOS, mCentreCode));
    ImportFirmBankAccounts(AFirm, AEntry);
    AFirm.Save;
    if mOwnTransaction then
      AOS.Commit;
  except
    if mOwnTransaction then
      AOS.RollBack;
    RaiseException(ExceptionMessage);
  end;
end;

procedure ImportXMLFirms(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS:TNxCustomObjectSpace;
  mXML, currNode, EntryNode: Variant;
  mOpenDlg: TOpenDialog;
  mCount, i: integer;
  mProgressStarted: Boolean;
  mFirmName, mFirmICO, mFirmDIC, mFirmStreet, mFirmCity, mFirmPostCode:string;
  mPohodaID, mFirm_ID, mErr:string;
  mBO:TNxCustomBusinessObject;
begin
  mSite := TComponent(Sender).Site;
  mOS:=msite.BaseObjectSpace;
  mBO := nil;
  mProgressStarted := False;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import z XML';
    mOpenDlg.Filter := 'Soubory s daty (*.xml)|*.xml';
    if mOpenDlg.Execute then begin
      mXML := CreateOleObject('Msxml2.DOMDocument.6.0');
      mXML.async := false;
      mXML.resolveExternals := false;
      mXML.validateOnParse := false;

      if mXML.load(mOpenDlg.FileName) then begin
        EntryNode := mXML.documentElement.selectNodes('//*[local-name()="addressbook"]');

        if not VarIsNull(EntryNode) then
          mCount := min(100000000, EntryNode.Length)
        else
          mCount := 0;
        if mCount > 0 then begin
          WaitWin.StartProgress('Import firem z XML', '0 / ' + IntToStr(mCount), mCount);
          mProgressStarted := True;
        end;
        mBO:=mOS.CreateObject(Class_Firm);
        for i := 0 to mCount - 1 do begin
          currNode := EntryNode.Item(i);
          mPohodaID:='';
          mFirmName := '';
          mFirmICO :='';
          mFirmDIC :='';
          mFirmStreet:='';
          mFirmCity:='';
          mFirmPostCode:='';
          mFirm_ID:='';
          try mPohodaID := currNode.selectSingleNode('.//*[local-name()="addressbookHeader"]/*[local-name()="id"]').text; except end;
          try mFirmName := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="company"]').text; except end;
          try mFirmICO  := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="ico"]').text; except end;
          try mFirmDIC  := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="dic"]').text; except end;
          try mFirmStreet := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="street"]').text; except end;
          try mFirmCity := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="city"]').text; except end;
          try mFirmPostCode := currNode.selectSingleNode('.//*[local-name()="address"]/*[local-name()="zip"]').text; except end;
          if not(NxIsBlank(mFirmICO)) and NxIsEmptyOID(mFirm_ID) then
            mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and OrgIdentNumber='+QuotedStr(mFirmICO),'');
          if not(NxIsBlank(mFirmDIC)) and NxIsEmptyOID(mFirm_ID) then
            mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and VATIdentNumber='+QuotedStr(mFirmDIC),'');
          if not(NxIsBlank(mFirmName)) and NxIsEmptyOID(mFirm_ID) then
            mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_id is null and Name='+QuotedStr(mFirmName),'');
          if NxIsEmptyOID(mFirm_ID) then begin
            mBO.New;
            mBO.Prefill;
            mBO.SetFieldValueAsString('Name', mFirmName);
            mBO.SetFieldValueAsString('OrgIdentNumber', mFirmICO);
            mBO.SetFieldValueAsString('VATIdentNumber', mFirmDIC);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Street', mFirmStreet);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.City', mFirmCity);
            mBO.SetFieldValueAsString('ResidenceAddress_ID.Postcode', mFirmPostCode);
          end else
            mBO.load(mFirm_ID,nil);

          mBO.SetFieldValueAsString('X_PohodaID',mPohodaID);
          SaveImportedFirm(mOS, mBO, currNode);
          try
            TNxFirm(mBO).GetARESCZData(mErr);
           except
             //polknutí chyby ARES
           end;
          WaitWin.ChangeText(IntToStr(i + 1) + ' / ' + IntToStr(mCount));
          WaitWin.StepIt;
        end;
      end
      else begin
        NxShowSimpleMessage('Chyba při načítání XML souboru.', nil);
      end;
    end;
  finally
    if mProgressStarted then
      WaitWin.Stop;
    if mBO <> nil then
      mBO.Free;
    mOpenDlg.Free;
  end;
end;

begin
end.
