{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID'))) then begin
      if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.VATCountry_ID'))) then begin
        if not(self.GetFieldValueAsString('Firm_ID.VATCountry_ID.Code')='CZ') then begin
          self.SetFieldValueAsInteger('TradeType',2);
          self.SetFieldValueAsString('Country_ID',self.GetFieldValueAsString('Firm_ID.VATCountry_ID'));
        end else begin
          self.SetFieldValueAsInteger('TradeType',1);
          self.SetFieldValueAsString('Country_ID',self.GetFieldValueAsString('Firm_ID.VATCountry_ID'));
        end;
      end else begin
          self.SetFieldValueAsInteger('TradeType',1);
          self.SetFieldValueAsString('Country_ID','00000CZ000');
      end;
    end;
  end;
end;

begin
end.