uses 'eu.abra.tour.ProjectManagement.Lib';




procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var mBO :  TNxCustomBusinessObject;
begin
  mBO := Self.ObjectSpace.CreateObject(class_BusOrder);
  if not NxIsEmptyOID( Self.GetFieldValueAsString('X_OrderBusOrder_ID')) then
  try
    mBO.Load(Self.GetFieldValueAsString('X_OrderBusOrder_ID'),nil);
    mBO.SetFieldVAlueAsBoolean('HIDDEN', true);
    mBO.Save;
  finally
    mBO.Free;
    mBO := nil;
  end;
end;


procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);

var i: integer;
    mDataSet : TDataSet;
begin

  Case AFieldCode of
  Self.GetFieldCode('X_MasterBusOrder_ID') :
    If (
        (AValue.AsString <> AOriginalValue.AsString) and
        (not NxIsEmptyOID(AValue.AsString))
       )
    then
    begin
      if (
          ( Self.GetFieldValueAsInteger('X_MasterBusOrder_ID.X_Type')> 3) or
          ( Self.GetFieldValueAsInteger('X_MasterBusOrder_ID.X_Type')= 0)
         )
      then
      begin
        NxMessageBox('Projekt','Vybraná zakázka není investorského typu (smlouva, dodatek, změnový list), hodnota byla vrácena na původní zakázku.', mdWarning,mdbOK,0,nil,false, fSite);
        Self.SetFieldValueAsString('X_MasterBusOrder_ID', AOriginalValue.AsString);
      End
      else
      begin
        // kontrola zda neni vazba na rozpočet, pokud ano, raise exception na chybu , jinak povolit.
        if not NxIsEmptyOID( GetFirstSQLResult('select max (ID) from crmactivities where busorder_id = ' +QuotedStr(Self.GetFieldValueAsString('X_OrderBusOrder_ID')) ,Self.ObjectSpace,'')) then
          NxMessageBox('Projekt','Na objednávku je napojeno čerpání rozpočtu. Musíte jej před změnou nadřízené zakázky zrušit.', mdWarning,mdbOK,0,nil,false, fSite);

        Self.SetFieldValueAsString('X_Address', Self.GetFieldValueAsString('X_MasterBusOrder_ID.X_Destination'));
      { komentováno dle ZP-6651/2020
        Self.SetFieldValueAsString('X_OrderBusOrder_ID', '0000000000');

        for i := 0 to TNxHeaderBusinessObject(Self).Rows.Count -1 do
          TNxHeaderBusinessObject(Self).Rows.BusinessObject[i].SetFieldValueAsString('BusOrder_ID','0000000000');
         // pokud mame ukayatel, tak obcerstvime dataset
        if (GlobParams.ParamExist('IODatasetPointer') and (TNxHeaderBusinessObject(Self).Rows.Count > 0)) then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('IODatasetPointer').AsInteger);
          if mDataSet <> nil then mDataSet.Resync(0);
        end;
        }
      end;
    end;

  Self.GetFieldCode('X_OrderBusOrder_ID') :
     If (
          (AValue.AsString <> AOriginalValue.AsString) and
          (not NxIsEmptyOID(AValue.AsString)) and
          (Self.GetFieldValueAsInteger('X_OrderBusOrder_ID.X_Type')< 4)
         )
     then
     begin
       NxMessageBox('Projekt','Vybraná zakázka není dodavatelského typu, hodnota byla vrácena na původní zakázku.', mdWarning,mdbOK,0,nil,false, fSite);
       Self.SetFieldValueAsString('X_OrderBusOrder_ID', AOriginalValue.AsString);
     end;

  Self.GetFieldCode('DocQueue_ID') :
    SetLocalLimitPrice(Self);

  end;

end;

