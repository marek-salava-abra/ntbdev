{
Vyvoláva sa po uložení vlastných dát objektu do databázy.
}
{
Vyvoláva sa po fyzickom vymazaní vlastného objektu z databázy.
}

procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
  mBO: TNxCustomBusinessObject;
  mMaxPosIndex: Integer;
  mMaxName, mMaxString, mSQL: string;
  mList: TStringList;
begin
  try
    mSQL:=
      ' SELECT CAST(JOR.PosIndex AS VARCHAR) || ''|'' || JOR.Title FROM PLMOperations OP '+
      ' JOIN PLMJobOrdersRoutines JOR ON JOR.ID = OP.JobOrdersRoutines_ID '+
      ' JOIN PLMJOOutputItems OI ON OI.ID = JOR.Parent_ID '+
      ' JOIN PLMJONodes N ON N.ID = OI.Owner_ID '+
      ' JOIN PLMJobOrders JO ON JO.ID = N.Parent_ID '+
      ' WHERE JO.ID = '+QuotedStr(Self.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID'))+
      ' ORDER BY JOR.PosIndex DESC';
    mMaxString:= Self.ObjectSpace.SQLSelectFirstAsString(mSQL, '0|');
    mMaxPosIndex:= StrToInt(NxTrapStr(mMaxString, '|'));
    mMaxName:= NxTrapStr(mMaxString, '|');

    mBO:= Self.ObjectSpace.CreateObject(Class_PLMJobOrder);
    mBO.Load(Self.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID'), nil);
    if mBO.GetFieldValueAsInteger('X_MaxPosIndex') > mMaxPosIndex then begin
      mbo.SetFieldValueAsInteger('X_MaxPosindex', mMaxPosIndex);
      mbo.SetFieldValueAsString('X_MaxPosIndexName', mMaxName);
      mbo.save;
    end;
  except

  end
end;


procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
begin
   try
    mbo:=self.ObjectSpace.CreateObject(Class_PLMJobOrder);
    mbo.load(self.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID'),nil);
    if mBO.GetFieldValueAsInteger('X_MaxPosindex')<self.GetFieldValueAsInteger('JobOrdersRoutines_ID.Posindex') then begin
     mbo.SetFieldValueAsInteger('X_MaxPosindex',self.GetFieldValueAsInteger('JobOrdersRoutines_ID.Posindex'));
     mbo.SetFieldValueAsString('X_MaxPosIndexName',self.GetFieldValueAsString('JobOrdersRoutines_ID.Title'));
     mbo.save;
    end;
    mbo.free;
   except

   end;
end;



begin
end.