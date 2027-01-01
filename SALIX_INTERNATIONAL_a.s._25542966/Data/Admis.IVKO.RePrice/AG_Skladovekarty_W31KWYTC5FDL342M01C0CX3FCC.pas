const
  MainPriceList_ID = '1000000101';
  PriceDefinition_ID = '5100000101';
  
procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMAction: TNxMultiAction;
begin
  //if NxGetActualUserID(Self.BaseObjectSpace) in ['1000000101', 'SUPER00000'] then begin
    mMAction := Self.GetNewMultiAction;
    mMAction.ShowControl := True;
    mMAction.ShowMenuItem := True;
    mMAction.Hint := 'Přecenit dle sortimentních skupin';
    mMAction.Caption := 'Přecenit dle sortimentních skupin';
    //mMAction.Items.Add('Run BOD');
    //mMAction.Items.Add('Add test data');
    //mMAction.Items.Add('Check Printers');
    mMAction.Category := 'tabList';
    mMAction.OnExecuteItem := @RunApp;
  //end;
end;

procedure RunApp(Sender: TObject; Index: Integer);
var
  mSite: TSiteForm;
  OS: TNxCustomObjectSpace;
  Success: Boolean;
  LogInfoStr, PrinterStatus: String;
  slFind, mIDs: TStringList;
  I: Integer;
  bo, boSP, boSP2: TNxCustomBusinessObject;
  marzeS, LastPrice, vyslednacena: Real;
  Price_ID, StorePrice_ID: String;
begin
  if Sender is TComponent then begin
    mSite := NxFindSiteForm(TComponent(Sender));
    if Assigned(mSite) then begin
      if mSite is TBusRollSiteForm then begin
        if MessageDlg('Opravdu chcete přecenit zvolené skladové karty dle sortimentních skupin?', mtConfirmation, mbOKCancel, 0) <> mrOk then exit;

        OS := TBusRollSiteForm(mSite).BaseObjectSpace;
        mIDs := TStringList.Create;
        TBusRollSiteForm(mSite).FillListWithSelectedRows(mIDs);
        if mIDs.Count > 0 then begin
          for I := 0 to mIDs.Count - 1 do begin
            bo := OS.CreateObject(Class_StoreCard);
            bo.Load(mIDs[I], nil);
            
            if OKID(bo.GetFieldValueAsString('StoreAssortmentGroup_ID')) then begin
            
              marzeS := bo.GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_MarzeS');
              LastPrice := FindLastPrice(bo);
              vyslednacena := LastPrice * (marzeS/100);

              StorePrice_ID := IsInPriceList(bo);
              if OKID(StorePrice_ID) then begin
                Price_ID := FindPrice(bo);
                if OKID(Price_ID) then begin
                  boSP2 := OS.CreateObject(Class_StorePriceRow);
                  boSP2.Load(Price_ID, nil);

                  boSP2.SetFieldValueAsFloat('Amount', vyslednacena);
                  boSP2.Save;
                end else begin
                  SetStoreCardIDtoStorePrice(OS, MainPriceList_ID, bo.OID, StorePrice_ID, vyslednacena);
                end;
              end else begin
                SetStoreCardIDtoStorePrice(OS, MainPriceList_ID, bo.OID, StorePrice_ID, vyslednacena);
              end;
              
            end;
          end;
        end;
        ShowMessage('Hotovo');
      end;
    end;
  end;
end;

function SetStoreCardIDtoStorePrice(OS: TNxCustomObjectSpace;PriceList_ID, StoreCard_ID, StorePrice_ID: String; cena: Real):Boolean;
var
  osMain: TNxCustomObjectSpace;
  boStorePrice: TNxCustomBusinessObject;
  mRowPrice: TNxCustomBusinessMonikerCollection;
  boStorePriceRow: TNxCustomBusinessObject;
  i, j: integer;
  StoreCard_ID_bez_tecky: String;
