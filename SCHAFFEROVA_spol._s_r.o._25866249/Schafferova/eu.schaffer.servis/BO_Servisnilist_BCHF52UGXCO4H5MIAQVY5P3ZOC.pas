{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mSOBO: TNxCustomBusinessObject;
  mMonths: Integer;
begin
  {
  if (Self.DifferentFromOriginal_1('X_NextCheckUp$DATE') = True)
    and (Self.GetFieldValueAsDateTime('X_NextCheckUp$DATE') > 0)
    and (Self.GetFieldValueAsString('DocQueue_ID') in ['A510000101']) then
  begin
    if not(NxIsEmptyOID(Self.GetFieldValueAsString('ServicedObject_ID'))) then begin
      mSOBO:= Self.ObjectSpace.CreateObject(Class_ServicedObject);
      try
        mSOBO.Load(Self.GetFieldValueAsString('ServicedObject_ID'), nil);
        mSOBO.SetFieldValueAsDateTime('NextContactDate1$DATE', Self.GetFieldValueAsDateTime('X_NextCheckUp$DATE'));
        mSOBO.Save;
      finally
        mSOBO.Free;
      end;
    end;
  end;
  }

  if (Self.DifferentFromOriginal_1('X_BTKDate$DATE')) and (Self.GetFieldValueAsDateTime('X_BTKDate$DATE') > 0) and (Self.GetFieldValueAsString('DocQueue_ID') in ['A510000101', 'CFQ0000101']) then  //CFQ0000101
  begin
    if not(NxIsEmptyOID(Self.GetFieldValueAsString('ServicedObject_ID'))) then begin
      mSOBO:= Self.ObjectSpace.CreateObject(Class_ServicedObject);
      try
        mSOBO.Load(Self.GetFieldValueAsString('ServicedObject_ID'), nil);
        case mSOBO.GetFieldValueAsInteger('X_NextCheckUp') of
          0: exit;
          1: mMonths:= 6;
          2: mMonths:= 12;
          3: mMonths:= 24
        end;

        if (mSOBO.GetFieldValueAsInteger('X_BTKType') in [6]) then begin //CBCT
          mSOBO.SetFieldValueAsDateTime('NextContactDate1$DATE', IncMonth(Self.GetFieldValueAsDateTime('X_BTKDate$DATE'), mMonths));
          mSOBO.SetFieldValueAsDateTime('NextContactDate2$DATE', IncMonth(Self.GetFieldValueAsDateTime('X_BTKDate$DATE'), 6));
          mSOBO.Save;
          exit;
        end;

        if mMonths in [6,12] then begin
          mSOBO.SetFieldValueAsDateTime('NextContactDate1$DATE', IncMonth(Self.GetFieldValueAsDateTime('X_BTKDate$DATE'), mMonths));
        end else begin

          //end else begin
            if mSOBO.GetFieldValueAsInteger('X_BTKType') in [1, 2, 9, 13, 14] then begin     //kompresor, kompresor a sací agregát, sací agregát, stomatolog. souprava, sací jednotka s odlučovačem
              mSOBO.SetFieldValueAsDateTime('NextContactDate1$DATE', IncMonth(Self.GetFieldValueAsDateTime('X_BTKDate$DATE'), mMonths));
              mSOBO.SetFieldValueAsDateTime('NextContactDate2$DATE', IncMonth(Self.GetFieldValueAsDateTime('X_BTKDate$DATE'), 12));
            end else begin
              mSOBO.SetFieldValueAsDateTime('NextContactDate1$DATE', IncMonth(Self.GetFieldValueAsDateTime('X_BTKDate$DATE'), mMonths));
            end;
          //end;
        end;
        mSOBO.Save;
      finally
        mSOBO.Free;
      end;
    end;
  end;

  if (Self.GetFieldValueAsDateTime('PromisedDeadLine$DATE') > 0) and (Self.GetFieldValueAsInteger('ServiceType_ID.ObjectKind') = 0) then begin  //SPSU
    mSOBO:= Self.ObjectSpace.CreateObject(Class_ServicedObject);
    try
      mSOBO.Load(Self.GetFieldValueAsString('ServicedObject_ID'), nil);
      if (mSOBO.GetFieldValueAsInteger('X_BTKType') in [1, 2, 9, 13, 14]) and (Self.GetFieldValueAsString('DocQueue_ID') in ['BFP0000101']) then begin     //kompresor, kompresor a sací agregát, sací agregát, stomatolog. souprava, sací jednotka s odlučovačem
        mSOBO.SetFieldValueAsDateTime('NextContactDate2$DATE', IncMonth(Self.GetFieldValueAsDateTime('PromisedDeadLine$DATE'), 24));
        mSOBO.Save;
      end;
      if (mSOBO.GetFieldValueAsInteger('X_BTKType') in [6]) and (Self.GetFieldValueAsString('DocQueue_ID') in ['DFR0000101']) then begin    //CBCT  kalibrace
        mSOBO.SetFieldValueAsDateTime('NextContactDate2$DATE', IncMonth(Self.GetFieldValueAsDateTime('PromisedDeadLine$DATE'), 12));
        mSOBO.Save;
      end;
      if (Self.GetFieldValueAsString('DocQueue_ID') in ['A710000101']) then begin    //SELE
        mSOBO.SetFieldValueAsDateTime('X_NextContactDate3$DATE', IncMonth(Self.GetFieldValueAsDateTime('PromisedDeadLine$DATE'), 24));
        mSOBO.Save;
      end;
    finally
      mSOBO.Free;
    end;
  end;
end;


{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsInteger('X_CheckUpInterval', 1);
  Self.SetFieldValueAsBoolean('X_DeviceSafeOperation', True);
end;

{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (osNew in Self.State) then begin
    Self.SetFieldValueAsInteger('X_CheckUpInterval', 1);
    Self.SetFieldValueAsInteger('X_NextRevision', 1);
    Self.SetFieldValueAsInteger('X_ElectricalMeasurementType', 1);
    Self.SetFieldValueAsBoolean('X_DeviceSafeOperation', True);
    Self.SetFieldValueAsDateTime('X_CreatedAt$DATE', now);
  end;
end;

{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
const
  cSERVICE_DOC_STATE_UKONCENO = 'C102000000';
var
  mSAFBO: TNxCustomBusinessObject;
  mEndDate: TDateTime;
begin
  mEndDate:= 0;

  if Self.DifferentFromOriginal_1('ServiceDocState_ID') and (Self.GetFieldValueAsString('ServiceDocState_ID') = cSERVICE_DOC_STATE_UKONCENO) then
  begin
    mEndDate:= Self.ObjectSpace.SQLSelectFirstAsExtended(Format(
      ' SELECT EndDate$DATE FROM ServiceAssemblyForms '+
      ' WHERE X_SignedAt$DATE > 0 '+
      ' AND ServiceDocument_ID = ''%s'' '+
      ' ORDER BY X_SignedAt$DATE DESC ',
      [Self.OID]));
    if mEndDate > 0 then
      Self.SetFieldValueAsDateTime('PromisedDeadLine$DATE', mEndDate);
  end;
end;

begin
end.