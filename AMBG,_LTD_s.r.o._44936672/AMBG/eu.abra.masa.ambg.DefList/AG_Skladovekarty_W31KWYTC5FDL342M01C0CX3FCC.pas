const
	//cFirstDataRow = 5;
	cMainStoreID = '1000000101';
	cMainPriceListID = '1000000101';
	cCzechCountryID = '00000CZ000';
	cSlovakiaCountryID = '00000SK000';
	cSlovakiaVATRateID = '~000000003';
	cStoreCardTypeID = '~000000419';
	cPrice1ID = '1000000101';
	cPrice2ID = '1100000101';
	cPrice3ID = '1200000101';
	cPrice4ID = '1300000101';
	cPrice6ID = '1400000101';
	cPrice7ID = '2400000101';
	cPrice8ID = '1500000101';
	cPrice9ID = '2500000101';
	cPrice12ID = '2700000101';
	cPrice13ID = '1800000101';
	cPrice14ID = '1900000101';
	cPrice16ID = '1A10000101';
	cMaleMenuID = '2E10000101';
	cFemaleMenuID = '1E10000101';
	cChildMenuID = '3E10000101';
	UploadDuplicates = false;

procedure InitSite_Hook(Self: TSiteForm);
var
	mAction: TMultiAction;
begin
	mAction := Self.GetNewMultiAction;
	mAction.Name := 'ImportDefList';
	mAction.ShowControl := True;
	mAction.ShowMenuItem := True;
	mAction.Caption := '## Definiční list ##';
	mAction.Items.Add('Import dat z definičního listu');
	mAction.Items.Add('Import dat z def. listu HB nákup');
	mAction.Hint := 'Import skladových karet z definičního listu';
	mAction.Category := 'tabList';
	mAction.OnExecuteItem := @ImportDefListFork;
end;

procedure ImportDefListFork(Sender: TComponent; Index: Integer);
begin
	if Index = 0 then
		ImportDefListOriginal(Sender)
	else if Index = 1 then
		ImportDefListBSamcova(Sender);
end;

procedure ImportDefListOriginal(Sender: TComponent);
var
	mSite: TSiteForm;
	mOpenDlg: TOpenDialog;
	mOS: TNxCustomObjectSpace;
	mExcel, mWB, mSheet: Variant;
	mErrors: TStringList;
	mStoreCardBO, mUnitBO, mContainerBO, mStoreSubCardBO: TNxCustomBusinessObject;
	mStoreMenuItemLinkBO, mSupplierBO, mStorePriceBO, mStorePriceRowBO: TNxCustomBusinessObject;
	mParamBO, mSKRate: TNxCustomBusinessObject;
	mUnits, mContainers, mStorePrices, mVatRates: TNxCustomBusinessMonikerCollection;
	mRow, mColumn, mRowCount, mImported, mSkipped, mFailed, mErrorCount: Integer;
	mCode, mName, mValue, mID, mStoreCardID, mMainUnitCode: String;
	mSupplierCode, mSupplierID, mCurrencyID, mParamCode, mParamID, mPropertyID: String;
	mPrice1And8, mPrice4And9, mPrice2And12, mPrice13, mPrice16: Extended;
	mPrice14, mPrice3, mPrice6, mPrice7, mNumber: Extended;
	mRowHasData, mSupplierHasData, mCardSaved: Boolean;
	mIsMale, mIsFemale, mIsChild: Boolean;
	mExcelOpened, mWorkbookOpened, mProgressStarted, mFileSelected: Boolean;
	mSummary: String;
  cFirstDataRow: Integer;