begin
  try
    StoreCard_ID_bez_tecky := Copy(StoreCard_ID, 1, 10);
    boStorePrice := OS.CreateObject('GDYLVQXQ3FE13DQC01C0CX3F40');
    if OKID(StorePrice_ID) then boStorePrice.Load(StorePrice_ID, nil) else begin
      boStorePrice.New;
      boStorePrice.Prefill;
      boStorePrice.SetFieldValueAsString('PriceList_ID', PriceList_ID);
      boStorePrice.SetFieldValueAsString('StoreCard_ID', StoreCard_ID);
    end;
    
    mRowPrice := boStorePrice.GetLoadedCollectionMonikerForFieldCode(boStorePrice.GetFieldCode('PriceRows'));
    boStorePriceRow := mRowPrice.AddNewObject;
    boStorePriceRow.SetFieldValueAsString('QUnit', 'ks');
    boStorePriceRow.SetFieldValueAsFloat('UnitRate', 1);
    boStorePriceRow.SetFieldValueAsFloat('Amount', cena);
    boStorePriceRow.SetFieldValueAsString('Price_ID', PriceDefinition_ID);
    boStorePrice.Save;
    
    Result := True;
  except
    Result := False;
  end;
end;

function IsInPriceList(bo: TNxCustomBusinessObject): String;
var
  slFind: TStringList;
begin
  try
    slFind := TStringList.Create;
    bo.ObjectSpace.SQLSelect('SELECT sp.ID FROM StorePrices sp'
                          + ' WHERE sp.StoreCard_ID=' + QuotedStr(bo.OID) + ' AND sp.PriceList_ID=' + QuotedStr(MainPriceList_ID), slFind);
    if slFind.Count > 0 then Result := slFind[0] else Result := '';
  finally
    slFind.Free;
  end;
end;

function FindPrice(bo: TNxCustomBusinessObject): String;
var
  slFind: TStringList;
begin
  try
    slFind := TStringList.Create;
    bo.ObjectSpace.SQLSelect('SELECT sp2.ID FROM StorePrices sp, StorePrices2 sp2, PriceDefinitions pd'
                          //+ ' WHERE sp.ID=sp2.Parent_ID AND pd.ID=sp2.Price_ID AND sp.StoreCard_ID=' + QuotedStr(bo.OID) + ' AND pd.Code=''1'' AND sp.PriceList_ID=''1M30000101''', slFind);
                          + ' WHERE sp.ID=sp2.Parent_ID AND pd.ID=sp2.Price_ID AND sp.StoreCard_ID=' + QuotedStr(bo.OID) + ' AND pd.ID=' + QuotedStr(PriceDefinition_ID) + ' AND sp.PriceList_ID=' + QuotedStr(MainPriceList_ID), slFind);
    if slFind.Count > 0 then Result := slFind[0] else Result := '';
  finally
    slFind.Free;
  end;
end;

function FindLastPrice(bo: TNxCustomBusinessObject): Real;
var
  slFind: TStringList;
begin
  try
    slFind := TStringList.Create;
    bo.ObjectSpace.SQLSelect('SELECT (ssc.PurchasePrice + ssc.AdditionalPurchasePrice)*PurchaseCurrRate FROM StoreSubCards ssc, Stores s'
                          + ' WHERE ssc.Store_ID=s.ID AND ssc.StoreCard_ID=' + QuotedStr(bo.OID) + ' AND s.Code in (''Z1'', ''M1'', ''V1'')'
                          //+ ' WHERE ssc.Store_ID=s.ID AND ssc.StoreCard_ID=' + QuotedStr(bo.OID) + ' AND s.Code in (''01'')'
                          + ' Order by PurchaseDate$DATE Desc', slFind);
    if slFind.Count > 0 then Result := StrToFloat(slFind[0]) else Result := 0;
  finally
    slFind.Free;
  end;
end;

function OKID(ID: String): Boolean;
begin
  if(ID <> '') AND (ID <> '__________') AND (ID <> '0000000000') then Result := True else Result := False;
end;


begin
end.