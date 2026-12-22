{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
 if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
  if (AFieldCode=Self.GetFieldCode('Firm_ID')) and not(Avalue.AsString=AOriginalValue.AsString) then begin
    if NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID')) then begin
      self.SetFieldValueAsInteger('TradeType',1);
    end else begin
     if not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.VATCountry_ID'))) then begin
       if not(self.GetFieldValueAsString('Firm_ID.VATCountry_ID')='00000CZ000') then begin
         self.SetFieldValueAsInteger('TradeType',2);
         self.SetFieldValueAsString('Country_ID',self.GetFieldValueAsString('Firm_ID.VATCountry_ID'));
         self.SetFieldValueAsString('VATCountry_ID','00000CZ000');
       end else begin
         self.SetFieldValueAsInteger('TradeType',1);
       end;
     end;
    end;
  end;
 end;
end;

begin
end.