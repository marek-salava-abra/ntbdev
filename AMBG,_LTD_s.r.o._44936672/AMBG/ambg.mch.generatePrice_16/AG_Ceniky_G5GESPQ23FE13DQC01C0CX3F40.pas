{
Vyvolává se po provedení metody Show na dané agendě. Tato událost se volá i při přepínání agend.
}
procedure FormShow_Hook(Self: TSiteForm);
begin

end;

procedure InitSite_Hook(mSiteForm: TSiteForm);
  var
    mAction: TAction;
  begin
    if(NxGetActualUserID(mSiteForm.BaseObjectSpace) = '2UL0000101') then
      begin
        mAction:= mSiteForm.GetNewAction;
        mAction.Name:= 'Mch_Generate_Price_Button';
        mAction.Caption:= 'Vygenerovat ceny';
        mAction.ShowControl:= True;
        mAction.ShowMenuItem:= True;
        mAction.Category:= 'tabList';
        mAction.onExecute:= @Mch_Generate_Price_Button_Click;
      end;
  end;
{
// opravny script platnosti ceniku
procedure Mch_Generate_Price_Button_Click(mAction: TAction);
  var
    mSiteForm: TSiteForm;
    mObjectSpace: TNxCustomObjectSpace;
    mStoreCard_ID: String;
    mSql_00_Result: TStringList;
    mSql_00: String;
    mSql_01_Result: TStringList;
    mSql_01: String;
    mSql_02_Result: TStringList;
    mSql_02: String;
    mSql_03_Result: TStringList;
    mSql_03: String;
    mSql_04_Result: TStringList;
    mSql_04: String;
    mSql_05_Result: TStringList;
    mSql_05: String;
    mStorePrice_ID: String;
    mStorePriceRow_ID: String;
    mStoreCardPriceString: String;
    mStorePriceRow_BO: TNxCustomBusinessObject;
    mStorePrice_BO: TNxCustomBusinessObject;
    i: Integer;
  begin

    mSiteForm:= TComponent(mAction).Site;
    mObjectSpace:= mSiteForm.BaseObjectSpace;

    // hledam spatne skladove karty
    mSql_00:= 'SELECT SP.StoreCard_ID ' +
              'FROM StorePrices2 SP2 ' +
              'LEFT JOIN StorePrices SP ON (SP2.Parent_ID = SP.ID) ' +
              'LEFT JOIN StorePrices2 SP2_B ON (SP2_B.Parent_ID = SP.ID) AND (SP2_B.Price_ID = ' + QuotedStr('1000000101') + ') ' +
              'WHERE (SP2.Price_ID = ' + QuotedStr('1A10000101') + ') ' +
              '      AND ' +
              '      (SP.PriceListValidity_ID = ' + QuotedStr('1U70000101') + ') ' +
              '      AND ' +
              '      (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') ' +
              '      AND ' +
              '      (SP2_B.ID IS NULL) ';

    mSql_00_Result:= TStringList.Create();
    mObjectSpace.SQLSelect(mSql_00, mSql_00_Result);
    if(mSql_00_Result.Count > 0) then
      begin
        for i:= 0 to mSql_00_Result.Count() - 1 do
          begin
            mStoreCard_ID:= mSql_00_Result[i];
            OutputDebugString(IntToStr(i + 1) + '/' +  IntToStr(mSql_00_Result.Count()) + ' skladova karta: ' + mStoreCard_ID);

            // zjistuju ze skladova karta ma spatnou validitu
            mSql_01:= 'SELECT SP.ID FROM StorePrices SP ' +
                      'LEFT JOIN StorePrices2 SP2 ON (SP2.Parent_ID = SP.ID) ' +
                      'WHERE (SP.StoreCard_ID = ' + QuotedStr(mStoreCard_ID) + ') AND (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') AND (SP.PriceListValidity_ID = ' + QuotedStr('1U70000101') + ') AND (SP2.Price_ID = ' + QuotedStr('1000000101') + ')';
            mSql_01_Result:= TStringList.Create();
            mObjectSpace.SQLSelect(mSql_01, mSql_01_Result);
            if(mSql_01_Result.Count = 0) then
              begin
                // tato skladova karta ma chybu, tak hledam posledni platny cenik
                mSql_02:= 'SELECT TOP 1 SP.ID ' +
                          'FROM StorePrices SP ' +
                          'LEFT JOIN StorePrices2 SP2 ON (SP2.Parent_ID = SP.ID) ' +
                          'LEFT JOIN PriceListValidities PLV ON (SP.PriceListValidity_ID = PLV.ID) ' +
                          'WHERE (SP.StoreCard_ID = ' + QuotedStr(mStoreCard_ID) + ') ' +
                          '      AND ' +
                          '      (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') ' +
                          '      AND ' +
                          '      (SP2.Price_ID = ' + QuotedStr('1000000101') + ') ' +
                          'ORDER BY PLV.ValidFromDate$DATE DESC';
                mSql_02_Result:= TStringList.Create();
                mObjectSpace.SQLSelect(mSql_02, mSql_02_Result);
                if(mSql_02_Result.Count = 1) then
                  begin
                    mStorePrice_ID:= mSql_02_Result[0];

                    // zjistuji novou cenu co mam ulozit
                    mSql_03:= 'SELECT SP2.Amount FROM StorePrices SP ' +
                              'LEFT JOIN StorePrices2 SP2 ON (SP2.Parent_ID = SP.ID) ' +
                              'WHERE (SP.StoreCard_ID = ' + QuotedStr(mStoreCard_ID) + ') AND (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') AND (SP.PriceListValidity_ID = ' + QuotedStr('1U70000101') + ') AND (SP2.Price_ID = ' + QuotedStr('1A10000101') + ')';
                    mSql_03_Result:= TStringList.Create();
                    mObjectSpace.SQLSelect(mSql_03, mSql_03_Result);
                    mStoreCardPriceString:= mSql_03_Result[0];

                    // nastavuji novou defunici
                    mStorePriceRow_BO:= mObjectSpace.CreateObject(Class_StorePriceRow);
                    mStorePriceRow_BO.New();
                    mStorePriceRow_BO.Prefill();
                    mStorePriceRow_BO.SetFieldValueAsString('Parent_ID', mStorePrice_ID);
                    mStorePriceRow_BO.SetFieldValueAsString('Price_ID', '1A10000101');
                    mStorePriceRow_BO.SetFieldValueAsString('QUnit', 'ks');
                    mStorePriceRow_BO.SetFieldValueAsInteger('UnitRate', 1);
                    mStorePriceRow_BO.SetFieldValueAsFloat('Amount', StrToFloat(mStoreCardPriceString));
                    mStorePriceRow_BO.Save();

                    // zjistuji puvodni ID ceniku
                    mSql_04:= 'SELECT SP.ID FROM StorePrices SP ' +
                              'LEFT JOIN StorePrices2 SP2 ON (SP2.Parent_ID = SP.ID) ' +
                              'WHERE (SP.StoreCard_ID = ' + QuotedStr(mStoreCard_ID) + ') AND (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') AND (SP.PriceListValidity_ID = ' + QuotedStr('1U70000101') + ') AND (SP2.Price_ID = ' + QuotedStr('1A10000101') + ')';
                    mSql_04_Result:= TStringList.Create();
                    mObjectSpace.SQLSelect(mSql_04, mSql_04_Result);
                    mStorePrice_ID:= mSql_04_Result[0];

                    // mazu nove vytvorenou cenu
                    mSql_05:= 'SELECT SP2.ID FROM StorePrices SP ' +
                              'LEFT JOIN StorePrices2 SP2 ON (SP2.Parent_ID = SP.ID) ' +
                              'WHERE (SP.StoreCard_ID = ' + QuotedStr(mStoreCard_ID) + ') AND (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') AND (SP.PriceListValidity_ID = ' + QuotedStr('1U70000101') + ') AND (SP2.Price_ID = ' + QuotedStr('1A10000101') + ')';
                    mSql_05_Result:= TStringList.Create();
                    mObjectSpace.SQLSelect(mSql_05, mSql_05_Result);
                    mStorePriceRow_ID:= mSql_05_Result[0];
                    mStorePriceRow_BO:= mObjectSpace.CreateObject(Class_StorePriceRow);
                    mStorePriceRow_BO.Load(mStorePriceRow_ID, nil);
                    mStorePriceRow_BO.MarkForDelete();
                    mStorePriceRow_BO.Save();

                    // mazu nove vytvorenou platnost ceniku
                    mStorePrice_BO:= mObjectSpace.CreateObject(Class_StorePrice);
                    mStorePrice_BO.Load(mStorePrice_ID, nil);
                    mStorePrice_BO.MarkForDelete();
                    mStorePrice_BO.Save();

                  end;

              end;
          end;
      end;
  end;
}
{
// tento scripr nahraje uplne prvni hlavni cenu definice 1 do definice 16, ale spatne do ceniku s platnosti 24.11.2021, toto pak opravuje druhy script
procedure Mch_Generate_Price_Button_Click(mAction: TAction);
  var
    mSiteForm: TSiteForm;
    mObjectSpace: TNxCustomObjectSpace;
    mStoreCardStart: String;
    i,j: Integer;
    mSql_01_Result: TStringList;
    mSql_01: String;
    mSql_02_Result: TStringList;
    mSql_02: String;
    mSql_03_Result: TStringList;
    mSql_03: String;
    mSql_04_Result: TStringList;
    mSql_04: String;
    mStoreCardPriceString: String;
    mStorePrice_ID: String;
    mStorePrice_BO: TNxCustomBusinessObject;
    mStorePriceRow_BO: TNxCustomBusinessObject;
    mOpakovat: String;
  begin

    mSiteForm:= TComponent(mAction).Site;
    mObjectSpace:= mSiteForm.BaseObjectSpace;
    mStoreCardStart:= InputBox('Dotaz', 'Cim zacit', '0000000000');
    mOpakovat:= 'A';
    i:= 1;
    while mOpakovat = 'A' do
      begin

        for j:= 0 to 10000 do
          begin
            mSql_01:= 'SELECT TOP 1 SC.ID FROM StoreCards SC WHERE (SC.ID > ' + QuotedStr(mStoreCardStart) + ') AND (SC.HIDDEN = ' + QuotedStr('N') + ') ORDER BY SC.ID';
            mSql_01_Result:= TStringList.Create();
            mObjectSpace.SQLSelect(mSql_01, mSql_01_Result);
            if(mSql_01_Result.Count = 1) then
              begin
                mStoreCardStart:= mSql_01_Result[0];
                mSql_02:= 'SELECT TOP 1 SP2.Amount ' +
                          'FROM StorePrices2 SP2 ' +
                          'LEFT JOIN StorePrices SP ON SP2.Parent_ID = SP.ID ' +
                          'LEFT JOIN PriceListValidities PLV ON SP.PriceListValidity_ID = PLV.ID ' +
                          'WHERE (SP.StoreCard_ID = ' + QuotedStr(mStoreCardStart) + ') ' +
                          '      AND ' +
                          '      (SP.PriceList_ID = ' + QuotedStr('1000000101') + ') ' +
                          '      AND ' +
                          '      (SP2.Price_ID = ' + QuotedStr('1000000101') + ') ' +
                          '      AND ' +
                          '      (PLV.ValidFromDate$DATE IS NOT NULL) ' +
                          'ORDER BY PLV.ValidFromDate$DATE';
                mSql_02_Result:= TStringList.Create();
                mObjectSpace.SQLSelect(mSql_02, mSql_02_Result);
                if(mSql_02_Result.Count = 1) then
                  begin
                    mStoreCardPriceString:= mSql_02_Result[0];

                    // kontrola StorePrice
                    mSql_03:= 'SELECT ID FROM StorePrices WHERE StoreCard_ID = ' + QuotedStr(mStoreCardStart) + ' AND PriceList_ID = ' + QuotedStr('1000000101') + ' AND PriceListValidity_ID = ' + QuotedStr('1U70000101');
                    mSql_03_Result:= TStringList.Create();
                    mObjectSpace.SQLSelect(mSql_03, mSql_03_Result);
                    // kdyz neni tak tvorim novy
                    if(mSql_03_Result.Count = 1) then
                      begin
                        mStorePrice_ID:= mSql_03_Result[0];
                        mStorePrice_BO:= mObjectSpace.CreateObject(Class_StorePrice);
                        mStorePrice_BO.Load(mStorePrice_ID, nil);
                      end
                    else
                      begin
                        mStorePrice_BO:= mObjectSpace.CreateObject(Class_StorePrice);
                        mStorePrice_BO.New();
                        mStorePrice_BO.Prefill();
                        mStorePrice_BO.SetFieldValueAsString('StoreCard_ID', mStoreCardStart);
                        mStorePrice_BO.SetFieldValueAsString('PriceList_ID', '1000000101');
                        mStorePrice_BO.SetFieldValueAsString('PriceListValidity_ID', '1U70000101');
                        mStorePrice_BO.Save();
                        mStorePrice_ID:= mStorePrice_BO.OID;
                      end;

                    // kontrola StorePriceRow
                    mSql_04:= 'SELECT ID FROM StorePrices2 WHERE Parent_ID = ' + QuotedStr(mStorePrice_ID) + ' AND Price_ID = ' + QuotedStr('1A10000101');
                    mSql_04_Result:= TStringList.Create();
                    mObjectSpace.SQLSelect(mSql_04, mSql_04_Result);
                    // kdyz neni tak tvorim novy
                    if(mSql_04_Result.Count = 0) then
                      begin
                        mStorePriceRow_BO:= mObjectSpace.CreateObject(Class_StorePriceRow);
                        mStorePriceRow_BO.New();
                        mStorePriceRow_BO.Prefill();
                        mStorePriceRow_BO.SetFieldValueAsString('Parent_ID', mStorePrice_ID);
                        mStorePriceRow_BO.SetFieldValueAsString('Price_ID', '1A10000101');
                        mStorePriceRow_BO.SetFieldValueAsString('QUnit', 'ks');
                        mStorePriceRow_BO.SetFieldValueAsInteger('UnitRate', 1);
                        mStorePriceRow_BO.SetFieldValueAsFloat('Amount', StrToFloat(mStoreCardPriceString));
                        mStorePriceRow_BO.Save();
                        OutputDebugString(IntToStr(i) + '. ' + mStoreCardStart + ' ' + mStoreCardPriceString + ' ' + mStorePrice_ID + ' tvorim cenu');
                      end
                    else
                      begin
                        OutputDebugString(IntToStr(i) + '. ' + mStoreCardStart + ' ' + mStoreCardPriceString + ' ' + mStorePrice_ID + ' cena jiz existuje tak netvorim');
                      end;
                  end;
              end;
            j:= j + 1;
            i:= i + 1;
          end;
        mOpakovat:= InputBox('Opakovat','Opakovat','A');
      end;

  end;
}
begin
end.