{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
var mBO : TNxHeaderBusinessObject;
    mBOR : TNxCustomBusinessObject;
begin
  //Self.SetFieldValueAsInteger('X_Status',1);
  mBO := TNxHeaderBusinessObject(Self) ;
  mBO.SetFieldValueAsBoolean('WithPrices',true);
  mBO.SetFieldValueAsBoolean('PricesWithVAT',false);
  mBOR := mBO.Rows.AddNewObject;
  mBOR.Prefill;


  if not NxIsEmptyOID(Self.GetFieldValueAsString('DocQueue_ID')) then SetLocalLimitPrice(Self);

  PrefillRow(mBOR);
end;



function GetDateAllowed(Self:TNxCustomBusinessObject):integer;
var mBOUser: TNxCustomBusinessObject;
    mBOUserID : string;

begin
  mBOUser := Self.ObjectSPace.CreateObject(Class_SecurityUser);
  try
    mBOUser.Load(NxGetActualUserID_1(Self),nil);
    result := mBOUser.GetFieldValueAsInteger('X_AllowedBackDays');
  finally
    mBOUser.Free;
    mBOUser := nil;
  end;

end;

{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
doplni projekt
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var mBO, mBORow : TNxCustomBusinessObject;
     mHBO : TNxHeaderBusinessObject;
     i : integer;
begin
  mHBO := TNXHEaderBusinessObject(Self);
  if mHBO.Rows.Count = 0 then exit;
  if Self.GetFieldValueAsInteger('DocQueue_ID.X_OrderType') > 0 then
  Try
    mBO := Self.ObjectSpace.CreateObject(Class_BusOrder);
    If NxIsEmptyOID(Self.GetFieldValueAsString('X_OrderBusOrder_ID')) then
    begin
      mBO.New;
      mBO.Prefill;
      mBO.SetFieldValueAsInteger('X_Type', Self.GetFieldValueAsInteger('DocQueue_ID.X_OrderType') + 3);
      mBO.SetFieldValueAsString('Division_ID', mHBO.GetFieldValueAsString('X_MasterBusOrder_ID.Division_ID'));
      mBO.SetFieldValueAsString('Parent_ID', mHBO.GetFieldValueAsString('X_MasterBusOrder_ID'));
      mBO.SetFieldValueAsInteger('ProcessState',1);
      mBO.SetFieldValueAsString('MasterSolverRole_ID', mBO.GetFieldValueAsString('Parent_ID.MasterSolverRole_ID'));

    end
    else
      mBO.Load(Self.GetFieldValueAsString('X_OrderBusOrder_ID'),nil);


    mBO.CopyFieldValueFrom(Self,'Firm_ID');
    mBO.SetFieldValueAsString('Parent_ID', mHBO.GetFieldValueAsString('X_MasterBusOrder_ID'));
    if Self.GetFieldValueAsString('DocQueue_ID.Code') = 'OVI' then
      mBO.SetFieldValueAsString('Code',Self.GetFieldValueAsString('X_MasterBusOrder_ID.Parent_ID.Code')+ 'INT')
    else
      mBO.SetFieldValueAsString('Code',Self.GetFieldValueAsString('X_MasterBusOrder_ID.Parent_ID.Code')+ '-'+Self.DisplayName);
    mBORow := mHBO.Rows.FirstBusinessObject;
    for i := 0 to mHBO.Rows.Count-1 do
      if mHBO.Rows.BusinessObject[i].GetFieldValueAsInteger('PosIndex') = 1 then mBORow := mHBO.Rows.BusinessObject[i];

    if (Self.GetFieldValueAsString('Description') = '') then
    begin
      if mBORow.GetFieldValueAsString('X_Text') = '' then
        mBO.SetFieldValueAsString('Name',NxLeft( mBO.GetFieldValueAsString('Code') + ' '+ mBORow.GetFieldValueAsString('Text'),100))
      else
        mBO.SetFieldValueAsString('Name',NxLeft(mBO.GetFieldValueAsString('Code') + ' '+Copy(mBORow.GetFieldValueAsString('X_Text'),1,100),100));
    end
    else
      mBO.SetFieldValueAsString('Name', NxLeft(mBO.GetFieldValueAsString('Code') + ' '+ Self.GetFieldValueAsString('Description'),100));
      

    mBO.SetFieldVAlueAsDateTime('Date$DATE', mHBO.getFieldValueAsDateTime('DocDate$DATE'));
    mBO.SetFieldValueAsDateTime('PlannedEndDate$DATE',  mHBO.getFieldValueAsDateTime('X_Deadline')) ;

    mBO.SetFieldValueAsFloat('X_PlanCost', mHBO.GetFieldValueAsFloat('AmountWithoutVAT'));
    mBO.SetFieldValueAsFloat('X_Rate', mHBO.GetFieldValueAsFloat('CurrRate'));
    mBO.SetFieldValueAsString('X_Currency', mHBO.GetFieldValueAsString('Currency_ID'));
    mBO.SetFieldValueAsInteger('X_DueDay', mHBO.GeTfieldValueAsInteger('X_DueDay'));
    try
      mBO.Save;
    except
      //NxShowSimpleMessage(ExceptionMessage,nil);
      exit;
    end;
    mHBO.SetFieldVAlueAsString('X_OrderBusOrder_ID',mBO.OID );
    
    for i := 0 to mHBO.Rows.Count - 1 do
    begin
      mHBO.Rows.BusinessObject[i].SetFieldValueAsString('BusOrder_ID', mBO.OID);
      mHBO.Rows.BusinessObject[i].SetFieldValueAsDateTime('DeliveryDate$DATE', mHBO.getFieldValueAsDateTime('X_Deadline')) ;
    end;

    
  finally
    mBO.Free;
    mBO := nil;

  end

end;


{
Vyvolává se poté, co se provede na objektu metoda New.
}

procedure New_Hook(Self: TNxCustomBusinessObject);
var i: integer;
begin
 { 20191107 - DEL pro DEBUG
 Self.SetfieldValueAsString('X_OrderBusOrder_ID','0000000000');
  Self.SetfieldValueAsString('X_MasterBusOrder_ID','0000000000');

  for i := 0 to TNxHeaderBusinessObject(Self).Rows.Count -1 do
     TNxHeaderBusinessObject(Self).Rows.BusinessObject[i].SetFieldValueAsString('BusOrder_ID','0000000000');
   }

  SetOrder(Self);
end;




procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var  mPrice : real;
     mProjType : integer;
     mText : string;
begin

  // limit na vzstaveni objednavky zpetne
  if (Self.GetFieldValueAsDateTime('DocDate$DATE')<
    DateOf(Self.GetFieldValueAsDateTime('CreatedAt$DATE')) - GetDateAllowed(Self)) then
  begin
    AResult := false;
    Self.AddValidateError(Self.GetFieldCode('DocDate$DATE'), 'Překročen limit uživatele pro zadání objednávky zpětně.');
  end;

  if Self.GetFieldValueAsInteger('DocQueue_ID.X_OrderType') = 0 then exit;

  // jenom pro projektove rizeni

  if  ((Self.DifferentFromOriginal(Self.GetFieldCode('X_SupplementBillOfDelivery')) ) and
       (not Self.GetFieldValueAsBoolean('X_SupplementBillOfDelivery'))
      )
  then
    if NxMessageBox('Přílohy','Opravdu si přejete odebrat přílohu "Dodací list"?', mdWarning,mdbYesNo,0,nil,false, fSite) <> mrYes
    then
      Self.SetFieldValueAsBoolean('X_SupplementBillOfDelivery',true);


  if  ((Self.DifferentFromOriginal(Self.GetFieldCode('X_SupplementProtocol')) ) and
       (not Self.GetFieldValueAsBoolean('X_SupplementProtocol'))
      )
  then
    if NxMessageBox('Přílohy','Opravdu si přejete odebrat přílohu "Předávací protokol" ?', mdWarning,mdbYesNo,0,nil,false, fSite) <> mrYes
    then
      Self.SetFieldValueAsBoolean('X_SupplementProtocol',true);

  if  ((Self.DifferentFromOriginal(Self.GetFieldCode('X_SupplementServiceList')) ) and
       (not Self.GetFieldValueAsBoolean('X_SupplementServiceList'))
      )
  then
    if NxMessageBox('Přílohy','Opravdu si přejete odebrat přílohu "Soupis provedených prací" ?', mdWarning,mdbYesNo,0,nil,false, fSite) <> mrYes
    then
      Self.SetFieldValueAsBoolean('X_SupplementServiceList',true);

end;




begin
end.