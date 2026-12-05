{
procedure InitSite_Hook(mSiteForm: TSiteForm);
  var
    mButton: TAction;
  begin
    mButton:= mSiteForm.GetNewAction;
    mButton.Name:= 'AMBG_CALCULATE_STORE_1000000101_QUANTITY';
    mButton.Caption:= 'Přepočítat sklad 001';
    mButton.ShowControl:= True;
    mButton.Category:= 'tabList';
    mButton.OnExecute:= @ButtonClick;
  end;

procedure ButtonClick(mButton: TAction);
  var
    mSiteForm: TSiteForm;
    mObjectSpace: TNxCustomObjectSpace;
    mSqlQuery: String;
    mSqlResult: TStringList;
    i: Integer;
    mStoreSubCard_BO: TNxCustomBusinessObject;
    mStoreCard_BO: TNxCustomBusinessObject;
  begin
    if mButton is TComponent then
      begin
        mSiteForm:= TComponent(mButton).Site;
        mObjectSpace:= mSiteForm.BaseObjectSpace;
        mSqlQuery:= 'SELECT ID FROM StoreSubCards WHERE (Store_Id = ''1000000101'') AND (Quantity > 0)';
        mSqlResult:= TStringList.Create();
        mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);
        for i:= 0 to mSqlResult.Count() - 1 do
          begin
            OutputDebugString('Zpracovavam zaznam ' + IntToStr(i + 1) + ' z ' + IntToStr(mSqlResult.Count));
            mStoreSubCard_BO:= mObjectSpace.CreateObject(Class_StoreSubCard);
            mStoreSubCard_BO.Load(mSqlResult[i], nil);
            mStoreCard_BO:= mObjectSpace.CreateObject(Class_StoreCard);
            mStoreCard_BO.Load(mStoreSubCard_BO.GetFieldValueAsString('StoreCard_ID'), nil);
            mStoreCard_BO.SetFieldValueAsFloat('X_Store_1000000101_Quantity', mStoreSubCard_BO.GetFieldValueAsFloat('Quantity'));
            mStoreCard_BO.Save();
          end;
      end;
  end;
}

uses 'StandardUnits.U_Form';

const
  cPriceFilterPriceList_ID = '1000000101';
  cPriceFilterPriceDefinition_ID = '1000000101';

function CreatePriceFilterCombo(AForm: TForm; APanel: TPanel;
  AOS: TNxCustomObjectSpace; ATop: Integer;
  AName, ACaption, ATableName, ADefaultID: String): TComboBox;
var
  mOptions: TMemoryDataset;
  mID: String;
begin
  Create_Label(AForm, APanel, 'lbl' + AName, ATop + 3, 12, 105, ACaption);

  Result := TComboBox.Create(AForm);
  Result.Parent := APanel;
  Result.Name := 'cb' + AName;
  Result.Style := csDropDownList;
  Result.Top := ATop;
  Result.Left := 122;
  Result.Width := 282;

  mOptions := TMemoryDataset.Create(nil);
  try
    AOS.SQLSelect2('select ID, Code, Name from ' + ATableName +
      ' where Hidden = ''N'' or ID = ' + QuotedStr(ADefaultID) +
      ' order by Code, Name, ID', mOptions);
    mOptions.First;
    while not mOptions.Eof do
    begin
      mID := Trim(mOptions.FieldByName('ID').AsString);
      Result.Items.Add(Trim(mOptions.FieldByName('Code').AsString) +
        ' - ' + Trim(mOptions.FieldByName('Name').AsString));
      Result.Values.Add(mID);
      mOptions.Next;
    end;
    Result.ItemIndex := Result.Values.IndexOf(ADefaultID);
  finally
    mOptions.Free;
  end;
end;

procedure FilterByCurrentPriceExecute(Sender: TBasicAction);
var
  mSite: TSiteForm;
  mParent, mForm: TForm;
  mPanel: TPanel;
  mPriceListCombo, mPriceDefinitionCombo: TComboBox;
  mPriceListID, mPriceDefinitionID: String;
  mPriceFromEdit, mPriceToEdit: TNumEdit;
  mPriceFrom, mPriceTo: Extended;
  mSQL: String;