begin
	mSite := TComponent(Sender).BusRollSite;
	mOS := mSite.BaseObjectSpace;
	mOpenDlg := nil;
	mErrors := nil;
	mExcelOpened := False;
	mWorkbookOpened := False;
	mProgressStarted := False;
	mFileSelected := False;
	mImported := 0;
	mSkipped := 0;
	mFailed := 0;
  cFirstDataRow:=5;

	try
		mErrors := TStringList.Create;
		mOpenDlg := TOpenDialog.Create(Sender);
		mOpenDlg.Title := 'Import skladových karet z definičního listu';
		mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx, *.xlsm)|*.xls;*.xlsx;*.xlsm';
		mFileSelected := mOpenDlg.Execute;

		if mFileSelected then begin
			try
				mExcel := CreateOleObject('Excel.Application');
				mExcelOpened := True;
				mExcel.Visible := False;
				mExcel.DisplayAlerts := False;
				mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
				mWorkbookOpened := True;
				mSheet := mWB.Sheets[1];
				// Poslední datový řádek určí první prázdný kód ve sloupci A.
				mRowCount := cFirstDataRow;
				mCode := Trim(VarToStr(mSheet.Cells[mRowCount, 1].Value));
				while not NxIsBlank(mCode) do begin
					Inc(mRowCount);
					mCode := Trim(VarToStr(mSheet.Cells[mRowCount, 1].Value));
				end;
				Dec(mRowCount);

				WaitWin.StartProgress('Import skladových karet', '', mRowCount - cFirstDataRow + 1);
				mProgressStarted := True;

				for mRow := cFirstDataRow to mRowCount do begin
					// Řádek se považuje za vyplněný pouze podle kódu ve sloupci A.
					mRowHasData := not NxIsBlank(Trim(VarToStr(mSheet.Cells[mRow, 1].Value)));

					if mRowHasData then begin
						try
							mCode := Trim(VarToStr(mSheet.Cells[mRow, 1].Value));
							if NxIsBlank(mCode) then begin
								mErrors.Add('Řádek ' + IntToStr(mRow) +
									': chybí kód skladové karty ve sloupci A; řádek byl přeskočen.');
								Inc(mFailed);
							end
							else begin
								mID := mOS.SQLSelectFirstAsString(
									'SELECT ID FROM StoreCards WHERE Code = ' + QuotedStr(mCode) +
									' AND Hidden = ''N''', '');

								if (not UploadDuplicates) and (not NxIsEmptyOID(mID)) then begin
									mErrors.Add('Řádek ' + IntToStr(mRow) + ': skladová karta s kódem "' +
										mCode + '" již existuje; nová karta nebyla založena.');
									Inc(mSkipped);
								end
								else begin
									mStoreCardBO := nil;
									mCardSaved := False;

									try
										try
											mStoreCardBO := mOS.CreateObject(Class_StoreCard);
											mStoreCardBO.New;
											mStoreCardBO.Prefill;
											mStoreCardBO.SetFieldValueAsString('Code', mCode);

											// Základní údaje skladové karty.
											mName := Trim(VarToStr(mSheet.Cells[mRow, 2].Value));
											if NxIsBlankEx(mName) then begin
												mName := mCode;
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí název; jako název byl použit kód karty.');
											end;
											mStoreCardBO.SetFieldValueAsString('Name', mName);
											mStoreCardBO.SetFieldValueAsString('Specification',
												Trim(VarToStr(mSheet.Cells[mRow, 3].Value)));

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 4].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí skladové menu ve sloupci D.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreMenu WHERE Text = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': skladové menu "' +
														mValue + '" nebylo nalezeno.')
												else
													mStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 5].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí typ skladové karty ve sloupci E.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreCardCategories WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': typ skladové karty "' +
														mValue + '" nebyl nalezen.')
												else
													mStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 6].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí sazba DPH ve sloupci F.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM VatRates WHERE Tariff = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': sazba DPH "' +
														mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('VATRate_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 7].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí země ve sloupci G.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM Countries WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': země "' + mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('Country_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 8].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí výrobce ve sloupci H.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM Firms WHERE Firm_ID IS NULL AND Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': výrobce "' + mValue + '" nebyl nalezen.')
												else
													mStoreCardBO.SetFieldValueAsString('Producer_ID', mID);
											end;

											// Intrastat.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 11].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí kombinovaná nomenklatura ve sloupci K.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM IntrastatCommodities WHERE Description = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': kombinovaná nomenklatura nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('IntrastatCommodity_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 12].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('IntrastatWeight', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': hmotnost doplňkové jednotky není platné číslo: ' + mValue + '.');
												end;
											end;

											mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 13].Value)));
											if mValue = 'G' then
												mStoreCardBO.SetFieldValueAsInteger('IntrastatWeightUnit', 0)
											else if mValue = 'KG' then
												mStoreCardBO.SetFieldValueAsInteger('IntrastatWeightUnit', 1)
											else if not NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': neznámá jednotka doplňkové hmotnosti "' + mValue + '".');

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 14].Value));
											if not NxIsBlankEx(mValue) then begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM IntrastatRegions WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': kraj "' + mValue + '" nebyl nalezen.')
												else
													mStoreCardBO.SetFieldValueAsString('IntrastatRegion_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 15].Value));
											if not NxIsBlankEx(mValue) then begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM IntrastatExtraTypes WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': zvláštní pohyb "' + mValue + '" nebyl nalezen.')
												else
													mStoreCardBO.SetFieldValueAsString('IntrastatExtraType_ID', mID);
											end;

											// Brand.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 16].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí brand ve sloupci P.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM DefRollData WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N'' AND CLSID = ' + QuotedStr(Class_UserRollBrands), '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': brand "' + mValue + '" nebyl nalezen.')
												else
													mStoreCardBO.SetFieldValueAsString('X_NOVA_POLOZKA', mID);
											end;

											// E-shopové názvy a zákaznická pole.
											if NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 34].Value))) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí český název pro e-shop ve sloupci AH.');
											if NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 35].Value))) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí slovenský název pro e-shop ve sloupci AI.');
											mStoreCardBO.SetFieldValueAsString('X_Eshop_Name_CS',
												Trim(VarToStr(mSheet.Cells[mRow, 34].Value)));
											mStoreCardBO.SetFieldValueAsString('X_Eshop_Name_SK',
												Trim(VarToStr(mSheet.Cells[mRow, 35].Value)));
											mStoreCardBO.SetFieldValueAsString('X_Eshop_Name_ENUS',
												Trim(VarToStr(mSheet.Cells[mRow, 36].Value)));

											mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 38].Value)));
											mIsMale := (mValue = '1') or (mValue = 'A') or (mValue = 'ANO') or
												(mValue = 'TRUE') or (mValue = 'PRAVDA') or (mValue = 'YES');
											mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 39].Value)));
											mIsFemale := (mValue = '1') or (mValue = 'A') or (mValue = 'ANO') or
												(mValue = 'TRUE') or (mValue = 'PRAVDA') or (mValue = 'YES');
											mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 40].Value)));
											mIsChild := (mValue = '1') or (mValue = 'A') or (mValue = 'ANO') or
												(mValue = 'TRUE') or (mValue = 'PRAVDA') or (mValue = 'YES');
											mStoreCardBO.SetFieldValueAsBoolean('X_Damske', mIsFemale);
											mStoreCardBO.SetFieldValueAsBoolean('X_Detske', mIsChild);

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 37].Value));
											if not NxIsBlankEx(mValue) then begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreCards WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': párovací karta "' + mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('X_Eshop_Group_SC_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 50].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí středisko ve sloupci AX.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM Divisions WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': středisko "' + mValue + '" nebylo nalezeno.')
												else
													mStoreCardBO.SetFieldValueAsString('X_Division_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 65].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí sortimentní skupina ve sloupci BM.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreAssortmentGroups WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': sortimentní skupina "' + mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('StoreAssortmentGroup_ID', mID);
											end;

											// Rozměry jsou nepovinné, ale neplatná čísla se zapíší do logu.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 41].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('U_velikost_osnice', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': velikost očnice není platné číslo.');
												end;
											end;
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 42].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('U_nosnik', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': velikost nosníku není platné číslo.');
												end;
											end;
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 43].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('U_delka_stranice', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': velikost stranice není platné číslo.');
												end;
											end;

											mStoreCardBO.SetFieldValueAsString('U_MatBranche', Trim(VarToStr(mSheet.Cells[mRow, 44].Value)));
											mStoreCardBO.SetFieldValueAsString('U_MatFace', Trim(VarToStr(mSheet.Cells[mRow, 45].Value)));
											mStoreCardBO.SetFieldValueAsString('U_ColFace', Trim(VarToStr(mSheet.Cells[mRow, 47].Value)));
											mStoreCardBO.SetFieldValueAsString('U_ColBranche', Trim(VarToStr(mSheet.Cells[mRow, 48].Value)));
											mStoreCardBO.SetFieldValueAsString('U_ColInside', Trim(VarToStr(mSheet.Cells[mRow, 49].Value)));
											mStoreCardBO.SetFieldValueAsString('U_Flex', Trim(VarToStr(mSheet.Cells[mRow, 53].Value)));
											mStoreCardBO.SetFieldValueAsString('U_UDI', Trim(VarToStr(mSheet.Cells[mRow, 64].Value)));

											// Hlavní jednotka, EAN a případný obal.
											mUnits := mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(
												mStoreCardBO.GetFieldCode('StoreUnits'));
											if mUnits.Count = 0 then
												RaiseException('Skladová karta nemá po předvyplnění hlavní jednotku.');
											mUnitBO := mUnits.BusinessObject[0];

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 9].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí hmotnost ve sloupci I.')
											else begin
												try
													mUnitBO.SetFieldValueAsFloat('Weight', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': hmotnost není platné číslo.');
												end;
											end;

											mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 10].Value)));
											if mValue = 'G' then
												mUnitBO.SetFieldValueAsInteger('WeightUnit', 0)
											else if mValue = 'KG' then
												mUnitBO.SetFieldValueAsInteger('WeightUnit', 1)
											else if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí jednotka hmotnosti ve sloupci J.')
											else
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': neznámá jednotka hmotnosti "' + mValue + '".');

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 66].Value));
											if not NxIsBlankEx(mValue) then
												mUnitBO.SetFieldValueAsString('EAN', mValue);

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 54].Value));
											if not NxIsBlankEx(mValue) then begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreCards WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': obalová karta "' +
														mValue + '" nebyla nalezena.')
												else begin
													mContainers := mUnitBO.GetLoadedCollectionMonikerForFieldCode(
														mUnitBO.GetFieldCode('StoreContainers'));
													mContainerBO := mContainers.AddNewObject;
													mContainerBO.Prefill;
													mContainerBO.SetFieldValueAsString('StoreCard_ID', mID);
													mContainerBO.SetFieldValueAsFloat('UnitQuantity', 1);
												end;
											end;

											// Slovenská DPH podle importu dle dodavatelů.
											mVatRates := mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(
												mStoreCardBO.GetFieldCode('VatRates'));
											mSKRate := mVatRates.AddNewObject;
											mSKRate.Prefill;
											mSKRate.SetFieldValueAsString('Country_ID', cSlovakiaCountryID);
											mSKRate.SetFieldValueAsDateTime('EffectiveFrom$DATE', StartOfTheYear(Now));
											mSKRate.SetFieldValueAsString('VatRate_ID', cSlovakiaVATRateID);

											mStoreCardBO.Save;
											mStoreCardID := mStoreCardBO.OID;
											mMainUnitCode := mStoreCardBO.GetFieldValueAsString('MainUnitCode');
											mCardSaved := True;

											// Dílčí karta skladu.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 17].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mNumber := NxIBStrToFloat(mValue);
													if mNumber > 0 then begin
														mStoreSubCardBO := nil;
														try
															mStoreSubCardBO := mOS.CreateObject(Class_StoreSubCard);
															mStoreSubCardBO.New;
															mStoreSubCardBO.Prefill;
															mStoreSubCardBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
															mStoreSubCardBO.SetFieldValueAsString('Store_ID', cMainStoreID);
															mStoreSubCardBO.SetFieldValueAsFloat('LowLimitQuantity', mNumber);
															mStoreSubCardBO.Save;
														finally
															mStoreSubCardBO.Free;
														end;
													end;
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': chyba dílčí skladové karty: ' + ExceptionMessage);
												end;
											end;

											// Další vazby na skladové menu: pánské, dámské a dětské.
											if mIsMale then begin
												mStoreMenuItemLinkBO := nil;
												try
													try
														mStoreMenuItemLinkBO := mOS.CreateObject(Class_StoreCardMenuItemLink);
														mStoreMenuItemLinkBO.New;
														mStoreMenuItemLinkBO.Prefill;
														mStoreMenuItemLinkBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
														mStoreMenuItemLinkBO.SetFieldValueAsString('StoreMenuItem_ID', cMaleMenuID);
														mStoreMenuItemLinkBO.Save;
													except
														mErrors.Add('Řádek ' + IntToStr(mRow) +
															': chyba skladového menu Pánské: ' + ExceptionMessage);
													end;
												finally
													mStoreMenuItemLinkBO.Free;
												end;
											end;

											if mIsFemale then begin
												mStoreMenuItemLinkBO := nil;
												try
													try
														mStoreMenuItemLinkBO := mOS.CreateObject(Class_StoreCardMenuItemLink);
														mStoreMenuItemLinkBO.New;
														mStoreMenuItemLinkBO.Prefill;
														mStoreMenuItemLinkBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
														mStoreMenuItemLinkBO.SetFieldValueAsString('StoreMenuItem_ID', cFemaleMenuID);
														mStoreMenuItemLinkBO.Save;
													except
														mErrors.Add('Řádek ' + IntToStr(mRow) +
															': chyba skladového menu Dámské: ' + ExceptionMessage);
													end;
												finally
													mStoreMenuItemLinkBO.Free;
												end;
											end;

											if mIsChild then begin
												mStoreMenuItemLinkBO := nil;
												try
													try
														mStoreMenuItemLinkBO := mOS.CreateObject(Class_StoreCardMenuItemLink);
														mStoreMenuItemLinkBO.New;
														mStoreMenuItemLinkBO.Prefill;
														mStoreMenuItemLinkBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
														mStoreMenuItemLinkBO.SetFieldValueAsString('StoreMenuItem_ID', cChildMenuID);
														mStoreMenuItemLinkBO.Save;
													except
														mErrors.Add('Řádek ' + IntToStr(mRow) +
															': chyba skladového menu Dětské: ' + ExceptionMessage);
													end;
												finally
													mStoreMenuItemLinkBO.Free;
												end;
											end;

											// Dodavatel.
											mSupplierCode := Trim(VarToStr(mSheet.Cells[mRow, 18].Value));
											mSupplierHasData := False;
											for mColumn := 19 to 27 do begin
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, mColumn].Value))) then begin
													mSupplierHasData := True;
													Break;
												end;
											end;

											if NxIsBlankEx(mSupplierCode) then begin
												if mSupplierHasData then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': jsou vyplněny údaje dodavatele, ale chybí kód firmy ve sloupci R.');
											end
											else begin
												mSupplierID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM Firms WHERE Firm_ID IS NULL AND Code = ' +
													QuotedStr(mSupplierCode) + ' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mSupplierID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': dodavatel "' +
														mSupplierCode + '" nebyl nalezen.')
												else begin
													mSupplierBO := nil;
													try
														try
															mSupplierBO := mOS.CreateObject(Class_Supplier);
															mSupplierBO.New;
															mSupplierBO.Prefill;
															mSupplierBO.SetFieldValueAsString('Firm_ID', mSupplierID);
															mSupplierBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 19].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mNumber := NxIBStrToFloat(mValue);
																	if (mNumber >= 0) and (mNumber <= 3650) then
																		mSupplierBO.SetFieldValueAsInteger('DeliveryTime', Trunc(mNumber))
																	else
																		mErrors.Add('Řádek ' + IntToStr(mRow) +
																			': dodací lhůta je mimo rozsah 0 až 3650 dní: ' + mValue + '.');
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': dodací lhůta není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 20].Value));
															if NxIsBlankEx(mValue) then begin
																mValue := 'ks';
																mErrors.Add('Řádek ' + IntToStr(mRow) +
																	': chybí jednotka dodavatele; použita hodnota "ks".');
															end;
															mSupplierBO.SetFieldValueAsString('QUnit', mValue);

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 21].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('Packing', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': balení dodavatele není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 22].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('MinimalQuantity', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': minimální množství není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 23].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('PurchasePrice', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': nákupní cena není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 24].Value));
															if NxIsBlankEx(mValue) then begin
																if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 23].Value))) then
																	mErrors.Add('Řádek ' + IntToStr(mRow) +
																		': k nákupní ceně chybí měna ve sloupci X.');
															end
															else begin
																mCurrencyID := mOS.SQLSelectFirstAsString(
																	'SELECT ID FROM Currencies WHERE Code = ' + QuotedStr(mValue) +
																	' AND Hidden = ''N''', '');
																if NxIsEmptyOID(mCurrencyID) then
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': měna "' + mValue + '" nebyla nalezena.')
																else
																	mSupplierBO.SetFieldValueAsString('PurchaseCurrency_ID', mCurrencyID);
															end;

															mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 25].Value)));
															if not NxIsBlankEx(mValue) then
																mSupplierBO.SetFieldValueAsBoolean('DoDemand',
																	(mValue = '1') or (mValue = 'A') or (mValue = 'ANO') or
																	(mValue = 'TRUE') or (mValue = 'PRAVDA') or (mValue = 'YES'));

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 26].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('PurchaseRefCurrRate', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': vztah kurzu není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 27].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('PurchaseCurrRate', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': kurz není platné číslo.');
																end;
															end;

															mSupplierBO.Save;
														except
															mErrors.Add('Řádek ' + IntToStr(mRow) +
																': chyba dodavatele: ' + ExceptionMessage);
														end;
													finally
														mSupplierBO.Free;
													end;
												end;
											end;

											// Ceny. Prázdná cena se nepřenáší, neplatná cena se zapíše do logu.
											mPrice1And8 := 0;
											mPrice4And9 := 0;
											mPrice2And12 := 0;
											mPrice13 := 0;
											mPrice16 := 0;
											mPrice14 := 0;
											mPrice3 := 0;
											mPrice6 := 0;
											mPrice7 := 0;

											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 28].Value))) then
													mPrice1And8 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 28].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 1 a 8 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 29].Value))) then
													mPrice4And9 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 29].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 4 a 9 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 30].Value))) then
													mPrice2And12 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 30].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 2 a 12 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 31].Value))) then
													mPrice13 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 31].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 13 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 32].Value))) then
													mPrice16 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 32].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 16 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 33].Value))) then
													mPrice14 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 33].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 14 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 46].Value))) then
													mPrice3 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 46].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 3 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 51].Value))) then
													mPrice6 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 51].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 6 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 52].Value))) then
													mPrice7 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 52].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 7 není platné číslo.');
											end;

											if (mPrice1And8 + mPrice4And9 + mPrice2And12 + mPrice13 + mPrice16 +
												mPrice14 + mPrice3 + mPrice6 + mPrice7) > 0 then begin
												mStorePriceBO := nil;
												try
													try
														if NxIsBlankEx(mMainUnitCode) then
															mMainUnitCode := 'ks';
														mStorePriceBO := mOS.CreateObject(Class_StorePrice);
														mStorePriceBO.New;
														mStorePriceBO.Prefill;
														mStorePriceBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
														mStorePriceBO.SetFieldValueAsString('PriceList_ID', cMainPriceListID);
														mStorePrices := mStorePriceBO.GetLoadedCollectionMonikerForFieldCode(
															mStorePriceBO.GetFieldCode('PriceRows'));

														if mPrice1And8 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice1ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice1And8);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice8ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice1And8);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;

														if mPrice4And9 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice4ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice4And9);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice9ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice4And9);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;

														if mPrice2And12 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice2ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice2And12);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice12ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice2And12);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;

														if mPrice13 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice13ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice13);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice16 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice16ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice16);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice14 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice14ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice14);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice3 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice3ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice3);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice6 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice6ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice6);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice7 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice7ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice7);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														mStorePriceBO.Save;
													except
														mErrors.Add('Řádek ' + IntToStr(mRow) + ': chyba ceníku: ' + ExceptionMessage);
													end;
												finally
													mStorePriceBO.Free;
												end;
											end;

											// E-shopové parametry. Pro materiály se preferují AMBG sloupce BJ/BK.
											for mColumn := 55 to 63 do begin
												mPropertyID := '';
												if mColumn = 55 then mPropertyID := '~000000418';
												if mColumn = 56 then mPropertyID := '~00000041A';
												if mColumn = 57 then mPropertyID := '~00000041B';
												if mColumn = 58 then mPropertyID := '~00000041C';
												if (mColumn = 60) and NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 62].Value))) then
													mPropertyID := '~00000041D';
												if (mColumn = 61) and NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 63].Value))) then
													mPropertyID := '~00000041E';
												if mColumn = 62 then mPropertyID := '~00000041D';
												if mColumn = 63 then mPropertyID := '~00000041E';

												mParamCode := Trim(VarToStr(mSheet.Cells[mRow, mColumn].Value));
												if (not NxIsBlankEx(mPropertyID)) and (not NxIsBlankEx(mParamCode)) then begin
													mParamBO := nil;
													try
														try
															mParamID := mOS.SQLSelectFirstAsString(
																'SELECT ID FROM DefRollData WHERE CLSID = ' +
																QuotedStr(Class_StoreCardRollValues) +
																' AND X_Property_ID = ' + QuotedStr(mPropertyID) +
																' AND Code = ' + QuotedStr(mParamCode) +
																' AND Hidden = ''N''', '');
															if NxIsEmptyOID(mParamID) then
																mErrors.Add('Řádek ' + IntToStr(mRow) + ': parametr "' +
																	mParamCode + '" ze sloupce ' + IntToStr(mColumn) + ' nebyl nalezen.')
															else begin
																mParamBO := mOS.CreateObject(Class_StoreCardProperties);
																mParamBO.New;
																mParamBO.Prefill;
																mParamBO.SetFieldValueAsString('X_StoreCard_ID', mStoreCardID);
																mParamBO.SetFieldValueAsString('X_Property_ID', mPropertyID);
																mParamBO.SetFieldValueAsString('X_StoreCardType_ID', cStoreCardTypeID);
																mParamBO.SetFieldValueAsString('X_RollValue', mParamID);
																mParamBO.SetFieldValueAsString('X_PosIndex',
																	IntToStr(GetPosIndexFromSCParams(mOS, mStoreCardID) + 10));
																mParamBO.Save;

																if GlobParams.ParamExist('ParStoreCardType_ID') then begin
																	if GlobParams.ParamExist('ParProperty_ID') then begin
																		GlobParams.ParamByName('ParStoreCardType_ID').AsString := '';
																		GlobParams.ParamByName('ParProperty_ID').AsString := '';
																	end;
																end;
															end;
														except
															mErrors.Add('Řádek ' + IntToStr(mRow) + ': chyba parametru "' +
																mParamCode + '": ' + ExceptionMessage);
														end;
													finally
														mParamBO.Free;
													end;
												end;
											end;
										except
											mErrors.Add('Řádek ' + IntToStr(mRow) + ': kartu "' + mCode +
												'" se nepodařilo importovat: ' + ExceptionMessage);
										end;
									finally
										mStoreCardBO.Free;
									end;

									if mCardSaved then
										Inc(mImported)
									else
										Inc(mFailed);
								end;
							end;
						except
							mErrors.Add('Řádek ' + IntToStr(mRow) +
								': neočekávaná chyba při zpracování řádku: ' + ExceptionMessage);
							Inc(mFailed);
						end;
					end;

					WaitWin.ChangeText(IntToStr(mRow) + ' / ' + IntToStr(mRowCount));
					WaitWin.StepIt;
				end;
			except
				mErrors.Add('Import byl přerušen systémovou chybou: ' + ExceptionMessage);
			end;
		end;
	finally
		if mProgressStarted then begin
			try
				WaitWin.Stop;
			except
			end;
		end;

		if mWorkbookOpened then begin
			try
				mWB.Close(False);
			except
				mErrors.Add('Excelový soubor se nepodařilo korektně zavřít: ' + ExceptionMessage);
			end;
		end;

		if mExcelOpened then begin
			try
				mExcel.Quit;
			except
				mErrors.Add('Excel se nepodařilo korektně ukončit: ' + ExceptionMessage);
			end;
		end;
		mSheet := nil;
		mWB := nil;
		mExcel := nil;

		if mFileSelected and (mErrors <> nil) then begin
			mErrorCount := mErrors.Count;
			mSummary := 'Import dokončen. Vytvořeno: ' + IntToStr(mImported) +
				', přeskočeno: ' + IntToStr(mSkipped) +
				', nezpracováno: ' + IntToStr(mFailed) +
				', chyby a upozornění: ' + IntToStr(mErrorCount) + '.';
			NxShowSimpleMessage(mSummary, mSite);
			if mErrorCount > 0 then begin
				mErrors.Insert(0, mSummary);
				mErrors.Insert(1, '');
				NxShowEditorSite(mSite.SiteContext, mErrors.Text, True);
			end;
		end;

		mOpenDlg.Free;
		mErrors.Free;
	end;
