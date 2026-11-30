uses 'eu.abra.tour.ProjectManagement.Lib';






{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
// slouží pro zobrazení staveb přiřazených zakazce
procedure _FillRollInitParams_Hook(Self: TNxCustomBusinessObject; AFieldCode: integer; AParams: TNxParameters);
var mIndex : integer;
begin
  if AFieldCode = Self.GetFieldCode('X_Building_ID') then
    AParams.GetOrCreateParam(dtString, '_Allowed', pkInput).AsString := GetAllowedBuildingValues(Self.ObjectSpace,Self.GetFieldValueAsString('BusOrder_ID.Parent_ID') );

end;



{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var mOrderID : string;
begin
  if Self.GetFieldValueAsString('ActivityArea_ID.Code') = 'R' then
  begin
    NewRelation(Self.ObjectSpace,1270, Self.OID, Self.GetFieldValueAsString('X_IssuedOffer_ID'));
    mOrderID :=  GetFirstSQLResult('select parent_id from issuedorders2 where busorder_id = ' + QuotedStr(Self.GetFieldValueAsString('BusOrder_ID')),Self.ObjectSpace,'');
    if not NxIsEmptyOID(mOrderID) then
      NewRelation(Self.ObjectSpace,1230, Self.OID,mOrderID)
    else
      RaiseException('Zakázka '+Self.GetFieldValueAsString('BusOrder_ID.Code')+'nemá existující objednávku vydanou. Záznam nelze uložit.');

  end;

end;

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var mID : string;
    mBOOfferRow :TNxCustomBusinessObject;
begin
  if Self.GetFieldValueAsString('ActivityArea_ID.Code') <> 'R' then exit;

  if AFieldCode = Self.GetFieldCode('X_Building_ID') then
  begin
    if not (NxIsEmptyOID(aValue.AsString)) then
    begin
      Self.SetFieldValueAsString('X_IssuedOffer_ID', Self.GetFieldValueAsString('X_Building_ID.X_BusOrder_ID.IssuedOffer_ID'));
      Self.SetFieldValueAsString('X_IssuedOfferDoc', Self.GetFieldValueAsString('X_Building_ID.X_BusOrder_ID.IssuedOffer_ID.DisplayName'));
      Self.SetFieldValueAsString('Division_ID', Self.GetFieldValueAsString('X_Building_ID.X_BusOrder_ID.Division_ID'));
      Self.SetFieldValueAsString('SolverRole_ID', Self.GetFieldValueAsString('X_Building_ID.X_BusOrder_ID.MasterSolverRole_ID'));
    End
    else
    begin
      Self.SetFieldValueAsString('X_IssuedOffer_ID','0000000000');
      Self.SetFieldValueAsString('X_IssuedOfferDoc', '');
    end;
    if AValue.AsString <> AOriginalValue.AsString then
    begin
      Self.SetFieldValueAsString('X_IssuedOfferTextRelation','');
      Self.SetFieldValueAsString('X_IssuedOfferRowCode','');
      Self.SetFieldValueAsString('X_IssuedOfferRow_ID','0000000000');
    end;
  end;

  if ((AFieldCode = Self.GetFieldCode('X_Quantity')) or (AFieldCode = Self.GetFieldCode('X_UnitPrice'))) then
    Self.SetFieldValueAsFloat('X_TotalPrice', NxEvalObjectExprAsFloatDef(Self, 'X_Quantity * X_UnitPrice',0));

  if AFieldCode = Self.GetFieldCode('BusOrder_ID') then
    Self.SetFieldValueAsString('Firm_ID', Self.GetFieldValueAsString('BusOrder_ID.Firm_ID'));

  if AFieldCode = Self.GetFieldCode('X_IssuedOfferTextRelation') then
  begin
    if (aValue.AsString <> '') then
    begin
      mID := GetFirstSQLResult('select id from issuedoffers2 where parent_id = '+quotedStr(Self.GetFieldValueAsString('X_IssuedOffer_ID')) +
            ' and x_code starting  '+ quotedStr(aValue.AsString) +
            ' and X_Building_ID = '+ QuotedStr(Self.GetFieldValueAsString('X_Building_ID')), Self.ObjectSpace,'0000000000'  );

      if (mID <> Self.GetFieldValueAsString('X_IssuedOfferRow_ID')) then
      begin
         Self.SetFieldValueAsString('X_IssuedOfferRow_ID',mID);
         try
           mBOOfferRow := Self.ObjectSpace.CreateObject(Class_IssuedOfferRow);
           mBOOfferRow.Load(mID, nil);
           Self.SetFieldValueAsString('X_IssuedOfferRowCode',mBOOfferRow.GetFieldValueAsString('X_Code'));
           Self.SetFieldValueAsString('X_KrosCategory_ID',mBOOfferRow.GetFieldValueAsString('X_KrosCategory_ID'));
           Self.SetFieldValueAsString('Subject',trim( mBOOfferRow.GetFieldValueAsString('Text')));
           Self.SetFieldValueAsString('Description', mBOOfferRow.GetFieldValueAsString('X_PoznamkavelkaN'));
           Self.SetFieldValueAsString('X_QUnit', mBOOfferRow.GetFieldValueAsString('QUnit'));
           Self.SetFieldValueAsFloat('X_Quantity', mBOOfferRow.GetFieldValueAsFloat('Quantity'));
           Self.SetFieldValueAsFloat('X_UnitPrice', mBOOfferRow.GetFieldValueAsFloat('UnitPrice') );
         finally
           mBOOfferRow.Free;
         end;
      end;
    End
    else
      Self.SetFieldValueAsString('X_IssuedOfferRow_ID','0000000000');

  end;
end;



{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if Self.GetFieldValueAsString('ActivityArea_ID.Code') = 'R' then
  begin
    if Self.GetfieldValueAsInteger('BusOrder_ID.X_Type') <4 then
    begin
      aResult := false;
      Self.AddValidateError(Self.GetFieldCode('BusOrder_ID'),'Není vybrán dodavatelský typ zakázky = obejdnávky / smlouvy s dodavatelem.');
    end;
  end;
end;




begin
end.