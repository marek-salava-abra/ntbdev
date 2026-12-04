{
Vyvolává se po fyzickém vymazání vlastního objektu z databáze.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
  mBO: TNxCustomBusinessObject;
  mList: TStringList;
  i: integer;
begin
  mList:= TStringList.Create;
  try
    Self.ObjectSpace.SQLSelect(
      ' SELECT ID FROM DefRollData '+
      ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
      ' AND X_Value_ID='+QuotedStr(Self.OID)+
      ' AND X_Rel_Def = ''03'' ', mList);
    for i:= 0 to mList.Count -1 do begin
      mBO:= Self.ObjectSpace.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
      try
        mBO.Load(mList[i], nil);
        mBO.Delete;
      finally
        mBO.Free;
      end;
    end;
  finally
    mList.Free;
  end;
end;

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
{
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mBO: TNxCustomBusinessObject;
  mList, mElectricalTest: TStringList;
  i: Integer;
begin
  //platí pro řady dokladů SL1R, SL3R, SLBT, SLEL

  if (osNew in Self.State) and (Self.GetFieldValueAsString('DocQueue_ID') in ['A510000101', 'A610000101', 'B610000101', 'A710000101']) then begin
    mList:= TStringList.Create;
    mElectricalTest:= TStringList.Create;
    try
      //Dohledat skupinu parametrů ke všem krom smaostatného el. měření
      if not(Self.GetFieldValueAsString('DocQueue_ID') = 'A710000101') then begin
        Self.ObjectSpace.SQLSelect(
          ' SELECT X_Parameter_ID FROM DefRollData '+
          ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
          ' AND X_Value_ID ='+QuotedStr(Self.GetFieldValueAsString('ServicedObject_ID.X_ParameterGroup_ID')), mList);
      end;

      Self.ObjectSpace.SQLSelect(
        ' SELECT X_Parameter_ID FROM DefRollData '+
        ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
        ' AND X_Value_ID = ''3352000101''', mElectricalTest);

      OutputDebugString(mElectricalTest.text);

      mList.AddStrings(mElectricalTest);

      for i:= 0 to mList.Count -1 do begin
        mBO:= Self.ObjectSpace.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
        try
          mBO.New;
          mBO.SetFieldValueAsString('X_Rel_Def', '03');
          mBO.SetFieldValueAsString('X_PosIndex', NxPadL(IntToStr(i),2,'0'));
          mBO.SetFieldValueAsString('X_Parameter_ID',mList[i]);
          mBO.SetFieldValueAsString('X_Value_ID', Self.OID);
          try
            mBO.Save;
          except
            NxShowSimpleMessage(ExceptionMessage, nil);
          end;
        finally
          mBO.Free;
        end;
      end;
    finally
      mList.Free;
      mElectricalTest.Free;
    end;
  end;
end;
}



begin
end.