{
Vyvolává se před tiskem/exportem. Pomocí tohoto háčku je možné ovlivnit parametry, které obdrží samotná funkce tisk/export.
}

procedure BeforePrint_Hook(Self: TSiteForm; APrintID: string; AParams: TNxParameters);
Var
  mList : TStringList;
  mRO : TNxCustomBusinessObject;
  i : integer;
begin
  i := 0;
  mList := TStringList.Create;
  Self.List.GetSelectedId(mList);
  mRO := Self.BaseObjectSpace.CreateObject(Class_ReceivedOrder);
  //if APrintID = '9700000001' then begin
    for i := 0 to mList.Count - 1 do begin
      mRO.Load(mList[i], nil);
      mRO.SetFieldValueAsBoolean('X_IsPrinted', True);
      mRO.Save;
    end;
  //end;
  mRO.Free
end;

begin
end.