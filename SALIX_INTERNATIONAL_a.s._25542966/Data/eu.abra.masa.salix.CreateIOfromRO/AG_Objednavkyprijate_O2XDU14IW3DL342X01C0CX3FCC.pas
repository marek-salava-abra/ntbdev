procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vytvoř doklad NV';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Vytvoří doklad do nabídek vydaných';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateIO;
end;

Procedure CreateIO(sender:tobject);
var
 mSite:TSiteForm;
 mBO, mNVBO, mBORow, mNVBORow:TNxCustomBusinessObject;
 mRows, mNVRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mOffer_ID:string;
begin
  mSite:=TComponent(sender).DynSite;
  mbo:=TDynSiteForm(mSite).CurrentObject;
  if Assigned(mBO) then begin
    if not(mBO.GetFieldValueAsString('DocQueue_ID.Code') in ['NAB', 'POP']) then begin
      NxShowSimpleMessage('Doklad není v řadě NAB nebo POP, ukončuji.',mSite);
      exit;
    end;
    if NxMessageBox('Dotaz', 'Přejete si překlopit '+mbo.DisplayName+' do nabídek vydaných?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
      mNVBO:=msite.BaseObjectSpace.CreateObject(Class_IssuedOffer);
      mNVBO.New;
      mNVBO.Prefill;
      mNVBO.SetFieldValueAsString('DocQueue_ID','1I00000101');
      mNVBO.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
      mNVBO.SetFieldValueAsInteger('TradeType',mBO.GetFieldValueAsInteger('TradeType'));
      mNVBO.SetFieldValueAsString('Country_ID',mBO.GetFieldValueAsString('Country_ID'));
      mNVBO.SetFieldValueAsString('Currency_ID',mBO.GetFieldValueAsString('Currency_ID'));
      //mNVBO.SetFieldValueAsFloat('CurrRate',mBO.SetFieldValueAsFloat('CurrRate'));
      mNVBO.SetFieldValueAsString('DealerCategory_ID',mBO.GetFieldValueAsString('DealerCategory_ID'));
      mNVBO.SetFieldValueAsFloat('DealerDiscount',mBO.GetFieldValueAsFloat('DealerDiscount'));
      mNVBO.SetFieldValueAsInteger('DealerDiscountKind',mBO.GetFieldValueAsInteger('DealerDiscountKind'));
      mNVBO.SetFieldValueAsBoolean('IsFinancialDiscount', mBO.GetFieldValueAsBoolean('IsFinancialDiscount'));
      mNVBO.SetFieldValueAsBoolean('IsRowDiscount', mBO.GetFieldValueAsBoolean('IsRowDiscount'));
      mNVBO.SetFieldValueAsBoolean('FrozenDiscounts', mBO.GetFieldValueAsBoolean('FrozenDiscounts'));
      mNVBO.SetFieldValueAsFloat('DocumentDiscount',mBO.GetFieldValueAsFloat('DocumentDiscount'));
      mNVBO.SetFieldValueAsString('Description',mBO.GetFieldValueAsString('Description'));
      mNVBO.SetFieldValueAsString('ExternalNumber',mBO.GetFieldValueAsString('ExternalNumber'));
      mNVBO.SetFieldValueAsString('PaymentType_ID',mBO.GetFieldValueAsString('PaymentType_ID'));
      mNVBO.SetFieldValueAsString('TransportationType_ID',mBO.GetFieldValueAsString('TransportationType_ID'));
      mNVBO.SetFieldValueAsString('X_TechSpec',mBO.GetFieldValueAsString('X_TechSpec'));
      mNVRows:= mNVBO.GetLoadedCollectionMonikerForFieldCode(mNVBO.GetFieldCode('Rows'));
      mRows:= mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
      for i:= 0 to mRows.Count -1 do begin
        mNVBORow:= mNVRows.AddNewObject;
        mBORow:= mRows.BusinessObject[i];
        mNVBORow.SetFieldValueAsInteger('PosIndex', mBORow.GetFieldValueAsInteger('PosIndex'));
        mNVBORow.SetFieldValueAsInteger('RowType', mBORow.GetFieldValueAsInteger('RowType'));
        mNVBORow.SetFieldValueAsString('Store_ID', mBORow.GetFieldValueAsString('Store_ID'));
        mNVBORow.SetFieldValueAsString('StoreCard_ID', mBORow.GetFieldValueAsString('StoreCard_ID'));
        mNVBORow.SetFieldValueAsFloat('Quantity', mBORow.GetFieldValueAsFloat('Quantity'));
        mNVBORow.SetFieldValueAsString('QUnit', mBORow.GetFieldValueAsString('QUnit'));
        mNVBORow.SetFieldValueAsFloat('UnitPrice', mBORow.GetFieldValueAsFloat('UnitPrice'));
        mNVBORow.SetFieldValueAsString('VATRate_ID', mBORow.GetFieldValueAsString('VATRate_ID'));
        //mNVBORow.SetFieldValueAsString('IncomeType_ID', mBORow.GetFieldValueAsString('IncomeType_ID'));
        mNVBORow.SetFieldValueAsString('Division_ID', mBORow.GetFieldValueAsString('Division_ID'));
        mNVBORow.SetFieldValueAsString('BusOrder_ID', mBORow.GetFieldValueAsString('BusOrder_ID'));
        mNVBORow.SetFieldValueAsString('BusTransaction_ID', mBORow.GetFieldValueAsString('BusTransaction_ID'));
        mNVBORow.SetFieldValueAsString('BusProject_ID', mBORow.GetFieldValueAsString('BusProject_ID'));
        mNVBORow.SetFieldValueAsString('Text', mBORow.GetFieldValueAsString('Text'));
        mNVBORow.SetFieldValueAsFloat('DeliveredQuantity', mBORow.GetFieldValueAsFloat('DeliveredQuantity'));
      end;

      mNVBO.save;
      mOffer_ID:=mNVBO.OID;
      if not NxIsEmptyOID(mOffer_ID) then begin
                TDynSIteForm(mSite).ActiveDataSet.RefreshAndRestoreLastSelectedItem;
                mSite.ShowSite('O1C4ERBIVNIOT4WASH5MYY14CK', False, 'QueryByUserDynSQLCondition;A.ID='+QuotedStr(mOffer_ID));
      end;
    end;
  end;
end;

begin
end.