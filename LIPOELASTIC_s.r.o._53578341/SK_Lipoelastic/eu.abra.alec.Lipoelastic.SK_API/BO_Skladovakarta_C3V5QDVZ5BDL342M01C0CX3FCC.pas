{
Umožňuje ovplyvniť validáciu.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mList: TStringList;
  i: integer;
begin
 if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
    if (Self.GetFieldValueAsBoolean('X_SynchronizedCZ') = true) then begin
      mList:= TStringList.Create;
      try
        mList.CommaText:= 'Code,Name';
        for i:=0 to mList.Count -1 do begin
          if Self.DifferentFromOriginal_1(mList[i]) then begin
            AResult:= false;
            Self.AddValidateError(Self.GetFieldCode(mList[i]), 'Položku '+mList[i]+' nelze opravovat, je synchronizována z CZ ABRA.');
          end;
        end;
      finally
        mList.Free;
      end;
    end;
  end;
end;

begin
end.