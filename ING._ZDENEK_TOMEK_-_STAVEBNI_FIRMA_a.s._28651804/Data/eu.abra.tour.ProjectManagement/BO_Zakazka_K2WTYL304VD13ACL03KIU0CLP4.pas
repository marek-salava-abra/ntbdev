 uses 'eu.abra.tour.ProjectManagement.Lib';

 {
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var mBO : TNxCustomBusinessObject;
    mList : TStringList;
begin
  if(( Self.GetFieldValueAsInteger('X_Type') = 0) and
     (not NxIsEmptyOID(Self.GetFieldValueAsString('Parent_ID'))))
  then
  try
    mBO := Self.ObjectSpace.CreateObject(Class_BusOrder);
    mList := TStringList.Create();
    Self.ObjectSpace.SQLSelect('select id from busorders where parent_id = ' + quotedStr(Self.OID) + ' and hidden = ''N'' and x_type = 1 ', mList);
    if mList.Count = 0 then
    begin
      mBO := Self.Clone ;
      mBO.SetFieldValueAsString('Parent_ID', Self.OID);
      mBO.SetFieldValueAsInteger('X_Type',1);
    end
    else
      mBO.Load(mList[0], nil);

    mBO.SetFieldValueAsString('Division_ID', Self.GetFieldValueAsString('Division_ID'));
    mBO.SetFieldValueAsString('Code', Self.GetFieldValueAsString('Code')+ '-0');
    mBO.SetFieldValueAsString('Name', Self.GetFieldValueAsString('Name') + '/SML');
    mBO.SetFieldValueAsString('X_Path', Self.GetFieldValueAsString('X_Path'));
  //  mBO.SetFieldValueAsInteger('Status',1);
    mBO.SetFieldValueAsDateTime('Date$DATE', Self.GetFieldValueAsDateTime('date$DATE'));
    mBO.SetFieldValueAsDateTime('PlannedEndDate$DATE', Self.GetFieldValueAsDateTime('PlannedEndDate$DATE'));
  // TODO
    mBO.SetFieldValueAsFloat('X_PlanRevenues', Self.GetFieldValueAsFloat('X_TempPlanRevenues'));
    mBO.SetFieldValueAsString('MasterSolverRole_ID', mBO.GetFieldValueAsString('Parent_ID.MasterSolverRole_ID'));
    mBO.SetFieldValueAsString('X_VATRate_ID', mBO.GetFieldValueAsString('Parent_ID.X_VATRate_ID'));
    mBO.SetFieldValueAsBoolean('X_TransferedVat', mBO.GetFieldValueAsBoolean('Parent_ID.X_TransferedVat'));

    mBO.SetFieldValueAsInteger('ProcessState',mBO.GetFieldValueAsInteger('Parent_ID.ProcessState'));
    mBO.Save;

    // najdeme smlouvu, pokud neni, tak ji zalozime a naklonujeme potrebne info = kod, info, stredisko,  nazev, castku
  finally
    mBO.Free;
    mList.Free;
  end;


end;

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  Case AFieldCode of
    Self.GetFieldCode('X_Type'):  // Typ dokumentu
      If AValue.AsInteger <> AOriginalValue.AsInteger then
        NullFieldsForType(Self,AValue.AsInteger);
        
  Self.GetFieldCode('Division_ID'):  // Rodič - zkontrolovat nastaveni X_Type a případně jej vynulovat
  If AValue.AsString <> AOriginalValue.AsString then
  begin
    if ((Self.GetFieldValueAsString('Division_ID.Code') = '1') or (Self.GetFieldValueAsString('Division_ID.Code') = '3' )) then
    begin
      Self.SetFieldValueAsString('X_VatRate_ID','02100X0000');
      Self.SetFieldValueAsBoolean('X_TransferedVAT', true);
    end;
    if (Self.GetFieldValueAsString('Division_ID.Code') = '2') then
    begin
      Self.SetFieldValueAsString('X_VatRate_ID','02100X0000');
    end;
  end;


  end;

end;





procedure NullFieldsForType(Self : TNxCustomBusinessObject; aType : integer);
begin
  Case AType of
    0: begin
          Self.SetFieldValueAsFloat('X_PlanCost',0);
          Self.SetFieldValueAsFloat('X_Rate',1);
          Self.SetFieldValueAsString('X_Currency','');
          Self.SetFieldValueAsFloat('FixedAmount',0);
          Self.SetFieldValueAsFloat('X_PlanRevenues',0);
    //      Self.SetFieldValueAsString('X_Path','');
        //  Self.SetFieldValueAsString('Parent_ID','');
        end;
     1,2,3:
       begin
         Self.SetFieldValueAsFloat('X_PlanCost',0);
         Self.SetFieldValueAsFloat('X_Rate',1);
         Self.SetFieldValueAsString('X_Currency','');
       end;
  else
    begin
      Self.SetFieldValueAsFloat('X_PlanRevenues',0);
      Self.SetFieldValueAsFloat('FixedAmount',0);
    end;
  end;

end;

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var mCost : real;
begin
//  if ((Self.GetFieldValueAsString('Division_ID.Code') = '1') or (Self.GetFieldValueAsString('Division_ID.Code') = '3' )) then
  if  nxisEmptyOID(Self.getFieldValueAsString('IssuedOffer_ID')) then
  begin
    NullFieldsForType(Self,Self.GetFieldValueAsInteger('X_Type'));
    if Self.GetFieldVAlueAsFloat('X_Rate') = 0 then   Self.SetFieldVAlueAsFloat('X_Rate',1);

    Self.SetFieldValueAsFloat('PlannedCostsOther', Self.GetFieldValueAsFloat('X_PlanCost')* Self.GetFieldVAlueAsFloat('X_Rate'));
    Self.SetFieldValueAsFloat('PlannedCostsTotal', Self.GetFieldValueAsFloat('X_PlanCost')* Self.GetFieldVAlueAsFloat('X_Rate'));
    Self.SetFieldValueAsFloat('FixedAmount', Self.GetFieldValueAsFloat('X_PlanRevenues')* Self.GetFieldVAlueAsFloat('X_Rate'));
    Self.SetFieldValueAsFloat('PlannedRevenuesTotal', Self.GetFieldValueAsFloat('X_PlanRevenues')* Self.GetFieldVAlueAsFloat('X_Rate'));
  end;



end;







{
Umožňuje ovlivnit validaci.
}
{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsFloat('X_Rate',1);
  Self.SetFieldValueAsString('X_Currency', '0000CZK000');
  Self.SetFieldValueAsBoolean('ExtendedControl', True);
  
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var mes : string;
    mHaveParent : boolean;
    mTyp : integer;
begin
  // jedeme jenom pro st5ediska 1 a 3




  mHaveParent := not NxIsEmptyOID(Self.GetFieldValueAsString('Parent_ID'));
  outputDebugString (nxiifstr(mHaveParent, 'Má rodiče', 'Nema rodiče') + IntToStr(Self.GetFieldValueAsInteger('X_Type')));
{
0 - Investorská zakázka
1 -Investor - smlouva
2 - Investor - smlouva - dodatek
3 - investor - zmenový list
4 - Dodavatel - slovní domluva
5 - Dodavatel - objednávka
6 - Dodavatel - smlouva
7 - Dodavatel - smlouva - dodatek
8 - Dodavatel - zmenový list
}
  mes :='';
   Case Self.GetFieldValueAsInteger('X_Type') of
     0: begin
          if not mHaveParent then mes := 'Smlouva s investorem musí mít nadřízenou hlavní zakázku střediska.'
          else
            if not NxIsEmptyOID(Self.GetFieldValueAsString('Parent_ID.Parent_ID'))
            then
              mes := 'Smlouva s investorem musí mít nadřízenou hlavní zakázku střediska.';
        end;
     1,2,3 :
     if not mHaveParent then mes := 'Výnosové smlouvy s investorem musí mít nadřazenou zakázku typu Investorská zakázka.'
     else
     begin
       mTyp := NxEvalObjectExprAsInteger(Self,'Parent_ID.X_Type');
       if mTyp <> 0 then mes := 'výnosové smlouvy s investorem musí mít nadřazenou zakázku typu Investorská zakázka.';
     end;
     4,5,6,7,8:
     if not mHaveParent then mes := 'Dodavatelské typy zakázek musí mít nadřazenou výnosovou zakázku s investorem (smlouva/dodatek/změnový list).'
     else
     begin
       mTyp := NxEvalObjectExprAsInteger(Self,'PArent_ID.X_Type');
       if ((mTyp <>1 )and(mTyp <>2 )and(mTyp <>3 )) then
         mes := 'Dodavatelské typy zakázek musí mít nadřazenou výnosovou zakázku s investorem (smlouva/dodatek/změnový list).';
     end;
   end;

  if mes<> '' then
  begin
    AResult := False;
    OutputDebugString(mes);
    Self.AddValidateError(Self.GetFieldCode('X_Type'), mes);
  end
  else
    if ((Self.GetFieldValueAsInteger('X_Type') > 0) and (Self.GetFieldValueAsInteger('X_Type') < 4)) then
      Self.SetFieldValueAsInteger('InvoicingType',3);

 if Self.GetFieldValueAsInteger('X_Type') < 4 then
  begin
    if NxIsEmptyOID(Self.getFieldValueAsString('MasterSolverRole_ID')) then
    begin
      AResult := false;
      Self.AddValidateError(Self.GetFieldCode('MasterSolverRole_ID'),'Nutno vyplnit roli řešitele.');
    end;
    if NxIsEmptyOID(Self.getFieldValueAsString('X_VatRate_ID')) then
    begin
      AResult := false;
      Self.AddValidateError(Self.GetFieldCode('X_VatRate_ID'),'Nutno vyplnit sazbu DPH.');
    end;


  end;


end;

begin


end.