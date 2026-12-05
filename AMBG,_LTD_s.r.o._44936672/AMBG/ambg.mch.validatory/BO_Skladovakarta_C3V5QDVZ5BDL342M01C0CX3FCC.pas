procedure Validate_Hook(mStoreCardBO: TNxCustomBusinessObject; var AResult: Boolean);
  begin
    if(mStoreCardBO.GetFieldValueAsString('Producer_ID') = '0000000000') then
      begin
        AResult:= False;
        mStoreCardBO.AddValidateError(mStoreCardBO.GetFieldCode('Producer_ID'), 'Není vyplněn výrobce.');
      end
    else if(mStoreCardBO.GetFieldValueAsString('X_NOVA_POLOZKA') = '0000000000') then
      begin
        AResult:= False;
        mStoreCardBO.AddValidateError(mStoreCardBO.GetFieldCode('X_NOVA_POLOZKA'), 'Není vyplněný Brand.');
      end;
  end;

begin
end.