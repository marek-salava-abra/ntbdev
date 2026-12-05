procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mTargetStore, mTargetOwner: String;
  mHeaderAbroad, mStoreInAbroad: Boolean;
  mOwner, mCountry, mParentBO: TNxCustomBusinessObject;
  mCountry_ID, mCountryCode, mDQParent, mStoreParent: String;
  mEURows: TNxCustomBusinessMonikerCollection;
begin
  try
    if ((AFieldCode = Self.GetFieldCode('PlannedReverseDocumentStore_ID')) or
        (AFieldCode = Self.GetFieldCode('Firm_ID')) or
        (AFieldCode = Self.GetFieldCode('FirmOffice_ID'))) then begin

      if AValue.AsString <> AOriginalValue.AsString then begin
        mTargetStore:=self.GetFieldValueAsString('PlannedReverseDocumentStore_ID');
        mTargetOwner:=Self.ObjectSpace.SQLSelectFirstAsString(
          'select X_FirmOffice_ID from stores where id = '+QuotedStr(mTargetStore)+' and x_firmoffice_id <> ''0000000000'''
        ,'29W1000101');

        if ((not NxIsEmptyOID(mTargetStore)) and (not NxIsEmptyOID(mTargetOwner))) then begin
          mHeaderAbroad:=False;
          mStoreInAbroad:=False;

          mOwner:=self.ObjectSpace.CreateObject(Class_FirmOffice);
          mOwner.Load(mTargetOwner,nil);

          if self.GetFieldValueAsString('Firmoffice_id.address_id.countrycode') <> 'CZ' then
          mHeaderAbroad:=True;

          if mOwner.GetFieldValueAsString('address_id.countrycode') <> 'CZ' then mStoreInAbroad:=True;

          if ((mStoreInAbroad = false) and (mHeaderAbroad = True)) then begin
            mCountryCode:=self.GetFieldValueAsString('firmoffice_id.address_id.countrycode');
          end
          else if ((mStoreInAbroad = True) and (mHeaderAbroad = True)) then begin
            mCountryCode:=mOwner.GetFieldValueAsString('address_id.countryCode');
          end;

          mCountry_ID:=self.ObjectSpace.SQLSelectFirstAsString(
            'select id from countries where code = '+QuotedStr(mCountryCode)
          ,'');

          mOwner.Free;

          if ((mHeaderAbroad = False) and (mStoreInAbroad = False)) then begin
            Self.SetFieldValueAsInteger('tradetype', 1);
          end
          else if ((mHeaderAbroad = True) and (mStoreInAbroad = True)) then begin
            mCountry:=self.ObjectSpace.CreateObject(Class_Country);
            mCountry.Load(mCountry_ID, nil);
            mEURows:=mCountry.GetLoadedCollectionMonikerForFieldCode(mCountry.GetFieldCode('Rows'));
            if mEURows.BusinessObject[mEURows.Count - 1].GetFieldValueAsBoolean('EUMember') = True then begin
              Self.SetFieldValueAsInteger('TradeType', 6);
              self.SetFieldValueAsString('Country_ID', mCountry_ID);
              self.SetFieldValueAsString('VATCountry_ID', mCountry_ID);
              self.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
              self.SetFieldValueAsString('IntrastatTransactionType_ID','6101000000');
              Self.SetFieldValueAsInteger('VIESKind', 1);
            end
            else begin
              self.SetFieldValueAsInteger('tradeType', 3);
              self.SetFieldValueAsString('Country_ID', mCountry_ID);
              self.SetFieldValueAsString('VATCountry_ID', mCountry_ID);
              //self.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
              Self.SetFieldValueAsInteger('VIESKind', 1);
            end;
            mCountry.Free;
          end
          else if ((mHeaderAbroad = True) and (mStoreInAbroad = False)) then begin
            mCountry:=self.ObjectSpace.CreateObject(Class_Country);
            mCountry.Load(mCountry_ID, nil);
            mEURows:=mCountry.GetLoadedCollectionMonikerForFieldCode(mCountry.GetFieldCode('Rows'));
            if mEURows.BusinessObject[mEURows.Count - 1].GetFieldValueAsBoolean('EUMember') = True then begin
              Self.SetFieldValueAsInteger('TradeType', 6);
              self.SetFieldValueAsString('Country_ID', mCountry_ID);
              self.SetFieldValueAsString('VATCountry_ID', mCountry_ID);
              self.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
              self.SetFieldValueAsString('IntrastatTransactionType_ID','6001000000');
              Self.SetFieldValueAsInteger('VIESKind', 3);
            end
            else begin
              self.SetFieldValueAsInteger('tradeType', 6);
              self.SetFieldValueAsString('Country_ID', mCountry_ID);
              self.SetFieldValueAsString('VATCountry_ID', mCountry_ID);
              //self.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000');
              Self.SetFieldValueAsInteger('VIESKind', 3);
            end;
            mCountry.Free;
          end;

          // Způsob dopravy intrastat
        end;
      end;
    end
    else if AFieldCode = self.GetFieldCode('X_SplitParent') then begin
      if AValue.AsString <> AOriginalValue.AsString then begin
        if not NxIsEmptyOID(self.GetFieldValueAsString('X_SplitParent')) then begin
          mParentBO:=self.ObjectSpace.CreateObject(Class_OutgoingTransfer);
          mParentBO.Load(self.GetFieldValueAsString('X_SplitParent'), nil);
          mDQParent:=mParentBO.GetFieldValueAsString('PlannedReverseDocumentDocQu_ID');
          mStoreParent:=mParentBO.GetFieldValueAsString('PlannedReverseDocumentStore_ID');
          mParentBO.Free;

          if not NxIsEmptyOID(mDQParent) then begin
            self.SetFieldValueAsString('PlannedReverseDocumentDocQu_ID', mDQParent);
            self.SetFieldValueAsString('PlannedReverseDocumentStore_ID', mStoreParent);
            self.SetFieldValueAsString('X_SplitParent','');
          end;
        end;
      end;
    end;
  except
  end;
end;



{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsString('IntrastatTransportationType_ID', '2000000000');
end;

begin
end.