end;

//*************************************************************************************************************************//

procedure ImportDefListBSamcova(Sender: TComponent);
var
	mSite: TSiteForm;
	mOpenDlg: TOpenDialog;
	mOS: TNxCustomObjectSpace;
	mExcel, mWB, mSheet: Variant;
	mErrors: TStringList;
	mStoreCardBO, mUnitBO, mContainerBO, mStoreSubCardBO: TNxCustomBusinessObject;
	mSupplierBO, mStorePriceBO, mStorePriceRowBO: TNxCustomBusinessObject;
	mParamBO, mSKRate: TNxCustomBusinessObject;
	mUnits, mContainers, mStorePrices, mVatRates: TNxCustomBusinessMonikerCollection;
	mRow, mColumn, mRowCount, mImported, mSkipped, mFailed, mErrorCount: Integer;
	mCode, mName, mValue, mID, mStoreCardID, mMainUnitCode, mProducerID: String;
	mSupplierCode, mSupplierID, mCurrencyID, mParamCode, mParamID, mPropertyID: String;
	mPrice1And8, mPrice4And9, mPrice2And12, mPrice13, mPrice16: Extended;
	mPrice14, mPrice3, mPrice6, mPrice7, mNumber: Extended;
	mRowHasData, mCardSaved: Boolean;
	mExcelOpened, mWorkbookOpened, mProgressStarted, mFileSelected: Boolean;
	mSummary: String;
  cFirstDataRow: Integer;
