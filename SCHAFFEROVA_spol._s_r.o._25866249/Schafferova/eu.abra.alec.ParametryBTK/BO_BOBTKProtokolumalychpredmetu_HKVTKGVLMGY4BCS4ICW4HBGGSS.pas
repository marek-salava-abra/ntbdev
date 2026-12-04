{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mBO: TNxCustomBusinessObject;
  mRows: TNxCustomBusinessMonikerCollection;
  mList, mGroupList: TStringList;
  i, j, mCounter, mCategory: Integer;
begin
  //platí pro řady dokladů SL1R, SL3R, SLBT, SLEL
  if (osNew in Self.State) then begin
    mCounter:= 1;
    mList:= TStringList.Create;
    mGroupList:= TStringList.Create;
    try
      mGroupList.Add('63S2000101');
      mGroupList.Add('H3S2000101');  //el zkouška
      for i:= 0 to mGroupList.Count -1 do begin
        //dohledáme ke skupině jednotlivé parametry; Skupina je zde konstantou protože je vždy stejná
        Self.ObjectSpace.SQLSelect(
        ' SELECT X_Parameter_ID FROM DefRollData '+
        ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
        ' AND X_Value_ID ='+QuotedStr(mGroupList[i]), mList);
        //parametry založíme
        for j:= 0 to mList.Count -1 do begin
          mCategory:= Self.ObjectSpace.SQLSelectFirstAsInteger(
            ' SELECT X_ParamCategory FROM DefRollData '+
            ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
            ' AND X_Value_ID ='+QuotedStr(mGroupList[i])+
            ' AND X_Rel_Def = ''01'' '+
            ' AND X_Parameter_ID ='+QuotedStr(mList[j]));
          mBO:= Self.ObjectSpace.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
          try
            mBO.New;
            mBO.SetFieldValueAsString('X_Rel_Def', '05');
            mBO.SetFieldValueAsString('X_PosIndex', NxPadL(IntToStr(mCounter),2,'0'));
            mBO.SetFieldValueAsString('X_Parameter_ID',mList[j]);
            mBO.SetFieldValueAsString('X_Value_ID', Self.OID);
            mBO.SetFieldValueAsInteger('X_ParamCategory', mCategory);
            mBO.SetFieldValueAsBoolean('X_BTKTaskBoolean', true);
            try
              mBO.Save;
              mCounter:= mCounter + 1;
            except
              NxShowSimpleMessage(ExceptionMessage, nil);
            end;
          finally
            mBO.Free;
          end;
        end;
      end;
    finally
      mList.Free;
    end;
  end;
end;

{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsInteger('X_CheckUpInterval', 2);
  Self.SetFieldValueAsInteger('X_NextRevision', 2);
end;

begin
end.