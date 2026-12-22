{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if ((AFieldCode=self.GetFieldCode('U_delka_rezu')) or
      (AFieldCode=self.GetFieldCode('U_marze_rez')) or
      (AFieldCode=self.GetFieldCode('U_sazba_rez')) or
      (AFieldCode=self.GetFieldCode('U_hmotnost')) or
      (AFieldCode=self.GetFieldCode('U_marze_kg')) or
      (AFieldCode=self.GetFieldCode('U_sazba_kg')) or
      (AFieldCode=self.GetFieldCode('U_sazba_ohyb')) or
      (AFieldCode=self.GetFieldCode('U_marze_ohyb')) or
      (AFieldCode=self.GetFieldCode('U_pocet_ohyb')) or
      (AFieldCode=self.GetFieldCode('U_Sazba_vrt')) or
      (AFieldCode=self.GetFieldCode('U_marze_vrt')) or
      (AFieldCode=self.GetFieldCode('U_pocet_vrt'))or
      (AFieldCode=self.GetFieldCode('U_Sazba_plyn')) or
      (AFieldCode=self.GetFieldCode('U_marze_plyn')) or
      (AFieldCode=self.GetFieldCode('U_spotreba_plyn')) or
      (AFieldCode=self.GetFieldCode('U_odjehleni_Sazba')) or
      (AFieldCode=self.GetFieldCode('U_odjehleni_marze')) or
      (AFieldCode=self.GetFieldCode('U_odjehleni_delka'))) and not(AValue.AsFloat=AOriginalValue.AsFloat) then begin
    self.SetFieldValueAsFloat('CostPrice',
     self.GetFieldValueAsFloat('U_odjehleni_delka')*self.GetFieldValueAsFloat('U_odjehleni_sazba')+
     self.GetFieldValueAsFloat('U_hmotnost')*self.GetFieldValueAsFloat('U_sazba_kg')+
     self.GetFieldValueAsFloat('U_delka_rezu')*(self.GetFieldValueAsFloat('U_sazba_rez')/3600)+
     self.GetFieldValueAsFloat('U_pocet_ohyb')*self.GetFieldValueAsFloat('U_sazba_ohyb')+
     self.GetFieldValueAsFloat('U_pocet_vrt')*self.GetFieldValueAsFloat('U_sazba_vrt')+
     (self.GetFieldValueAsFloat('U_Spotreba_plyn')*self.GetFieldValueAsFloat('U_Sazba_plyn')/3600)*(self.GetFieldValueAsFloat('U_delka_rezu'))
     );
    self.SetFieldValueAsFloat('UnitPrice',
    ((self.GetFieldValueAsFloat('U_odjehleni_delka')*self.GetFieldValueAsFloat('U_odjehleni_sazba'))*(self.GetFieldValueAsFloat('U_odjehleni_marze')/100))+
    ((self.GetFieldValueAsFloat('U_hmotnost')*self.GetFieldValueAsFloat('U_sazba_kg'))*(self.GetFieldValueAsFloat('U_marze_kg')/100))+
    (((self.GetFieldValueAsFloat('U_delka_rezu')*(self.GetFieldValueAsFloat('U_sazba_rez')/3600)))*(self.GetFieldValueAsFloat('U_marze_rez')/100))+
    ((self.GetFieldValueAsFloat('U_pocet_ohyb')*self.GetFieldValueAsFloat('U_sazba_ohyb'))*(self.GetFieldValueAsFloat('U_marze_ohyb')/100))+
    ((self.GetFieldValueAsFloat('U_pocet_vrt')*self.GetFieldValueAsFloat('U_sazba_vrt'))*(self.GetFieldValueAsFloat('U_marze_vrt')/100))+
    (((self.GetFieldValueAsFloat('U_Spotreba_plyn')*self.GetFieldValueAsFloat('U_Sazba_plyn')/3600)*(self.GetFieldValueAsFloat('U_delka_rezu')))*(self.GetFieldValueAsFloat('U_marze_plyn')/100))
    );

  end;
end;

begin
end.