begin
	mSite := TComponent(Sender).BusRollSite;
	mOS := mSite.BaseObjectSpace;
	mOpenDlg := nil;
	mErrors := nil;
	mExcelOpened := False;
	mWorkbookOpened := False;
	mProgressStarted := False;
	mFileSelected := False;
	mImported := 0;
	mSkipped := 0;
	mFailed := 0;
  cFirstDataRow:=4;

	try
		mErrors := TStringList.Create;
		mOpenDlg := TOpenDialog.Create(Sender);
		mOpenDlg.Title := 'Import skladových karet z definičního listu';
		mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx, *.xlsm)|*.xls;*.xlsx;*.xlsm';
		mFileSelected := mOpenDlg.Execute;

		if mFileSelected then begin
			try
				mExcel := CreateOleObject('Excel.Application');
				mExcelOpened := True;
				mExcel.Visible := False;
				mExcel.DisplayAlerts := False;
				mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
				mWorkbookOpened := True;
				mSheet := mWB.Sheets[1];
				// Poslední datový řádek určí první prázdný kód ve sloupci A.
				mRowCount := cFirstDataRow;
				mCode := Trim(VarToStr(mSheet.Cells[mRowCount, 1].Value));
				while not NxIsBlank(mCode) do begin
					Inc(mRowCount);
					mCode := Trim(VarToStr(mSheet.Cells[mRowCount, 1].Value));
				end;
				Dec(mRowCount);

				WaitWin.StartProgress('Import skladových karet', '', mRowCount - cFirstDataRow + 1);
				mProgressStarted := True;

				for mRow := cFirstDataRow to mRowCount do begin
					// Řádek se považuje za vyplněný pouze podle kódu ve sloupci A.
					mRowHasData := not NxIsBlank(Trim(VarToStr(mSheet.Cells[mRow, 1].Value)));

					if mRowHasData then begin
						try
							mCode := Trim(VarToStr(mSheet.Cells[mRow, 1].Value));
							if NxIsBlank(mCode) then begin
								mErrors.Add('Řádek ' + IntToStr(mRow) +
									': chybí kód skladové karty ve sloupci A; řádek byl přeskočen.');
								Inc(mFailed);
							end
							else begin
								mID := mOS.SQLSelectFirstAsString(
									'SELECT ID FROM StoreCards WHERE Code = ' + QuotedStr(mCode) +
									' AND Hidden = ''N''', '');

								if (not UploadDuplicates) and (not NxIsEmptyOID(mID)) then begin
									mErrors.Add('Řádek ' + IntToStr(mRow) + ': skladová karta s kódem "' +
										mCode + '" již existuje; nová karta nebyla založena.');
									Inc(mSkipped);
								end
								else begin
									mStoreCardBO := nil;
									mCardSaved := False;
									mProducerID := '';

									try
										try
											mStoreCardBO := mOS.CreateObject(Class_StoreCard);
											mStoreCardBO.New;
											mStoreCardBO.Prefill;
											mStoreCardBO.SetFieldValueAsString('Code', mCode);

											// Základní údaje skladové karty.
											mName := Trim(VarToStr(mSheet.Cells[mRow, 2].Value));
											if NxIsBlankEx(mName) then begin
												mName := mCode;
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí název; jako název byl použit kód karty.');
											end;
											mStoreCardBO.SetFieldValueAsString('Name', mName);
											mStoreCardBO.SetFieldValueAsString('Specification',
												Trim(VarToStr(mSheet.Cells[mRow, 3].Value)));

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 4].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí skladové menu ve sloupci D.')
											else begin
                        if AnsiLowerCase(mValue) = 'ambg brands' then mValue:='AMBG značky brýlí';
                        if AnsiLowerCase(mValue) = 'other goods' then mValue:='Ostatní zboží';

                        mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreMenu WHERE Text = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': skladové menu "' +
														mValue + '" nebylo nalezeno.')
												else
													mStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 5].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí typ skladové karty ve sloupci E.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreCardCategories WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': typ skladové karty "' +
														mValue + '" nebyl nalezen.')
												else
													mStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 6].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí sazba DPH ve sloupci F.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM VatRates WHERE Tariff = ' + QuotedStr(mValue) +
													' AND Country_ID = ' + QuotedStr(cCzechCountryID) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': sazba DPH "' +
														mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('VATRate_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 7].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí země ve sloupci G.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM Countries WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': země "' + mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('Country_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 8].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí výrobce ve sloupci H.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM Firms WHERE Firm_ID IS NULL AND Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': výrobce "' + mValue + '" nebyl nalezen.')
												else begin
													mProducerID := mID;
													mStoreCardBO.SetFieldValueAsString('Producer_ID', mID);
												end;
											end;

											// Intrastat.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 11].Value));
											if Pos(' # ', mValue) > 0 then
												mValue := Trim(Copy(mValue, 1, Pos(' # ', mValue) - 1));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí kombinovaná nomenklatura ve sloupci K.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM IntrastatCommodities WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': kombinovaná nomenklatura nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('IntrastatCommodity_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 12].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('IntrastatWeight', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': hmotnost doplňkové jednotky není platné číslo: ' + mValue + '.');
												end;
											end;

											mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 13].Value)));
											if mValue = 'G' then
												mStoreCardBO.SetFieldValueAsInteger('IntrastatWeightUnit', 0)
											else if mValue = 'KG' then
												mStoreCardBO.SetFieldValueAsInteger('IntrastatWeightUnit', 1)
											else if mValue = 'T' then
												mStoreCardBO.SetFieldValueAsInteger('IntrastatWeightUnit', 2)
											else if not NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': neznámá jednotka doplňkové hmotnosti "' + mValue + '".');

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 14].Value));
											if NxIsBlankEx(mValue) then
												mValue := '80';
											mID := mOS.SQLSelectFirstAsString(
												'SELECT ID FROM IntrastatRegions WHERE Code = ' + QuotedStr(mValue) +
												' AND Hidden = ''N''', '');
											if not NxIsEmptyOID(mID) then
												mStoreCardBO.SetFieldValueAsString('IntrastatRegion_ID', mID);

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 15].Value));
											if NxIsBlankEx(mValue) then
												mValue := 'ST';
											mID := mOS.SQLSelectFirstAsString(
												'SELECT ID FROM IntrastatExtraTypes WHERE Code = ' + QuotedStr(mValue) +
												' AND Hidden = ''N''', '');
											if not NxIsEmptyOID(mID) then
												mStoreCardBO.SetFieldValueAsString('IntrastatExtraType_ID', mID);

											// Brand.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 16].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí brand ve sloupci P.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM DefRollData WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N'' AND CLSID = ' + QuotedStr(Class_UserRollBrands), '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': brand "' + mValue + '" nebyl nalezen.')
												else
													mStoreCardBO.SetFieldValueAsString('X_NOVA_POLOZKA', mID);
											end;

											// E-shopové názvy a zákaznická pole.
											if NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 34].Value))) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí český název pro e-shop ve sloupci AH.');
											if NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 35].Value))) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí slovenský název pro e-shop ve sloupci AI.');
											mStoreCardBO.SetFieldValueAsString('X_Eshop_Name_CS',
												Trim(VarToStr(mSheet.Cells[mRow, 34].Value)));
											mStoreCardBO.SetFieldValueAsString('X_Eshop_Name_SK',
												Trim(VarToStr(mSheet.Cells[mRow, 35].Value)));
											mStoreCardBO.SetFieldValueAsString('X_Eshop_Name_ENUS',
												Trim(VarToStr(mSheet.Cells[mRow, 36].Value)));

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 37].Value));
											if not NxIsBlankEx(mValue) then begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreCards WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': párovací karta "' + mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('X_Eshop_Group_SC_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 47].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí středisko ve sloupci AU.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM Divisions WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': středisko "' + mValue + '" nebylo nalezeno.')
												else
													mStoreCardBO.SetFieldValueAsString('X_Division_ID', mID);
											end;

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 62].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) +
													': chybí sortimentní skupina ve sloupci BJ.')
											else begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreAssortmentGroups WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': sortimentní skupina "' + mValue + '" nebyla nalezena.')
												else
													mStoreCardBO.SetFieldValueAsString('StoreAssortmentGroup_ID', mID);
											end;

											// Rozměry jsou nepovinné, ale neplatná čísla se zapíší do logu.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 38].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('U_velikost_osnice', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': velikost očnice není platné číslo.');
												end;
											end;
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 39].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('U_nosnik', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': velikost nosníku není platné číslo.');
												end;
											end;
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 40].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mStoreCardBO.SetFieldValueAsFloat('U_delka_stranice', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': velikost stranice není platné číslo.');
												end;
											end;

											mStoreCardBO.SetFieldValueAsString('U_MatBranche', Trim(VarToStr(mSheet.Cells[mRow, 41].Value)));
											mStoreCardBO.SetFieldValueAsString('U_MatFace', Trim(VarToStr(mSheet.Cells[mRow, 42].Value)));
											mStoreCardBO.SetFieldValueAsString('U_ColFace', Trim(VarToStr(mSheet.Cells[mRow, 44].Value)));
											mStoreCardBO.SetFieldValueAsString('U_ColBranche', Trim(VarToStr(mSheet.Cells[mRow, 45].Value)));
											mStoreCardBO.SetFieldValueAsString('U_ColInside', Trim(VarToStr(mSheet.Cells[mRow, 46].Value)));
											mStoreCardBO.SetFieldValueAsString('U_Flex', Trim(VarToStr(mSheet.Cells[mRow, 50].Value)));
											mStoreCardBO.SetFieldValueAsString('U_UDI', Trim(VarToStr(mSheet.Cells[mRow, 61].Value)));

											// Hlavní jednotka, EAN a případný obal.
											mUnits := mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(
												mStoreCardBO.GetFieldCode('StoreUnits'));
											if mUnits.Count = 0 then
												RaiseException('Skladová karta nemá po předvyplnění hlavní jednotku.');
											mUnitBO := mUnits.BusinessObject[0];

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 9].Value));
											if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí hmotnost ve sloupci I.')
											else begin
												try
													mUnitBO.SetFieldValueAsFloat('Weight', NxIBStrToFloat(mValue));
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': hmotnost není platné číslo.');
												end;
											end;

											mValue := UpperCase(Trim(VarToStr(mSheet.Cells[mRow, 10].Value)));
											if mValue = 'G' then
												mUnitBO.SetFieldValueAsInteger('WeightUnit', 0)
											else if mValue = 'KG' then
												mUnitBO.SetFieldValueAsInteger('WeightUnit', 1)
											else if mValue = 'T' then
												mUnitBO.SetFieldValueAsInteger('WeightUnit', 2)
											else if NxIsBlankEx(mValue) then
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': chybí jednotka hmotnosti ve sloupci J.')
											else
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': neznámá jednotka hmotnosti "' + mValue + '".');

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 63].Value));
											if not NxIsBlank(mValue) then
												mUnitBO.SetFieldValueAsString('EAN', mValue);

											mValue := Trim(VarToStr(mSheet.Cells[mRow, 51].Value));
											if not NxIsBlankEx(mValue) then begin
												mID := mOS.SQLSelectFirstAsString(
													'SELECT ID FROM StoreCards WHERE Code = ' + QuotedStr(mValue) +
													' AND Hidden = ''N''', '');
												if NxIsEmptyOID(mID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': obalová karta "' +
														mValue + '" nebyla nalezena.')
												else begin
													mContainers := mUnitBO.GetLoadedCollectionMonikerForFieldCode(
														mUnitBO.GetFieldCode('StoreContainers'));
													mContainerBO := mContainers.AddNewObject;
													mContainerBO.Prefill;
													mContainerBO.SetFieldValueAsString('StoreCard_ID', mID);
													mContainerBO.SetFieldValueAsFloat('UnitQuantity', 1);
												end;
											end;

											// Slovenská DPH podle importu dle dodavatelů.
											mVatRates := mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(
												mStoreCardBO.GetFieldCode('VatRates'));
											mSKRate := mVatRates.AddNewObject;
											mSKRate.Prefill;
											mSKRate.SetFieldValueAsString('Country_ID', cSlovakiaCountryID);
											mSKRate.SetFieldValueAsDateTime('EffectiveFrom$DATE', StartOfTheYear(Now));
											mSKRate.SetFieldValueAsString('VatRate_ID', cSlovakiaVATRateID);

											mStoreCardBO.Save;
											mStoreCardID := mStoreCardBO.OID;
											mMainUnitCode := mStoreCardBO.GetFieldValueAsString('MainUnitCode');
											mCardSaved := True;

											// Dílčí karta skladu.
											mValue := Trim(VarToStr(mSheet.Cells[mRow, 17].Value));
											if not NxIsBlankEx(mValue) then begin
												try
													mNumber := NxIBStrToFloat(mValue);
													if mNumber > 0 then begin
														mStoreSubCardBO := nil;
														try
															mStoreSubCardBO := mOS.CreateObject(Class_StoreSubCard);
															mStoreSubCardBO.New;
															mStoreSubCardBO.Prefill;
															mStoreSubCardBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
															mStoreSubCardBO.SetFieldValueAsString('Store_ID', cMainStoreID);
															mStoreSubCardBO.SetFieldValueAsFloat('LowLimitQuantity', mNumber);
															mStoreSubCardBO.Save;
														finally
															mStoreSubCardBO.Free;
														end;
													end;
												except
													mErrors.Add('Řádek ' + IntToStr(mRow) +
														': chyba dílčí skladové karty: ' + ExceptionMessage);
												end;
											end;

											// Dodavatel.
											mSupplierCode := Trim(VarToStr(mSheet.Cells[mRow, 8].Value));

											if not NxIsBlankEx(mSupplierCode) then begin
												mSupplierID := mProducerID;
												if NxIsEmptyOID(mSupplierID) then
													mErrors.Add('Řádek ' + IntToStr(mRow) + ': dodavatel "' +
														mSupplierCode + '" nebyl nalezen.')
												else begin
													mSupplierBO := nil;
													try
														try
															mSupplierBO := mOS.CreateObject(Class_Supplier);
															mSupplierBO.New;
															mSupplierBO.Prefill;
															mSupplierBO.SetFieldValueAsString('Firm_ID', mSupplierID);
															mSupplierBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
															mSupplierBO.SetFieldValueAsString('QUnit', 'ks');

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 19].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mNumber := NxIBStrToFloat(mValue);
																	if (mNumber >= 0) and (mNumber <= 3650) then
																		mSupplierBO.SetFieldValueAsInteger('DeliveryTime', Trunc(mNumber))
																	else
																		mErrors.Add('Řádek ' + IntToStr(mRow) +
																			': dodací lhůta je mimo rozsah 0 až 3650 dní: ' + mValue + '.');
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': dodací lhůta není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 21].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('Packing', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': balení dodavatele není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 22].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('MinimalQuantity', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': minimální množství není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 23].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('PurchasePrice', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': nákupní cena není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 24].Value));
															if not NxIsBlankEx(mValue) then begin
																mCurrencyID := mOS.SQLSelectFirstAsString(
																	'SELECT ID FROM Currencies WHERE Code = ' + QuotedStr(mValue) +
																	' AND Hidden = ''N''', '');
																if NxIsEmptyOID(mCurrencyID) then
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': měna "' + mValue + '" nebyla nalezena.')
																else
																	mSupplierBO.SetFieldValueAsString('PurchaseCurrency_ID', mCurrencyID);
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 26].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('PurchaseRefCurrRate', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': vztah kurzu není platné číslo.');
																end;
															end;

															mValue := Trim(VarToStr(mSheet.Cells[mRow, 27].Value));
															if not NxIsBlankEx(mValue) then begin
																try
																	mSupplierBO.SetFieldValueAsFloat('PurchaseCurrRate', NxIBStrToFloat(mValue));
																except
																	mErrors.Add('Řádek ' + IntToStr(mRow) + ': kurz není platné číslo.');
																end;
															end;

															mSupplierBO.Save;
														except
															mErrors.Add('Řádek ' + IntToStr(mRow) +
																': chyba dodavatele: ' + ExceptionMessage);
														end;
													finally
														mSupplierBO.Free;
													end;
												end;
											end;

											// Ceny. Prázdná cena se nepřenáší, neplatná cena se zapíše do logu.
											mPrice1And8 := 0;
											mPrice4And9 := 0;
											mPrice2And12 := 0;
											mPrice13 := 0;
											mPrice16 := 0;
											mPrice14 := 0;
											mPrice3 := 0;
											mPrice6 := 0;
											mPrice7 := 0;

											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 28].Value))) then
													mPrice1And8 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 28].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 1 a 8 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 29].Value))) then
													mPrice4And9 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 29].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 4 a 9 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 30].Value))) then
													mPrice2And12 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 30].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 2 a 12 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 31].Value))) then
													mPrice13 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 31].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 13 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 32].Value))) then
													mPrice16 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 32].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 16 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 33].Value))) then
													mPrice14 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 33].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 14 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 43].Value))) then
													mPrice3 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 43].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 3 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 48].Value))) then
													mPrice6 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 48].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 6 není platné číslo.');
											end;
											try
												if not NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 49].Value))) then
													mPrice7 := NxIBStrToFloat(Trim(VarToStr(mSheet.Cells[mRow, 49].Value)));
											except
												mErrors.Add('Řádek ' + IntToStr(mRow) + ': Cena 7 není platné číslo.');
											end;

											if (mPrice1And8 + mPrice4And9 + mPrice2And12 + mPrice13 + mPrice16 +
												mPrice14 + mPrice3 + mPrice6 + mPrice7) > 0 then begin
												mStorePriceBO := nil;
												try
													try
														if NxIsBlankEx(mMainUnitCode) then
															mMainUnitCode := 'ks';
														mStorePriceBO := mOS.CreateObject(Class_StorePrice);
														mStorePriceBO.New;
														mStorePriceBO.Prefill;
														mStorePriceBO.SetFieldValueAsString('StoreCard_ID', mStoreCardID);
														mStorePriceBO.SetFieldValueAsString('PriceList_ID', cMainPriceListID);
														mStorePrices := mStorePriceBO.GetLoadedCollectionMonikerForFieldCode(
															mStorePriceBO.GetFieldCode('PriceRows'));

														if mPrice1And8 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice1ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice1And8);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice8ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice1And8);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;

														if mPrice4And9 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice4ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice4And9);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice9ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice4And9);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;

														if mPrice2And12 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice2ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice2And12);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice12ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice2And12);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;

														if mPrice13 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice13ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice13);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice16 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice16ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice16);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice14 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice14ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice14);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice3 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice3ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice3);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice6 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice6ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice6);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														if mPrice7 > 0 then begin
															mStorePriceRowBO := mStorePrices.AddNewObject;
															mStorePriceRowBO.SetFieldValueAsString('Price_ID', cPrice7ID);
															mStorePriceRowBO.SetFieldValueAsFloat('Amount', mPrice7);
															mStorePriceRowBO.SetFieldValueAsString('QUnit', mMainUnitCode);
														end;
														mStorePriceBO.Save;
													except
														mErrors.Add('Řádek ' + IntToStr(mRow) + ': chyba ceníku: ' + ExceptionMessage);
													end;
												finally
													mStorePriceBO.Free;
												end;
											end;

											// E-shopové parametry. Pro materiály se preferují AMBG sloupce BG/BH.
											for mColumn := 52 to 60 do begin
												mPropertyID := '';
												if mColumn = 52 then mPropertyID := '~000000418';
												if mColumn = 53 then mPropertyID := '~00000041A';
												if mColumn = 54 then mPropertyID := '~00000041B';
												if mColumn = 55 then mPropertyID := '~00000041C';
                        if mColumn = 56 then mPropertyID := '~00000041C';
                        {if (mColumn = 57) and NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 59].Value))) then
													mPropertyID := '~00000041D';
												if (mColumn = 58) and NxIsBlankEx(Trim(VarToStr(mSheet.Cells[mRow, 60].Value))) then
													mPropertyID := '~00000041E';}
												if mColumn = 59 then mPropertyID := '~00000041D';
												if mColumn = 60 then mPropertyID := '~00000041E';

												mParamCode := Trim(VarToStr(mSheet.Cells[mRow, mColumn].Value));
												if (not NxIsBlankEx(mPropertyID)) and (not NxIsBlankEx(mParamCode)) then begin
													mParamBO := nil;
													try
														try
															mParamID := mOS.SQLSelectFirstAsString(
																'SELECT ID FROM DefRollData WHERE CLSID = ' +
																QuotedStr(Class_StoreCardRollValues) +
																' AND X_Property_ID = ' + QuotedStr(mPropertyID) +
																' AND Code = ' + QuotedStr(mParamCode) +
																' AND Hidden = ''N''', '');
															if ((NxIsEmptyOID(mParamID)) and (mColumn <> 56)) then
																mErrors.Add('Řádek ' + IntToStr(mRow) + ': parametr "' +
																	mParamCode + '" ze sloupce ' + IntToStr(mColumn) + ' nebyl nalezen.')
															else begin
																mParamBO := mOS.CreateObject(Class_StoreCardProperties);
																mParamBO.New;
																mParamBO.Prefill;
																mParamBO.SetFieldValueAsString('X_StoreCard_ID', mStoreCardID);
																mParamBO.SetFieldValueAsString('X_Property_ID', mPropertyID);
																mParamBO.SetFieldValueAsString('X_StoreCardType_ID', cStoreCardTypeID);
																mParamBO.SetFieldValueAsString('X_RollValue', mParamID);
																mParamBO.SetFieldValueAsString('X_PosIndex',
																	IntToStr(GetPosIndexFromSCParams(mOS, mStoreCardID) + 10));
																mParamBO.Save;

																if GlobParams.ParamExist('ParStoreCardType_ID') then begin
																	if GlobParams.ParamExist('ParProperty_ID') then begin
																		GlobParams.ParamByName('ParStoreCardType_ID').AsString := '';
																		GlobParams.ParamByName('ParProperty_ID').AsString := '';
																	end;
																end;
															end;
														except
															mErrors.Add('Řádek ' + IntToStr(mRow) + ': chyba parametru "' +
																mParamCode + '": ' + ExceptionMessage);
														end;
													finally
														mParamBO.Free;
													end;
												end;
											end;
										except
											mErrors.Add('Řádek ' + IntToStr(mRow) + ': kartu "' + mCode +
												'" se nepodařilo importovat: ' + ExceptionMessage);
										end;
									finally
										mStoreCardBO.Free;
									end;

									if mCardSaved then
										Inc(mImported)
									else
										Inc(mFailed);
								end;
							end;
						except
							mErrors.Add('Řádek ' + IntToStr(mRow) +
								': neočekávaná chyba při zpracování řádku: ' + ExceptionMessage);
							Inc(mFailed);
						end;
					end;

					WaitWin.ChangeText(IntToStr(mRow) + ' / ' + IntToStr(mRowCount));
					WaitWin.StepIt;
				end;
			except
				mErrors.Add('Import byl přerušen systémovou chybou: ' + ExceptionMessage);
			end;
		end;
	finally
		if mProgressStarted then begin
			try
				WaitWin.Stop;
			except
			end;
		end;

		if mWorkbookOpened then begin
			try
				mWB.Close(False);
			except
				mErrors.Add('Excelový soubor se nepodařilo korektně zavřít: ' + ExceptionMessage);
			end;
		end;

		if mExcelOpened then begin
			try
				mExcel.Quit;
			except
				mErrors.Add('Excel se nepodařilo korektně ukončit: ' + ExceptionMessage);
			end;
		end;
		mSheet := nil;
		mWB := nil;
		mExcel := nil;

		if mFileSelected and (mErrors <> nil) then begin
			mErrorCount := mErrors.Count;
			mSummary := 'Import dokončen. Vytvořeno: ' + IntToStr(mImported) +
				', přeskočeno: ' + IntToStr(mSkipped) +
				', nezpracováno: ' + IntToStr(mFailed) +
				', chyby a upozornění: ' + IntToStr(mErrorCount) + '.';
			NxShowSimpleMessage(mSummary, mSite);
			if mErrorCount > 0 then begin
				mErrors.Insert(0, mSummary);
				mErrors.Insert(1, '');
				NxShowEditorSite(mSite.SiteContext, mErrors.Text, True);
			end;
		end;

		mOpenDlg.Free;
		mErrors.Free;
	end;
end;

function GetPosIndexFromSCParams(AOS: TNxCustomObjectSpace; AStoreCardID: String): Integer;
var
	mSQL, mStrPosIndex: String;
	mStr: TStrings;
	mPosInt: Integer;
begin
	Result := 0;
	mSQL := 'SELECT MAX(X_PosIndex) FROM DefRollData WHERE CLSID = ' +
		QuotedStr(Class_StoreCardProperties) +
		' AND X_StoreCard_ID = ' + QuotedStr(AStoreCardID);
	mStr := TStringList.Create;
	try
		AOS.SQLSelect(mSQL, mStr);
		if mStr.Count > 0 then begin
			mStrPosIndex := mStr.Strings[0];
			if TryStrToInt(mStrPosIndex, mPosInt) then
				Result := mPosInt;
		end;
	finally
		mStr.Free;
	end;
end;

begin
end.
