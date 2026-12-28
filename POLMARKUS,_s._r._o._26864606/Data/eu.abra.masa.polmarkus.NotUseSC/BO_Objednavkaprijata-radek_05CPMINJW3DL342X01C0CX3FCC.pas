

{
Vyvolává se po změně každé položky. A to vždy.
}
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
    if (AFieldCode=self.GetFieldCode('StoreCard_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
      if not(NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID'))) then begin
        if self.GetFieldValueAsBoolean('StoreCard_ID.X_NotForSale') then self.SetFieldValueAsString('StoreCard_ID','0000000000');
      end;
    end;
  end;
end;

begin
end.