begin
  mSite := Sender.Site;
  mParent := mSite.GetSiteAppForm;
  mForm := FormOKCancel(mParent, mPanel, 'Filtrovat podle ceny', 420, 185);
  try
    mPriceListCombo := CreatePriceFilterCombo(mForm, mPanel, mSite.BaseObjectSpace,
      12, 'PriceList', 'Cen?k', 'PriceLists', cPriceFilterPriceList_ID);
    mPriceDefinitionCombo := CreatePriceFilterCombo(mForm, mPanel, mSite.BaseObjectSpace,
      44, 'PriceDefinition', 'Definice ceny', 'PriceDefinitions', cPriceFilterPriceDefinition_ID);
    mPriceFromEdit := Create_NumEdit(mForm, mPanel, 'edPriceFrom', 76, 12, 160, 'Cena od', 105);
    mPriceToEdit := Create_NumEdit(mForm, mPanel, 'edPriceTo', 108, 12, 160, 'Cena do', 105);
    mPriceFromEdit.DecimalPlaces := 5;
    mPriceToEdit.DecimalPlaces := 5;
    mPriceFromEdit.Text := '';
    mPriceToEdit.Text := '';

    repeat
      if mForm.ShowModal(mParent) <> mrOk then
        Exit;

      if (mPriceListCombo.ItemIndex < 0) or (mPriceDefinitionCombo.ItemIndex < 0) then
        ShowMessage('Vyberte cen?k a definici ceny.')
      else if NxIsBlankEx(mPriceFromEdit.Text) or NxIsBlankEx(mPriceToEdit.Text) then
        ShowMessage('Vyplňte cenu od i cenu do.')
      else
      begin
        mPriceFrom := mPriceFromEdit.Value;
        mPriceTo := mPriceToEdit.Value;
        if mPriceFrom <= mPriceTo then
          Break;

        ShowMessage('Cena od musí být menší nebo rovna ceně do.');
      end;
    until False;

    mPriceListID := mPriceListCombo.Values[mPriceListCombo.ItemIndex];
    mPriceDefinitionID := mPriceDefinitionCombo.Values[mPriceDefinitionCombo.ItemIndex];
  finally
    mForm.Free;
  end;

  // Nejprve se vybere posledni ucinna polozka karty, pak se porovna jeji cena.
  mSQL :=
    '(select top (1) case when SP.DeletedFromPriceList = ''N'' then PR.Amount end ' +
    'from StorePrices SP ' +
    'left join PriceListValidities V on V.ID = SP.PriceListValidity_ID and V.Parent_ID = SP.PriceList_ID ' +
    'left join StorePrices2 PR on PR.Parent_ID = SP.ID ' +
    'and PR.Price_ID = ' + QuotedStr(mPriceDefinitionID) + ' and PR.QUnit = A.MainUnitCode ' +
    'where SP.StoreCard_ID = A.ID and SP.PriceList_ID = ' + QuotedStr(mPriceListID) + ' ' +
    'and (SP.PriceListValidity_ID is null or SP.PriceListValidity_ID = ''0000000000'' ' +
    'or V.ValidFromDate$Date <= datediff(day, convert(date, ''18991230'', 112), getdate())) ' +
    'order by V.ValidFromDate$Date desc, SP.ID desc) between ' +
    NxFloatToIBStr(mPriceFrom) + ' and ' + NxFloatToIBStr(mPriceTo);

  mSite.ExecuteCommand('FilterByUserDynSQLCondition;' + mSQL);
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name := 'AMBG_FILTER_STORE_CARDS_BY_CURRENT_PRICE';
  mAction.Caption := '# Filtrovat podle ceny #';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList';
  mAction.OnExecute := @FilterByCurrentPriceExecute;
end;

begin
end.