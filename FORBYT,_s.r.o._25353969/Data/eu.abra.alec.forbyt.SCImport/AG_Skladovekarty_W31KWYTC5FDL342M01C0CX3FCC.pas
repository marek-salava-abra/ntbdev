uses 'eu.abra.alec.forbyt.SCImport.fce';{, 'eu.abra.alec.XLSX.import.fce, 'eu.abra.mavy.libs.progress', 'eu.abra.mavy.libs.common''}

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportExvalos';
  mAction.Caption := 'Import karet (XLSX)';
  mAction.Hint := 'Import karet (XLSX)';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(sender:TComponent);
var
  mSite : TSiteForm;
  mBO, mBOSuppliers : TNxCustomBusinessObject;
  mOS : TNxCustomObjectSpace;
  mUnits, mEANs, mVATRates : TNxCustomBusinessMonikerCollection;
  mUnit, mEAN, mVAT : TNxCustomBusinessObject;
  mExcel, objWorkbook, mXLS: Variant;
  mOpenDialog: TOpenDialog;
  mExcelFileName, mStoreCard_ID, mSearchedEAN, mSearchedName, mSearchedSupplier : string;
  mList, mErrorList : TStringList;
  i, mSaveCount : integer;
begin
  mSite:= TComponent(sender).BusRollSite;
  mOS:= mSite.BaseObjectSpace;
  mOpenDialog := TOpenDialog.Create(mSite);
  mList:= TStringList.Create;
  mErrorList := TStringList.Create;
  mSaveCount := 0;
  try
    try
      mExcel := CreateOleObject('Excel.Application');
    except
      NxShowSimpleMessage('Není nainstalovaný Microsoft Excel.', mSite);
      exit;
    end;

    try
      mOpenDialog.Filter := 'Soubor importu (*.xls,*.xlsx)|*.XLS;*.xlsx';
      //mOpenDialog.Options := [ofAllowMultiSelect];
      if mOpenDialog.Execute then
        mExcelFileName := mOpenDialog.FileName
      else Exit;
      objWorkbook:= mExcel.WorkBooks.Open(mExcelFileName);
      mXLS := mExcel.ActiveWorkbook.Sheets[1];
      ProgressInit(mSite, 'Importuji data...', mXLS.UsedRange.Rows.Count);
      i := 2;

      while VarToStr(mXLS.Cells[i, 1]) <> '' do begin    //funguje NxIsBlank??
        try
          mStoreCard_ID := getStoreCard_ID(mOS, 'Code', VarToStr(mXLS.Cells[i, 2]));
          mSearchedEAN := SQLSingleSelect(mOS, 'SELECT EAN FROM StoreEANs WHERE EAN = ' + QuotedStr(VarToStr(mXLS.Cells[i, 10])));
          mSearchedName := SQLSingleSelect(mOS, 'SELECT Name FROM StoreCards WHERE Name = ' + QuotedStr(VarToStr(mXLS.Cells[i, 3])));
          if (not NxIsBlank(mSearchedName)) or (not NxIsBlank(mSearchedEAN)) then begin
            mErrorList.Add(VarToStr(mXLS.Cells[i, 2]) + ' - Přeskočeno. Karta již v databázi existuje pod stejným EANem nebo názvem');
            i := i + 1;
            continue;
          end;
          mBO := mOS.CreateObject(Class_StoreCard);
          mBO.new;
          mBO.SetFieldValueAsInteger('Category',StrToInt(VarToStr(mXLS.Cells[i, 1])));  //mělo by být vyjádřeno číselně
          mBO.SetFieldValueAsString('Code', NxLeft(VarToStr(mXLS.Cells[i, 2]), 40));
          mBO.SetFieldValueAsString('Name', NxLeft(VarToStr(mXLS.Cells[i, 3]), 100));
          mBO.SetFieldValueAsString('Country_ID', SQLSingleSelect(mOS, 'SELECT ID From Countries WHERE Code = ' + QuotedStr(VarToStr(mXLS.Cells[i, 4]))));
          mBO.SetFieldValueAsString('X_Dimensions', mXLS.Cells[i, 5]);
          mBO.SetFieldValueAsString('X_Color', mXLS.Cells[i, 6]);
          mBO.SetFieldValueAsString('X_Materials', mXLS.Cells[i, 7]);
          mBO.SetFieldValueAsString('StoreMenuItem_ID', scrGetStoreMenu_ID(mOS,'Text', VarToStr(mXLS.Cells[i, 8])));
          mBO.SetFieldValueAsString('VATRate_ID', scrGet_ID(mOS, 'VATRates', 'Tariff', VarToStr(mXLS.Cells[i, 13])));
          mBO.SetFieldValueAsString('StoreCardCategory_ID', scrGet_ID(mOS, 'StoreCardCategories', 'Code', UpperCase(VarToStr(mXLS.Cells[i, 11]))));   // mělo by stačit Z
          mBO.SetFieldValueAsInteger('OutOfStockDelivery', StrToInt(VarToStr(mXLS.Cells[i, 12])));       //nejlépe vyjádřit číselně
          mBO.SetFieldValueAsInteger('OSSSupplyType', 2);
          mBO.SetFieldValueAsBoolean('X_DekorTextil', True);
          mBO.SetFieldValueAsBoolean('X_BarCode', True);
          mBO.SetFieldValueAsString('MainUnitCode', NxTrim(VarToStr(mXLS.Cells[i, 9]), ' '+nxCrLf));

          mUnits := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
          mUnit := mUnits.AddNewObject;
          mUnit.Prefill;
          mUnit.SetFieldValueAsString('Code', NxTrim(VarToStr(mXLS.Cells[i, 9]), ' '+nxCrLf));
          mUnit.SetFieldValueAsString('Width', VarToStr(mXLS.Cells[i, 20]));
          mUnit.SetFieldValueAsString('Height', VarToStr(mXLS.Cells[i, 21]));
          mUnit.SetFieldValueAsString('Depth', VarToStr(mXLS.Cells[i, 22]));
          mUnit.SetFieldValueAsInteger('SizeUnit', 2);
          mUnit.SetFieldValueAsString('Weight', VarToStr(mXLS.Cells[i, 23]));
          mUnit.SetFieldValueAsInteger('WeightUnit', 0);

          if NxIsBlank(mSearchedEAN) then begin
            mEANs := mUnit.GetLoadedCollectionMonikerForFieldCode(mUnit.GetFieldCode('StoreEANs'));
            mEAN := mEANs.AddNewObject;
            mEAN.Prefill;
            if VarToStr(mXLS.Cells[i, 10]) = '' then begin
              mEAN.SetFieldValueAsString('EAN', GetLatestEAN(mOS, '8591034', 13));      //GenIntEan_v2(mEAN, '8591034'));    //GetLatestEAN (AOS:TNxCustomObjectSpace; APrefix:string; ALen:integer;):string;
            end else begin
              mEAN.SetFieldValueAsString('EAN', VarToStr(mXLS.Cells[i, 10]));
            end;
          end;

          mVATRates := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('VATRates'));
          mVAT := mVATRates.AddNewObject;
          mVAT.SetFieldValueAsString('Country_ID', '00000SK000');
          mVAT.SetFieldValueAsString('VATRate_ID', '3660000101');
          mVAT.SetFieldValueAsDateTime('EffectiveFrom$DATE', Date);
          //mVAT := mVATRates.AddNewObject;
          //mVAT.SetFieldValueAsString('Country_ID', '00000CZ000');
          //mVAT.SetFieldValueAsString('VATRate_ID', '02100X0000');
          mVAT := mVATRates.AddNewObject;
          mVAT.SetFieldValueAsString('Country_ID', '00000PL000');
          mVAT.SetFieldValueAsString('VATRate_ID', '02300XPL00');
          mVAT.SetFieldValueAsDateTime('EffectiveFrom$DATE', Date);

          mSearchedSupplier := SQLSingleSelect(mOS, 'SELECT ID FROM Firms WHERE Code = ' + QuotedStr(VarToStr(mXLS.Cells[i, 19])));
          if not NxIsEmptyOID(mSearchedSupplier) then mBO.SetFieldValueAsString('Producer_ID', mSearchedSupplier);
          mBO.Save;

          if StrToFloat(VarToStr(mXLS.Cells[i, 16])) > 0 then begin
            UpdatePrices_v2(mBO.OID, StrToFloat(VarToStr(mXLS.Cells[i, 16])), 1, '1000000101', mBO.GetFieldValueAsString('mainUnitCode'), '7E00000102', mOS); //Hlavní používaný ceník 7E00000102
            UpdatePrices_v2(mBO.OID, (StrToFloat(VarToStr(mXLS.Cells[i, 17])) / 1.21), 1, '1000000101', mBO.GetFieldValueAsString('mainUnitCode'), '6K00000101', mOS); //Sklad 4 Frýdlant
          end;
          if not NxIsEmptyOID(mSearchedSupplier) then begin
            mBOSuppliers := mOS.CreateObject(Class_Supplier);
            mBOSuppliers.New;
            mBOSuppliers.SetFieldValueAsString('Firm_ID', mSearchedSupplier);
            mBOSuppliers.SetFieldValueAsString('StoreCard_ID', mBO.OID);
            mBOSuppliers.SetFieldValueAsString('QUnit', VarToStr(mXLS.Cells[i, 9]));
            mBOSuppliers.SetFieldValueAsDateTime('PurchaseDate$DATE', Now);
            mBOSuppliers.Save;
          end;
          mSaveCount := mSaveCount + 1;
        except
          mErrorList.Add(#13#10 + VarToStr(mXLS.Cells[i, 2]) + ' - Nespecifikovaná chyba při Importu dat: ' + ExceptionMessage);
        end;
        i := i + 1;
        ProgressSetPos(i);
      end;
      mBO.Free;
    finally
      objWorkbook.RefreshAll;
      mExcel.Quit;
      //mErrorList.Add(#13#10+'Nespecifikovaná chyba při Importu dat: '+ExceptionMessage);
      if mErrorList.Count > 0 then begin
        NxShowEditorSite(mSite.SiteContext, mErrorList.Text, True);
      end else begin
        if mSaveCount > 0 then
        NxMessageBox('Informace', 'Aktualizace karet proběhla bez chyb. Celkově aktualizováno ' + IntToStr(mSaveCount) + ' karet.', mdInformation, mdbOk, 0, 0, false, nil);
      end;
    end;
  finally
    mOpenDialog.Free;
    mErrorList.Free;
    mList.Free;
    mExcel := nil;
  end;
  ProgressDispose();
  TBusRollSiteForm(mSite).RefreshData;
end;

begin
end.