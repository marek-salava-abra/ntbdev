 uses 'EU.Aabra.Mask.Validace.lib';

{
Umožňuje ovlivnit validaci.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if self.GetFieldValueAsString('Parent_ID.DocQueue_ID')='7B10000101' then begin
      if self.GetFieldValueAsfloat('LocalTAmount')<> 0 then begin
            self.SetFieldValueAsfloat('UnitPrice',0);
            self.SetFieldValueAsfloat('TotalPrice',0);
            self.SetFieldValueAsfloat('TAmountWithoutVAT',0);
            self.SetFieldValueAsfloat('TAmount',0);
            self.SetFieldValueAsfloat('LocalTAmountWithoutVAT',0);
            self.SetFieldValueAsfloat('LocalTAmount',0);
      end;
  end;
end;



begin
end.