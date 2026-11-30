
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if Self.GetFieldValueAsFloat('Quantity') = 0 then exit;

  if AFieldCode = Self.GetFieldCode('X_PlanPrice') then
  begin
    Self.SetFieldValueAsInteger('CostPriceSourceType',1);
    Self.SetFieldValueAsFloat('CostPrice' , AValue.AsFloat / Self.GetFieldValueAsFloat('Quantity'));
    if ((Self.GetFieldValueAsFloat('CostPrice') < 0.01) and (AValue.AsFloat  > 0)) then
    begin
      Self.SetFieldValueAsFloat('X_PlanPrice',  Self.GetFieldValueAsFloat('Quantity') * 0.01 );
      Self.SetFieldValueAsFloat('CostPrice' , 0.01);
    end;
  end;
  if AFieldCode = Self.GetFieldCode('Quantity') then
    Self.SetFieldValueAsFloat('X_PlanPrice' , AValue.AsFloat * Self.GetFieldValueAsFloat('CostPrice'));


end;

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  If Self.DifferentFromOriginal_1('X_PlanFirm_ID') or Self.DifferentFromOriginal_1('X_PlanPrice') then
  begin
     Self.SetfieldValueAsString('X_PlanPriceUser_ID', NxGetActualUserID_1(Self));
     Self.SetFieldValueAsDateTime('X_PlanPriceDate', now());
  end;
end;






begin
end.