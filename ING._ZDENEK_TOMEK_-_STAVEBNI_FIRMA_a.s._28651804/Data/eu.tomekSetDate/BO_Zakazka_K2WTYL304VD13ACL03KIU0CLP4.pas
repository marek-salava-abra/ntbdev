{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.getfieldcode('U_DSP_DATUM_PLAT_LHUTA')) or (AFieldCode=self.getfieldcode('U_DSP_7_PL')) then begin
     if (self.GetFieldValueAsInteger('U_DSP_DATUM_PLAT_LHUTA')>0) and (self.GetFieldValueAsDateTime('U_DSP_7_PL')>0) then begin
       if self.GetFieldValueAsInteger('U_DSP_DATUM_PLAT_LHUTA')=24 then self.SetFieldValueAsDateTime('U_DSP_7_SK',self.GetFieldValueAsDateTime('U_DSP_7_PL')+730)
        else self.SetFieldValueAsDateTime('U_DSP_7_SK',self.GetFieldValueAsDateTime('U_DSP_7_PL')+(self.GetFieldValueAsInteger('U_DSP_DATUM_PLAT_LHUTA')*30))


     end;
     if (self.GetFieldValueAsInteger('U_DSP_DATUM_PLAT_LHUTA')=0) or (self.GetFieldValueAsDateTime('U_DSP_7_PL')=0) then begin
        self.SetFieldValueAsDateTime('U_DSP_7_SK',0);


     end;
  end;
  if (AFieldCode=self.getfieldcode('U_DEM_DATUM_PLAT_LHUTA')) or (AFieldCode=self.getfieldcode('U_DEM_7_PL')) then begin
     if (self.GetFieldValueAsInteger('U_DEM_DATUM_PLAT_LHUTA')>0) and (self.GetFieldValueAsDateTime('U_DEM_7_PL')>0) then begin
       if self.GetFieldValueAsInteger('U_DEM_DATUM_PLAT_LHUTA')=24 then self.SetFieldValueAsDateTime('U_DEM_7_SK',self.GetFieldValueAsDateTime('U_DEM_7_PL')+730)
        else self.SetFieldValueAsDateTime('U_DEM_7_SK',self.GetFieldValueAsDateTime('U_DEM_7_PL')+(self.GetFieldValueAsInteger('U_DEM_DATUM_PLAT_LHUTA')*30))


     end;
     if (self.GetFieldValueAsInteger('U_DEM_DATUM_PLAT_LHUTA')=0) or (self.GetFieldValueAsDateTime('U_DEM_7_PL')=0) then begin
        self.SetFieldValueAsDateTime('U_DEM_7_SK',0);


     end;
  end;
  if (AFieldCode=self.getfieldcode('U_DUR_DATUM_PLAT_LHUTA')) or (AFieldCode=self.getfieldcode('U_DUR_7_PL')) then begin
     if (self.GetFieldValueAsInteger('U_DUR_DATUM_PLAT_LHUTA')>0) and (self.GetFieldValueAsDateTime('U_DUR_7_PL')>0) then begin
       if self.GetFieldValueAsInteger('U_DUR_DATUM_PLAT_LHUTA')=24 then self.SetFieldValueAsDateTime('U_DUR_7_SK',self.GetFieldValueAsDateTime('U_DUR_7_PL')+730)
        else self.SetFieldValueAsDateTime('U_DUR_7_SK',self.GetFieldValueAsDateTime('U_DUR_7_PL')+(self.GetFieldValueAsInteger('U_DUR_DATUM_PLAT_LHUTA')*30))


     end;
     if (self.GetFieldValueAsInteger('U_DUR_DATUM_PLAT_LHUTA')=0) or (self.GetFieldValueAsDateTime('U_DUR_7_PL')=0) then begin
        self.SetFieldValueAsDateTime('U_DUR_7_SK',0);


     end;
  end;
end;

begin
end.