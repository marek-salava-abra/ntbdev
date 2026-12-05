procedure InitSite_Hook(Self: TSiteForm);
var
	mMAction: TMultiAction;
begin
	mMAction := Self.GetNewMultiAction;
	mMAction.ShowControl := True;
	mMAction.ShowMenuItem := True;
	mMAction.Hint := 'import XLS dokumentu do nové příjemky';
	mMAction.Caption := 'Import ITA';
	mMAction.Items.Add('Marcolin');
	mMAction.Items.Add('Thelios');
	mMAction.Items.Add('Offview');
	mMAction.Items.Add('SAS Lunettes');
	mMAction.Category := 'tabList';
	mMAction.OnExecuteItem := @ImportXLS;
end;

Procedure PrepareImportDataset(ADataset:TMemoryDataset);
var
	mFieldDef:TFieldDef;
	mField:TField;
	mOrder:integer;
begin
	mOrder:=0;

	Inc(mOrder);
	mFieldDef:=TFieldDef.Create(ADataset.FieldDefs,'StoreCard_ID',ftString,10,True,mOrder);
	mField:=mFieldDef.CreateField(ADataset);
	mField.ReadOnly:=False;
	mField.FieldName:='StoreCard_ID';
	mField.FieldKind:=fkData;

	Inc(mOrder);
	mFieldDef:=TFieldDef.Create(ADataset.FieldDefs,'StoreCardCode',ftWideString,50,True,mOrder);
	mField:=mFieldDef.CreateField(ADataset);
	mField.ReadOnly:=False;
	mField.FieldName:='StoreCardCode';
	mField.FieldKind:=fkData;

	Inc(mOrder);
	mFieldDef:=TFieldDef.Create(ADataset.FieldDefs,'Quantity',ftFloat,0,True,mOrder);
	mField:=mFieldDef.CreateField(ADataset);
	mField.ReadOnly:=False;
	mField.FieldName:='Quantity';
	mField.FieldKind:=fkData;

	Inc(mOrder);
	mFieldDef:=TFieldDef.Create(ADataset.FieldDefs,'TotalPrice',ftFloat,0,True,mOrder);
	mField:=mFieldDef.CreateField(ADataset);
	mField.ReadOnly:=False;
	mField.FieldName:='TotalPrice';
	mField.FieldKind:=fkData;

	Inc(mOrder);
	mFieldDef:=TFieldDef.Create(ADataset.FieldDefs,'AvailableQuantity',ftFloat,0,True,mOrder);
	mField:=mFieldDef.CreateField(ADataset);
	mField.ReadOnly:=False;
	mField.FieldName:='AvailableQuantity';
	mField.FieldKind:=fkData;

	Inc(mOrder);
	mFieldDef:=TFieldDef.Create(ADataset.FieldDefs,'UnmatchedQuantity',ftFloat,0,True,mOrder);
	mField:=mFieldDef.CreateField(ADataset);
	mField.ReadOnly:=False;
	mField.FieldName:='UnmatchedQuantity';
	mField.FieldKind:=fkData;

end;

Procedure ImportXLS(Sender:tcomponent;Index:integer);
var
	mSite:TSiteForm;
	mExcel, mWB, mSheet: Variant;
	mOpenDlg:TOpenDialog;
    i,j,k,mRowType,mFoundOrderRowCount,mRowsCount:integer;
	mEndColumn,mQuantityColumn,mPriceColumn,mEANColumn,mDescriptionColumn:integer;
	mStoreCardCode,mEAN,mStoreCard_ID,mFirm_ID,mDescription,mOrderRow_ID,mOrder_ID:string;
	mOS:TNxCustomObjectSpace;
  mLog,mMissingCodesLog,mUnmatchedOrdersLog,mIOList:TStringList;
	mQuantity,mPrice:extended;
	mRemainingQuantity,mRemainingPrice,mAvailableQuantity,mUnmatchedQuantity,mDrawQuantity,mRowPrice, mMaxQuantity:extended;
	mBO,mRowBO:TNxCustomBusinessObject;
	mRows:TNxCustomBusinessMonikerCollection;
	mImportManager:TNxDocumentImportManager;
	mImportData,mOrders:TMemoryDataset;
  mRequestedQuantity,mRemainingImportQuantity:extended;
  mCurrency_ID:string;

  mTradeType: Integer;
  mIntrastatDeliveryTerm_ID, mIntrastatTransactionType_ID, mIntrastatTransportationType_ID, mCountry_ID: String;
