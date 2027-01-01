{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
{
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mOptimalQty, mUnitQty, mMod : extended;
begin
  if (AFieldCode = Self.GetFieldCode('UnitQuantity')) and (AValue.AsFloat <> AOriginalValue.AsFloat) and (Self.GetFieldValueAsFloat('StoreCard_ID.X_OptimalQty') > 0) then begin
    mOptimalQty := Self.GetFieldValueAsFloat('StoreCard_ID.X_OptimalQty');
    mUnitQty := Self.GetFieldValueAsFloat('UnitQuantity');
    mMod := mUnitQty mod mOptimalQty;
    ShowMessage(FloatToStr(mMod));
    if (mMod > 0) and (mMod < mUnitQty) then
      Self.SetFieldValueAsFloat('UnitQuantity', mOptimalQty);
  end;

end;
}
{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mOptimalQty, mUnitQty, mMod : extended;
begin
 if osNew in Self.State then begin
  mOptimalQty := Self.GetFieldValueAsFloat('StoreCard_ID.X_OptimalQty');
  if mOptimalQty>0 then begin
  mUnitQty := Self.GetFieldValueAsFloat('UnitQuantity');
  mMod := mUnitQty mod mOptimalQty;
  if (mMod > 0) and (mMod < mUnitQty) then
   if NxMessageBox('Dotaz', 'Přejete si nastavit optimální množství na  '+FloatToStr(mUnitQty - mMod + mOptimalQty)+' ?', mdConfirm, mdbYesNo, 0, 0, False, nil)=mrYes then begin
     Self.SetFieldValueAsFloat('UnitQuantity', mUnitQty - mMod + mOptimalQty);
     self.SetFieldValueAsFloat('CorrectedQuantity', mUnitQty - mMod + mOptimalQty);
   end;
  if mUnitQty < mOptimalQty then begin
    if NxMessageBox('Dotaz', 'Přejete si nastavit optimální množství na  '+FloatToStr(mOptimalQty)+' ?', mdConfirm, mdbYesNo, 0, 0, False, nil)=mrYes then begin
     Self.SetFieldValueAsFloat('UnitQuantity', mOptimalQty);
     Self.SetFieldValueAsFloat('CorrectedQuantity', mOptimalQty);
    end;
  end;
 end;
 end;
end;

begin
end.