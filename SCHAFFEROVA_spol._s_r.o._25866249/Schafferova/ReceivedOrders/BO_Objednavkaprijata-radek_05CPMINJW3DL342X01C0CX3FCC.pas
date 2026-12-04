{

Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.

}

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);

var

  gBlock: Boolean = False;

var

  mORow: TNxRowBusinessObject;

  mO: TNxHeaderBusinessObject;

  b: Boolean;

begin

  if gBlock then

    exit;

  gBlock := True;

  try

    if NxCheckBit(Self.InternalState, osLoading) or NxCheckBit(Self.InternalState, osDeleting)  or

      NxCheckBit(Self.InternalState, osDeleting) then

      exit;

    if AFieldCode in [Self.GetFieldCode('DiscountsExcluded')] then begin

      mORow := TNxRowBusinessObject(Self);

      b := mORow.GetFieldValueAsBoolean('DiscountsExcluded');

      mORow.SetFieldValueAsBoolean('DealerDiscountExcluded', b);

      mORow.SetFieldValueAsBoolean('DocumentDiscountExcluded', b);

      mORow.SetFieldValueAsBoolean('FinancialDiscountExcluded', b);

      mORow.SetFieldValueAsBoolean('IndividualDiscountExcluded', b);

      mORow.SetFieldValueAsBoolean('QuantityDiscountExcluded', b);

    end;

  finally

    gBlock := False;

  end;

end;



begin

end.

