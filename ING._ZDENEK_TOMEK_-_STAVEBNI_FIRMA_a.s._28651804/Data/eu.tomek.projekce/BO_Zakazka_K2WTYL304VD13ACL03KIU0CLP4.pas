{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('X_Pred_zisk_Procento')) or
     (AFieldCode=self.GetFieldCode('X_Ing_Cinnost_procento')) or
     (AFieldCode=self.GetFieldCode('X_Subdodavky_procento')) or
     (AFieldCode=self.GetFieldCode('X_Hod_Sazba'))   then begin
   self.SetFieldValueAsFloat('X_Cena_dila',GetCenaDila(self.ObjectSpace,self.OID));

   self.SetFieldValueAsFloat('X_Pred_zisk_castka',(self.getFieldValueAsFloat('X_Pred_zisk_procento')/100)*self.GetFieldValueAsFloat('X_Cena_Dila'));
   self.SetFieldValueAsFloat('X_Ing_Cinnost_castka',(self.getFieldValueAsFloat('X_Ing_Cinnost_procento')/100)*self.GetFieldValueAsFloat('X_Cena_Dila'));
   self.SetFieldValueAsFloat('X_Subdodavky_castka',(self.getFieldValueAsFloat('X_Subdodavky_procento')/100)*self.GetFieldValueAsFloat('X_Cena_Dila'));
   self.SetFieldValueAsFloat('X_Naklady_castka',self.GetFieldValueAsFloat('X_Cena_Dila')-self.GetFieldValueAsFloat('X_Pred_zisk_castka')-self.GetFieldValueAsFloat('X_Ing_Cinnost_castka')-self.GetFieldValueAsFloat('X_Subdodavky_castka'));
   if self.GetFieldValueAsFloat('X_Hod_Sazba')=0 then
   Self.SetFieldValueAsFloat('X_plan_hod', 0) else self.SetFieldValueAsFloat('X_plan_Hod',self.GetFieldValueAsFloat('X_naklady_castka')/self.GetFieldValueAsFloat('X_Hod_Sazba'));
   self.SetFieldValueAsFloat('X_zbyvajici_hodiny',self.GetFieldValueAsFloat('X_plan_hod')-self.GetFieldValueAsFloat('X_odprac_hod'));
  end;
end;

function GetCenaDila(AOS : TNxCustomObjectSpace; aBusOrder_ID : string) : Extended;
const
  cSQL = 'SELECT Sum(PlannedRevenues) FROM BusOrderCheckPoints WHERE Parent_ID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aBusOrder_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

begin
end.