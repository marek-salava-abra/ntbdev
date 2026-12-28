{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if (CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe) and (self.GetFieldValueAsInteger('RowType')=3) then begin
    if self.GetFieldValueAsInteger('StoreCard_ID.X_SCActivity')=1 then begin
      self.AddValidateError(Self.GetFieldCode('StoreCard_ID'),'Karta '+self.GetFieldValueAsString('StoreCard_ID.Name')+' nejde použít, je neaktivní');
      AResult:=false;
    end;
  end;
end;

begin
end.