begin
	mSite:=TComponent(Sender).DynSite;
	mOS:=TDynSiteForm(mSite).BaseObjectSpace;
	mLog:=TStringList.Create;
	mMissingCodesLog:=TStringList.Create;
	mUnmatchedOrdersLog:=TStringList.Create;
	mFoundOrderRowCount:=0;
	mOpenDlg:=TOpenDialog.Create(sender);
	try
		mOpenDlg.Title:='Import z Excelu';
		mOpenDlg.Filter:='Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
		if mOpenDlg.Execute then begin
			try
				mExcel:=CreateOleObject('Excel.Application');
				try
					mWB:=mExcel.Workbooks.Open(mOpenDlg.FileName);
					try
						mSheet:=mWB.Sheets[1];
						j:=mSheet.UsedRange.Rows.Count;

						case Index of
							0: begin
								mFirm_ID:='2D52000101';
                mCurrency_ID:='0000EUR000';
								i:=2;
								mEndColumn:=1;
								mQuantityColumn:=11;
								mPriceColumn:=13;
								mEANColumn:=0;
								mDescriptionColumn:=3;
                mTradeType:= 2;
                mIntrastatDeliveryTerm_ID:='1001000000';
                mIntrastatTransactionType_ID:='1001000000';
                mIntrastatTransportationType_ID:='2000000000';
                mCountry_ID:='00000IT000';
							end;
							1: begin
								mFirm_ID:='2U52000101';
                mCurrency_ID:='0000EUR000';
								i:=2;
								mEndColumn:=1;
								mQuantityColumn:=11;
								mPriceColumn:=15;
								mEANColumn:=24;
								mDescriptionColumn:=3;
                mTradeType:= 2;
                mIntrastatDeliveryTerm_ID:='1001000000';
                mIntrastatTransactionType_ID:='1001000000';
                mIntrastatTransportationType_ID:='2000000000';
                mCountry_ID:='00000IT000';
							end;
							2: begin
								mFirm_ID:='~000001001';
                mCurrency_ID:='0000EUR000';
								i:=2;
								mEndColumn:=3;
								mQuantityColumn:=6;
								mPriceColumn:=9;
								mEANColumn:=10;
								mDescriptionColumn:=1;
                mTradeType:= 2;
                mIntrastatDeliveryTerm_ID:='1001000000';
                mIntrastatTransactionType_ID:='1001000000';
                mIntrastatTransportationType_ID:='2000000000';
                mCountry_ID:='00000ES000';
							end;
							3: begin
								mFirm_ID:='~000000N0W';
                mCurrency_ID:='0000EUR000';
								i:=3;
								mEndColumn:=3;
								mQuantityColumn:=15;
								mPriceColumn:=16;
								mEANColumn:=0;
								mDescriptionColumn:=1;
                mTradeType:= 2;
                mIntrastatDeliveryTerm_ID:='1001000000';
                mIntrastatTransactionType_ID:='1001000000';
                mIntrastatTransportationType_ID:='2000000000';
                mCountry_ID:='00000FR000';
							end;
							else
								RaiseException('Neznámá konfigurace importu: '+IntToStr(Index));
						end;

						mBO:=mOS.CreateObject(Class_ReceiptCard);
						try
							mbo.New;
							mBO.Prefill;
							mBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
              mBO.SetFieldValueAsString('Currency_ID',mCurrency_ID);
              mBO.SetFieldValueAsInteger('tradetype', mTradeType);
              mBO.SetFieldValueAsString('country_id', mCountry_ID);
              mBO.SetFieldValueAsString('IntrastatDeliveryTerm_ID', mIntrastatDeliveryTerm_ID);
              mBO.SetFieldValueAsString('IntrastatTransactionType_ID',mIntrastatTransactionType_ID);
              mBO.SetFieldValueAsString('IntrastatTransportationType_ID',mIntrastatTransportationType_ID);

							mImportData:=TMemoryDataset.Create(nil);
							try
								PrepareImportDataset(mImportData);
								mImportData.Open;

								WaitWin.StartProgress('Načítám položky z Excelu ...','',j);
								while (VarToStr(mSheet.Cells[i,mEndColumn])<>'') do begin
									case Index of
										0: mStoreCardCode:=VarToStr(msheet.cells(i,9))+'-'+VarToStr(msheet.cells(i,10));
										1: mStoreCardCode:=Trim(VarToStr(msheet.cells(i,8))+VarToStr(msheet.cells(i,9)));
										2: mStoreCardCode:=VarToStr(msheet.cells(i,5));
										3: mStoreCardCode:='T'+AnsiRightStr(VarToStr(msheet.cells(i,10)),4)+AnsiRightStr(VarToStr(msheet.cells(i,11)),4);
									end;
									mQuantity:=NxIBStrToFloat(VarToStr(msheet.cells(i,mQuantityColumn)));
									mPrice:=NxIBStrToFloat(VarToStr(msheet.cells(i,mPriceColumn)));
									mEAN:='';
									if mEANColumn>0 then mEAN:=VarToStr(msheet.cells(i,mEANColumn));
									mStoreCard_ID:='';

									if (mPrice>0) then begin
										if ((Index=1) and not(mStoreCardCode='')) or
											((Index<>1) and not(mStoreCardCode='-')) then
											mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode);
										if (Index=0) or (Index=1) then begin
											if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode+'-BS');
											if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode+'#1');
										end;
										if (Index=1) and NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetSCFromEAN_ID(mOS,mEAN);
										if Index=2 then begin
											if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetSCFromEAN_ID(mOS,mEAN);
											if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetSC_ID(mOS,'GS'+mStoreCardCode);
										end;

										if NxIsEmptyOID(mStoreCard_ID) then begin
											case Index of
                        0: mMissingCodesLog.Add(mStoreCardCode+' - řádek Excelu '+IntToStr(i));
                        1: mMissingCodesLog.Add(mStoreCardCode+' - řádek Excelu '+IntToStr(i));
                        2: mMissingCodesLog.Add(mStoreCardCode+' - řádek Excelu '+IntToStr(i));
                        3: mMissingCodesLog.Add(mStoreCardCode+' - řádek Excelu '+IntToStr(i));
											end;
										end else begin
											if mQuantity<=0 then
												RaiseException('Neplatné množství na řádku '+IntToStr(i)+': '+mStoreCardCode);

											if mImportData.Locate('StoreCard_ID',mStoreCard_ID,[loCaseInsensitive]) then begin
												mImportData.Edit;
												mImportData.FieldByName('Quantity').AsFloat:=mImportData.FieldByName('Quantity').AsFloat+mQuantity;
												mImportData.FieldByName('AvailableQuantity').AsFloat:=mImportData.FieldByName('AvailableQuantity').AsFloat+mQuantity;
												mImportData.FieldByName('TotalPrice').AsFloat:=SimpleRoundTo(mImportData.FieldByName('TotalPrice').AsFloat+mPrice,-2);
												mImportData.Post;
											end else
												mImportData.AppendRecord([mStoreCard_ID,mStoreCardCode,mQuantity,mPrice,mQuantity,0]);
										end;

										if NxIsBlank(mBO.GetFieldValueAsString('Description')) then begin
											mDescription:=VarToStr(msheet.cells(i,mDescriptionColumn));
											mBO.SetFieldValueAsString('Description',mDescription);
										end;
									end;

									Inc(i);
									WaitWin.ChangeText(IntToStr(i+1)+' / '+IntToStr(j));
									WaitWin.StepIt;
								end;
								WaitWin.Stop;

								mOrders:=TMemoryDataset.Create(nil);
								mIOList:=TStringList.Create;
								try
									WaitWin.StartProgress('Dohledávám čerpatelné řádky OV ...','',1);
									mOS.SQLSelect2(format('SELECT A.ID, A.Parent_ID '+
										'FROM IssuedOrders2 A JOIN IssuedOrders IO ON IO.ID=A.Parent_ID '+
										'JOIN Firms F ON F.ID=IO.Firm_ID WHERE A.RowType=3 '+
										'AND (F.ID=''%s'' OR F.Firm_ID=''%s'') '+
										'AND IO.Closed=''N'' AND A.Quantity>A.DeliveredQuantity '+
										'AND A.Revided_ID IS NULL '+
										'ORDER BY IO.DocDate$DATE, IO.ID, A.PosIndex, A.ID',
										[mFirm_ID,mFirm_ID]),mOrders);

									mOrders.Open;
									mOrders.First;
									while not(mOrders.Eof) do begin
										mOrder_ID:=mOrders.FieldByName('Parent_ID').AsString;
										if mIOList.IndexOf(mOrder_ID)<0 then mIOList.Add(mOrder_ID);
										Inc(mFoundOrderRowCount);
										mOrders.Next;
									end;
									WaitWin.StepIt;
									WaitWin.Stop;

                    if mIOList.Count>0 then begin
                      WaitWin.StartProgress('Importuji čerpatelné řádky OV ...','',1);
                      mImportManager:=NxCreateDocumentImportManager(mSite.BaseObjectSpace,Class_IssuedOrder,Class_ReceiptCard);
                      try
                        mImportManager.OutputDocument:=mBO;
                        mImportManager.AddInputDocuments(mIOList);
                        mImportManager.Execute;
                      finally
                        mImportManager.Free;
                      end;
                      WaitWin.StepIt;
                      WaitWin.Stop;
                    end;

									// start of changes

                  WaitWin.StartProgress('Kontroluji dataset proti řádkům OV a mažu nulové řádky ...','',1);
									mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
										for i:=0 to mrows.count-1 do begin
											mRowBO:=mrows.businessobject[i];
              mRowBO.SetFieldValueAsFloat('UnitPrice',0);
											mstorecard_id := mRowBO.GetFieldValueAsString('StoreCard_ID');
											if mImportData.Locate('StoreCard_ID',mstorecard_id,[loCaseInsensitive]) then begin
												mavailablequantity := mimportdata.fieldbyname('Quantity').asfloat;
												mmaxquantity := mRowBO.GetFieldValueAsFloat('Quantity');

												if mavailablequantity > 0 then begin
													if mavailablequantity > mmaxquantity then begin
														mRowBO.SetFieldValueAsFloat('Quantity',mmaxquantity);
														mimportdata.edit;
														mimportdata.fieldbyname('Quantity').asfloat := mavailablequantity - mmaxquantity;
														mimportdata.post;
													end else begin
														mRowBO.SetFieldValueAsFloat('Quantity',mavailablequantity);
														mimportdata.edit;
														mimportdata.fieldbyname('Quantity').asfloat := 0;
														mimportdata.post;
													end;
												end
												else begin
													mrowbo.markfordelete;
												end;
											end
											else begin
												mrowbo.markfordelete;
											end;
										end;
                  WaitWin.StepIt;
                  WaitWin.Stop;

                  WaitWin.StartProgress('Přidávám zbývající řádky z datasetu ...','',1);
                    mImportData.First;
                    while not(mImportData.Eof) do begin
                      mRemainingImportQuantity:=mImportData.FieldByName('Quantity').AsFloat;
                      if mRemainingImportQuantity>0 then begin
                        mRowBO:=mRows.AddNewObject;
                        mRowBO.Prefill;
                        mRowBO.SetFieldValueAsString('Store_ID','1000000101');
                        mRowBO.SetFieldValueAsString('StoreCard_ID',mImportData.FieldByName('StoreCard_ID').AsString);
                        mRowBO.SetFieldValueAsFloat('Quantity',mRemainingImportQuantity);
                        mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                        mRowBO.SetFieldValueAsFloat('TotalPrice',0);
                        mRowBO.SetFieldValueAsString('Division_ID','1F00000101');
                        mUnmatchedOrdersLog.Add(mImportData.FieldByName('StoreCardCode').AsString+
                          ' - přidáno bez vazby: '+FloatToStr(mRemainingImportQuantity));
                      end;
                      mImportData.Next;
                    end;
									WaitWin.StepIt;
									WaitWin.Stop;

									WaitWin.StartProgress('Rozpočítávám ceny z datasetu do řádků příjemky ...','',1);
                    mImportData.First;
                    while not(mImportData.Eof) do begin
                      mRequestedQuantity:=mImportData.FieldByName('AvailableQuantity').AsFloat;
                      mRemainingPrice:=mImportData.FieldByName('TotalPrice').AsFloat;
                      mRowType:=0;
                      for k:=0 to mRows.Count-1 do begin
                        mRowBO:=mRows.BusinessObject[k];
                        if (mRowBO.GetFieldValueAsString('StoreCard_ID')=mImportData.FieldByName('StoreCard_ID').AsString) and
                          (mRowBO.GetFieldValueAsFloat('Quantity')>0) then
                          Inc(mRowType);
                      end;
                      for k:=0 to mRows.Count-1 do begin
                        mRowBO:=mRows.BusinessObject[k];
                        if (mRowBO.GetFieldValueAsString('StoreCard_ID')=mImportData.FieldByName('StoreCard_ID').AsString) and
                          (mRowBO.GetFieldValueAsFloat('Quantity')>0) then begin
                          Dec(mRowType);
                          mDrawQuantity:=mRowBO.GetFieldValueAsFloat('Quantity');
                          if mRowType=0 then
                            mRowPrice:=mRemainingPrice
                          else
                            mRowPrice:=SimpleRoundTo(mImportData.FieldByName('TotalPrice').AsFloat*mDrawQuantity/mRequestedQuantity,-2);
                          mRemainingPrice:=mRemainingPrice-mRowPrice;
                          mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                          mRowBO.SetFieldValueAsFloat('TotalPrice',mRowPrice);
                        end;
                      end;
                      mImportData.Next;
                    end;
                  WaitWin.StepIt;
                  WaitWin.Stop;
                  // end of changes
								finally
									mIOList.Free;
									mOrders.Free;
								end;

                WaitWin.StartProgress('Ukládám příjemku ...','',1);
                if mBO.NeedSave then mBO.Save;
                mRowsCount:=mOS.SQLSelectFirstAsInteger(
                  'select count(id) from StoreDocuments2 where Parent_ID='+QuotedStr(mBO.OID),0);
                WaitWin.StepIt;
                WaitWin.Stop;
                mLog.Clear;
                mLog.Add('Byla vytvořena příjemka číslo: '+mBO.DisplayName);
                mLog.Add('Počet řádků příjemky: '+IntToStr(mRowsCount));
                mLog.Add('');
                mLog.Add('Položky se vůbec nenaimportovaly (ID nenalezeno):');
                if mMissingCodesLog.Count>0 then
                  mLog.AddStrings(mMissingCodesLog)
                else
                  mLog.Add('Žádné');
                mLog.Add('');
                mLog.Add('Nespárované řádky s OV:');
                if mUnmatchedOrdersLog.Count>0 then
                  mLog.AddStrings(mUnmatchedOrdersLog)
                else
                  mLog.Add('Žádné');
								try
									CFxLog.SaveLog(NxCreateContext(mOS),'LOGS','Import ITA',mLog.Text,2,Now);
								except
								end;
								NxShowEditorSite(mSite.SiteContext,
									'Report importu ITA'+nxCrLf+nxCrLf+mLog.Text,
									True);
								mSite.ShowSite(Site_ReceiptCards,True,'QueryByUserDynSQLCondition;A.ID='+QuotedStr(mBO.OID)+';Omezení za doklad');
							finally
								mImportData.Free;
							end;
						finally
							mBO.Free;
						end;
					finally
						mWB.Close;
					end;
				finally
					mExcel.Quit;
				end;
			except
				WaitWin.Stop;
				NxShowSimpleMessage('Něco se nepovedlo:'+#13#10+ExceptionMessage,mSite);
			end;
		end;
	finally
		mOpenDlg.Free;
		mUnmatchedOrdersLog.Free;
		mMissingCodesLog.Free;
		mLog.Free;
	end;
end;

Function GetSC_ID(AOS: TNxCustomObjectSpace;aCode:string): String;
begin
	//result:=aos.SQLSelectFirstAsString(format('Select ID from StoreCards where code = ''%s'' and hidden=''N'' ',[aCode]), '');
  result := aos.SQLSelectFirstAsString(
    format('select top 1 ID from StoreCards ' +
           'where code like %s + ''%%'' and hidden = ''N'' ' +
           'order by len(code)',
           [QuotedStr(Trim(aCode))]), '');
end;

Function GetSCFromEAN_ID(AOS: TNxCustomObjectSpace;aEAN:string): String;
begin
	result:=aos.SQLSelectFirstAsString('SELECT a.ID FROM StoreCards A WHERE (((A.EAN LIKE N'+QuotedStr(aEAN)+' ESCAPE '+QuotedStr('~')+') OR '+
		' (A.ID IN (SELECT SU.Parent_ID FROM StoreEANs SE JOIN StoreUnits SU ON SE.Parent_Id = SU.Id '+
		'WHERE SU.Parent_ID = A.ID AND SE.Ean LIKE N'+QuotedStr(aEAN)+' ESCAPE '+QuotedStr('~')+')))) AND (A.Hidden = '+QuotedStr('N')+' )', '');
end;


begin
end.