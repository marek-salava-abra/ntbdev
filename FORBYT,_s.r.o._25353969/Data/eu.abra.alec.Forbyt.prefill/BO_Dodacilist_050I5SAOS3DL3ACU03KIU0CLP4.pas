{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mRows: TNxCustomBusinessMonikerCollection;
  mROBO: TNxCustomBusinessObject;
  mRO_ID: string;
  i: Integer;
begin
 if (osNew in Self.State) and (Self.GetFieldValueAsString('Firm_ID.OrgIdentNumber') in ['63473291','54379431', '27465616']) then begin      //GLOBUS, 4HOME CEE, 4HOME
    mRO_ID:= '';
    mRows:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
    for i:= 0 to mRows.Count -1 do begin
      if (mRows.BusinessObject[i].GetFieldValueAsInteger('RowType') = 3) and (NxIsEmptyOID(mRO_ID)) then begin
        mRO_ID:= mRows.BusinessObject[i].GetFieldValueAsString('Provide_ID');
      end;
    end;
    if not(NxIsEmptyOID(mRO_ID)) then begin
      mROBO:= Self.ObjectSpace.CreateObject(Class_ReceivedOrder);
      try
        mROBO.Load(mRO_ID, nil);
        Self.SetFieldValueAsString('U_ExtCisloObj', mROBO.GetFieldValueAsString('ExternalNumber'));
      finally
        mROBO.Free;
      end;
    end;
  end;
end;


{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
{
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if (osNew in Self.State) and (Self.GetFieldValueAsString('Firm_ID.OrgIdentNumber') in ['63473291','54379431', '27465616']) then begin      //GLOBUS, 4HOME CEE, 4HOME
    mOP_ID:= '';
    mRows:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
    for i:= 0 to mRows.Count -1 do begin
      if (mRows.BusinessObject[i].GetFieldValueAsInteger('RowType') = 3) and (NxIsEmptyOID(mDL_ID)) then begin
        mDL_ID:= mRows.BusinessObject[i].GetFieldValueAsString('Provide_ID');
      end;
    end;
    if not(NxIsEmptyOID(mDL_ID)) then begin
      mDLBO:= Self.ObjectSpace.CreateObject(Class_BillOfDelivery);
      try
        mDLBO.Load(mDL_ID, nil);
        mDLBO.SetFieldValueAsString('U_ExtCisloObj', Self.GetFieldValueAsString('U_Externi'));
        mDLBO.Save;

        mDLRows:= mDLBO.GetLoadedCollectionMonikerForFieldCode(mDLBO.GetFieldCode('Rows'));
        if NxIsBlank(Self.GetFieldValueAsString('U_Externi')) then begin
          for j:= 0 to mDLRows.Count -1 do begin
            if (mDLRows.BusinessObject[j].GetFieldValueAsInteger('RowType') = 3) and (NxIsBlank(mExtNum)) then begin
              mExtNum:= mDLRows.BusinessObject[j].GetFieldValueAsString('Provide_ID.ExternalNumber');
            end;
          end;
          mDLBO.SetFieldValueAsString('U_ExtCisloObj', mExtNum);
        end else begin
          mDLBO.SetFieldValueAsString('U_ExtCisloObj', Self.GetFieldValueAsString('U_Externi'));
        end;
        mDLBO.Save;

      finally
        mDLBO.Free;
end;
}

begin
end.