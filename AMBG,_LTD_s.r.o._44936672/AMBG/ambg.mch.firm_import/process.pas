uses 'ambg.mch.firm_import.progress';

procedure AMBG_MCH_Firm_Import_Proces(mFileName: String; mObjectSpace: TNxCustomObjectSpace; mSiteForm:TSiteForm);
  var
    mXML:TNxScriptingXMLWrapper;
    i: Integer;
    j: Integer;
    row: String;
    mICO: String;
    mDIC: String;
    mFirm_BO: TNxCustomBusinessObject;
    mFirmOffice_BO_List: TNxCustomBusinessMonikerCollection;
    mFirmOffice_BO: TNxCustomBusinessObject;
  begin
    OutputDebugString('Importuje soubor: ' + mFileName);
    mXML:= TNxScriptingXMLWrapper.Create();
    mXML.loadFromFile(mFilename);
    if(mXML.getElementsCountInArray('firm') = 0) then
      begin
        NxShowSimpleMessage('XML soubor neobsahuje firm elementy', mSiteForm);
        exit;
      end;

    ProgressInit(mSiteForm, 'Import firem...', mXML.getElementsCountInArray('Firm'));

    OutputDebugString('Pocet nalezenych firem: ' + IntToStr(mXML.getElementsCountInArray('firm')));

    for i:= 0 to mXML.getElementsCountInArray('firm') - 1 do
      begin

        OutputDebugString('zpracovavam radek cislo: ' + IntToStr(i + 1));

        row:= IntToStr(i);

        mICO:= mXML.getElementAsString('Firm[' + row + '].OrgIdentNumber');
        mDIC:= mXML.getElementAsString('Firm[' + row + '].VATIdentNumber');
        OutputDebugString(' ICO: ' + mICO);
        OutputDebugString(' DIC: ' + mDIC);

        if(FirmExists(mObjectSpace, mICO, mDIC) = False) then
          begin
            OutputDebugString(' firma neexistuje, tak tvorim');
            mFirm_BO:= mObjectSpace.CreateObject(Class_Firm);
            mFirm_BO.New();
            mFirm_BO.Prefill();

            mFirm_BO.SetFieldValueAsString('Code', mXML.getElementAsString('Firm[' + row + '].code'));
            mFirm_BO.SetFieldValueAsString('Name', mXML.getElementAsString('Firm[' + row + '].Name'));
            mFirm_BO.SetFieldValueAsString('OrgIdentNumber', mXML.getElementAsString('Firm[' + row + '].OrgIdentNumber'));
            mFirm_BO.SetFieldValueAsString('VATIdentNumber', mXML.getElementAsString('Firm[' + row + '].VATIdentNumber'));
            mFirm_BO.SetFieldValueAsString('EORIIdentNumber', mXML.getElementAsString('Firm[' + row + '].EORIIdentNumber'));
            mFirm_BO.SetFieldValueAsString('TAXIdentNumber', mXML.getElementAsString('Firm[' + row + '].TAXIdentNumber'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.Street', mXML.getElementAsString('Firm[' + row + '].Street'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.City', mXML.getElementAsString('Firm[' + row + '].City'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.PostCode', mXML.getElementAsString('Firm[' + row + '].PostCode'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.Country', mXML.getElementAsString('Firm[' + row + '].Country'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode', mXML.getElementAsString('Firm[' + row + '].CountryCode'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1', mXML.getElementAsString('Firm[' + row + '].PhoneNumber1'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber2', mXML.getElementAsString('Firm[' + row + '].PhoneNumber2'));
            mFirm_BO.SetFieldValueAsString('ResidenceAddress_ID.email', mXML.getElementAsString('Firm[' + row + '].email'));
            mFirm_BO.SetFieldValueAsString('ElectronicAddress_ID.email', mXML.getElementAsString('Firm[' + row + '].ElectronicEmail'));
            mFirm_BO.SetFieldValueAsString('VatCountry_ID', mXML.getElementAsString('Firm[' + row + '].VatCountry_ID'));
            mFirm_BO.SetFieldValueAsString('Currency_ID', mXML.getElementAsString('Firm[' + row + '].Currency_ID'));
            mFirm_BO.SetFieldValueAsString('Note', mXML.getElementAsString('Firm[' + row + '].Note'));
            mFirm_BO.SetFieldValueAsString('U_Note', mXML.getElementAsString('Firm[' + row + '].NoteStores'));
            mFirm_BO.SetFieldValueAsString('Price_ID', GetPrice_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].StorePrice_ID')));
            mFirm_BO.SetFieldValueAsInteger('DueTerm', mXML.getElementAsInteger('Firm[' + row + '].dueterm'));
            if not(NxIsBlank(mXML.getElementAsString('Firm[' + row + '].X_zaveden'))) then mFirm_BO.SetFieldValueAsDateTime('X_zaveden', mXML.getElementAsDateTime('Firm[' + row + '].X_zaveden'));
            mFirm_BO.SetFieldValueAsInteger('X_katergorie', mXML.getElementAsInteger('Firm[' + row + '].X_katergorie'));
            mFirm_BO.SetFieldValueAsString('X_Dealer', GetOrCreateDealer(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_DealerCode'), mXML.getElementAsString('Firm[' + row + '].X_DealerName')));
            mFirm_BO.SetFieldValueAsString('X_Typ', GetOrCreateTyp(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_TypCode'), mXML.getElementAsString('Firm[' + row + '].X_TypName')));
            mFirm_BO.SetFieldValueAsString('X_Sklad', GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_skladCode')));
            mFirm_BO.SetFieldValueAsString('X_komis_sklad', GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_skladCode')));
            mFirm_BO.SetFieldValueAsString('X_komis_01',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_01Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_02',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_02Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_03',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_03Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_04',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_04Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_05',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_05Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_06',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_06Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_07',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_07Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_08',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_08Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_09',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_09Code')));
            mFirm_BO.SetFieldValueAsString('X_komis_10',GetStore_ID(mObjectSpace, mXML.getElementAsString('Firm[' + row + '].X_komis_10Code')));
            if(mXML.getElementAsString('Firm[' + row + '].U_komise') = 'Ano') then mFirm_BO.SetFieldValueAsBoolean('U_komise', true);
            mFirmOffice_BO_List:= mFirm_BO.GetloadedCollectionMonikerForFieldCode(mFirm_BO.GetFieldCode('FirmOffices'));
            for j:= 0 to mXML.getElementsCountInArray('Firm[' + row + '].FirmOffices.FirmOffice') - 1 do
              begin
                if (mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].Synchronize') = 'Ne') then
                  begin
                    mFirmOffice_BO:= mFirmOffice_BO_List.AddNewObject();
                    mFirmOffice_BO.SetFieldValueAsString('Name', mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].FirmOffice_Name'));
                    mFirmOffice_BO.SetFieldValueAsBoolean('SynchronizeAddress',false);
                    mFirmOffice_BO.SetFieldValueAsString('Address_ID.Street',mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].FirmOffice_Street'));
                    mFirmOffice_BO.SetFieldValueAsString('Address_ID.City',mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].FirmOffice_City'));
                    mFirmOffice_BO.SetFieldValueAsString('Address_ID.PostCode',mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].FirmOffice_PostCode'));
                    mFirmOffice_BO.SetFieldValueAsString('Address_ID.Email',mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].FirmOffice_Email'));
                    mFirmOffice_BO.SetFieldValueAsString('Address_ID.PhoneNumber1',mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].FirmOffice_PhoneNumber1'));
                    mFirmOffice_BO.SetFieldValueAsString('Address_ID.PhoneNumber2',mXML.getElementAsString('Firm[' + row + '].FirmOffices.FirmOffice[' + IntToStr(j) + '].FirmOffice_PhoneNumber2'));
                  end;
              end;
            mFirm_BO.Save();
            OutputDebugString(' byla vytvorena firma s ID: ' + mFirm_BO.OID);
            mFirm_BO.Free();
          end
        else
          begin
            OutputDebugString('Firma s ICO: ' + mICO + ', nebo s DIC: ' + mDIC + ' je jiz v systemu zavedena.');
          end;

        ProgressSetPos(i + 1);
      end;
    ProgressDispose();
  end;

function FirmExists(mObjectSpace: TNxCustomObjectSpace; mICO: String; mDIC: String): Boolean;
  var
    mSqlQuery_1: String;
    mSqlResult_1: TStringList;
    mSqlQuery_2: String;
    mSqlResult_2: TStringList;
  begin
    mSqlQuery_1:= 'SELECT F.ID FROM Firms F WHERE (F.OrgIdentNumber = ' + QuotedStr(mICO) + ') AND (F.Hidden = ' + QuotedStr('N') + ') ';
    mSqlQuery_2:= 'SELECT F.ID FROM Firms F WHERE (F.VatIdentNumber = ' + QuotedStr(mDIC) + ') AND (F.Hidden = ' + QuotedStr('N') + ') ';
    mSqlResult_1:= TStringList.Create();
    mSqlResult_2:= TStringList.Create();
    if(mICO <> '') then mObjectSpace.SQLSelect(mSqlQuery_1, mSqlResult_1);
    if(mDIC <> '') then mObjectSpace.SQLSelect(mSqlQuery_2, mSqlResult_2);
    if((mSqlResult_1.Count() + mSqlResult_2.Count()) > 0) then Result:= True else Result:= False;
  end;

function GetPrice_ID(mObjectSpace: TNxCustomObjectSpace; mCode: String): String;
  var
    mSqlQuery: String;
    mSqlResult: TStringList;
  begin
    Result:= '';
    if(mCode <> '') then
      begin
        mSqlQuery:= 'SELECT ID FROM PriceDefinitions WHERE (Code = ' + QuotedStr(mCode) + ') AND (Hidden = ' + QuotedStr('N') + ') ';
        mSqlResult:= TStringList.Create();
        mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);

        if(mSqlResult.Count() > 0) then Result:= mSqlResult.Strings[0];
        mSqlResult.Free();
      end;
  end;

function GetOrCreateDealer(mObjectSpace: TNxCustomObjectSpace; mCode: String; mName: String): String;
  var
    mSqlQuery: String;
    mSqlResult: TStringList;
    mDealer_BO: TNxCustomBusinessObject;
  begin
    Result:= '';
    if(mCode <> '') then
      begin
        mSqlResult:= TStringList.Create();
        mSqlQuery:= 'SELECT ID FROM DefRollData WHERE (CLSID = ' + QuotedStr('MGBKSKZZWI04PD0USVYD0M0PCO') + ' AND (CODE = ' + QuotedStr(mCode) + ') AND (Hidden = ' + QuotedStr('N') + ') ';
        mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);
        if(mSqlResult.Count() > 0) then
          begin
            Result:= mSqlResult.Strings[0];
          end
        else
          begin
            mDealer_BO:= mObjectSpace.CreateObject('MGBKSKZZWI04PD0USVYD0M0PCO');
            mDealer_BO.New();
            mDealer_BO.Prefill();
            mDealer_BO.SetFieldValueAsString('Code', mCode);
            mDealer_BO.SetFieldValueAsString('Name', mName);
            mDealer_BO.Save();
            Result:= mDealer_BO.OID;
            mDealer_BO.Free();
          end;
      end;
  end;

function GetOrCreateTyp(mObjectSpace: TNxCustomObjectSpace; mCode: String; mName: String): String;
  var
    mSqlQuery: String;
    mSqlResult: TStringList;
    mTyp_BO: TNxCustomBusinessObject;
  begin
    Result:= '';
    if(mCode <> '') then
      begin
        mSqlResult:= TStringList.Create();
        mSqlQuery:= 'SELECT ID FROM DefRollData WHERE (CLSID = ' + QuotedStr('Z2XYPI1UDPR4BEFLEGL0E4ZLL4') + ' AND (CODE = ' + QuotedStr(mCode) + ') AND (Hidden = ' + QuotedStr('N') + ') ';
        mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);
        if(mSqlResult.Count() > 0) then
          begin
            Result:= mSqlResult.Strings[0];
          end
        else
          begin
            mTyp_BO:= mObjectSpace.CreateObject('Z2XYPI1UDPR4BEFLEGL0E4ZLL4');
            mTyp_BO.New();
            mTyp_BO.Prefill();
            mTyp_BO.SetFieldValueAsString('Code', mCode);
            mTyp_BO.SetFieldValueAsString('Name', mName);
            mTyp_BO.Save();
            Result:= mTyp_BO.OID;
            mTyp_BO.Free();
          end;
      end;
  end;

function GetStore_ID(mObjectSpace: TNxCustomObjectSpace; mCode: String): String;
  var
    mSqlQuery: String;
    mSqlResult: TStringList;
  begin
    Result:= '';
    if(mCode <> '') then
      begin
        mSqlResult:= TStringList.Create();
        mSqlQuery:= 'SELECT ID FROM Stores WHERE (CODE = ' + QuotedStr(mCode) + ') AND (Hidden = ' + QuotedStr('N') + ') ';
        mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);
        if(mSqlResult.Count() > 0) then
          begin
            Result:= mSqlResult.Strings[0];
          end;
      end;
  end;

begin
end.