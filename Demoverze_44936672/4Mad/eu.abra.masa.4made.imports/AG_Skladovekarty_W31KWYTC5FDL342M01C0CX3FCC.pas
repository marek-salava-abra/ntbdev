uses '.fce';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XML';
  mAction.Hint := 'XML';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportXMLStoreCards;
end;

procedure ImportXMLStoreCards(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS:TNxCustomObjectSpace;
  mXML, currNode, EntryNode, tmpNode: Variant;
  AttachNodes, AttachNode: Variant;
  mAttachName, mBase64, mAttachID: string;
  mOpenDlg: TOpenDialog;
  mCount, i, j: integer;
  mStoreCardCode, mStoreCardName:string;
  mFlexiID, mPoznam, mPopis, mUnitCode, mStoreCard_ID, mTyp, mStoreCardCategory_ID, mPrice_ID:string;
  mBO, mUnitBO, mStoreCardEIDBO, mStorePriceBO, mStorePriceRowBO:TNxCustomBusinessObject;
  mStoreUnits, mStoreCardEIDS, mPriceRows:TNxCustomBusinessMonikerCollection;
  mPrice:Extended;
begin
  mSite := TComponent(Sender).Site;
  mOS:=msite.BaseObjectSpace;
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
        EntryNode := mXML.documentElement.selectNodes('cenik');

        if not VarIsNull(EntryNode) then
          mCount := min(100000000, EntryNode.Length)
        else
          mCount := 0;
        mBO:=mOS.CreateObject(Class_StoreCard);
        try
        WaitWin.StartProgress('Čekejte, prosím ...', '', mCount);
        for i := 0 to mCount - 1 do begin
          currNode := EntryNode.Item(i);
          mFlexiID:='';
          mStoreCardCode:='';
          mStoreCardName:='';
          mPrice:=0;
          mPoznam:='';
          mPopis:='';
          mUnitCode:='';
          mTyp:='';
          try mPrice := NxIBStrToFloat(currNode.selectSingleNode('cenaZaklBezDph').text); except end;
          try mFlexiID := currNode.selectSingleNode('id').text; except end;
          try mStoreCardCode := currNode.selectSingleNode('kod').text; except end;
          try mStoreCardName := currNode.selectSingleNode('nazev').text; except end;
          try mPopis := currNode.selectSingleNode('popis').text; except end;
          try mPoznam := currNode.selectSingleNode('poznam').text; except end;
          try
            mUnitCode := currNode.selectSingleNode('mj1').text;
            if Pos(':', mUnitCode) > 0 then
              mUnitCode := Copy(mUnitCode, Pos(':', mUnitCode) + 1, Length(mUnitCode));
          except
            mUnitCode := '';
          end;
          try
            mTyp := currNode.selectSingleNode('skupZboz').text;
            if Pos(':', mTyp) > 0 then
              mTyp := Copy(mTyp, Pos(':', mTyp) + 1, Length(mTyp));
          except
            mTyp := '';
          end;
          mUnitCode:=LowerCase(mUnitCode);
          mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select SC.id from StoreCards SC join StoreCardeids SCids on sc.id=SCids.parent_id where sc.hidden=''N'' and SCids.ExternalID='+QuotedStr(mFlexiID),'');
          mStoreCardCategory_ID:='1000000101';
          case mTyp of
           'ZBOŽÍ': mStoreCardCategory_ID:='1000000101';
           'ZBOŽÍ_ESHOP': mStoreCardCategory_ID:='1000000101';
           'MATERIÁL': mStoreCardCategory_ID:='2000000101';
           'VÝROBEK': mStoreCardCategory_ID:='4000000101';
           'SLUŽBY': mStoreCardCategory_ID:='3000000101';
          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
            mBO.New;
            mBO.Prefill;
            mBO.SetFieldValueAsString('Code', mStoreCardCode);
            mBO.SetFieldValueAsString('Name', AnsiLeftStr(mStoreCardName,100));
            mBO.SetFieldValueAsString('Specification', AnsiLeftStr(mPopis,30));
            mBO.SetFieldValueAsString('Note', mPoznam+NxCrlf+'Název: '+mStoreCardName+NxCrlf+'Popis: '+mPopis);
            mBO.SetFieldValueAsString('StoreCardCategory_ID',mStoreCardCategory_ID);
            mBO.SetFieldValueAsString('VATRate_ID','02100X0000');
            if not(NxIsBlank(mUnitCode)) then begin
              mStoreUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
              mUnitBO:=mStoreUnits.BusinessObject[0];
              mUnitBO.SetFieldValueAsString('Code', mUnitCode);
              mBO.SetFieldValueAsString('MainUnitCode', mUnitCode);
            end;
            mStoreCardEIDS:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ExternalIDs'));
            mStoreCardEIDBO:=mStoreCardEIDS.AddNewObject;
            mStoreCardEIDBO.Prefill;
            mStoreCardEIDBO.SetFieldValueAsString('ExternalID', mFlexiID);
            mBO.save;
            mStoreCard_ID:=mBO.OID;
          end;
          if not(mPrice=0) then begin
            mPrice_ID:=mOS.SQLSelectFirstAsString('Select id from storeprices where pricelist_id=''1000000101'' and storeCard_ID='+QuotedStr(mStoreCard_ID),'');
            if NxIsEmptyOID(mPrice_ID) then begin
              mStorePriceBO:=mOS.CreateObject(Class_StorePrice);
              mStorePriceBO.new;
              mStorePriceBO.prefill;
              mStorePriceBO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
              mStorePriceBO.SetFieldValueAsString('PriceList_ID', '1000000101');
              mPriceRows:=mStorePriceBO.GetLoadedCollectionMonikerForFieldCode(mStorePriceBO.GetFieldCode('PriceRows'));
              mStorePriceRowBO:=mPriceRows.AddNewObject;
              mStorePriceRowBO.SetFieldValueAsString('Price_ID', '1000000101');
              mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice);
              mStorePriceRowBO.SetFieldValueAsString('QUnit', mStorePriceBO.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
              mStorePriceBO.save;
              mStorePriceBO.free;
            end;
          end;
          WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mCount));
          WaitWin.StepIt;
        end;
        WaitWin.Stop;
       finally
         mBO.Free
       end;
      end;
    end;
  finally

  end;
end;

begin
end.