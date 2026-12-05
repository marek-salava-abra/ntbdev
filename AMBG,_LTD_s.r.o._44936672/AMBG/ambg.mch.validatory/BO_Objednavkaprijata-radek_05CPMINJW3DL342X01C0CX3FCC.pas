procedure Validate_Hook(mReceivedOrderRowBO: TNxCustomBusinessObject; var AResult: Boolean);
  var
    mUserId: String;
  begin
    // kontrola ze se nejedna o RASO eshop uzivatele
    // pro eshop se bude ignorovat
    mUserId:= NxGetActualUserID(mReceivedOrderRowBO.ObjectSpace);
    if(mUserId <> '1X00000101') then
      begin
        if (mReceivedOrderRowBO.GetFieldValueAsInteger('RowType') = 3) then
          begin
            if NxIsEmptyOID(mReceivedOrderRowBO.GetFieldValueAsString('BusTransaction_ID')) then
              begin
                mReceivedOrderRowBO.AddValidateError(mReceivedOrderRowBO.GetFieldCode('BusTransaction_ID'), 'Není vyplněn obchodní případ pro řádek: ' + mReceivedOrderRowBO.GetFieldValueAsString('PosIndex'));
                AResult:= False;
              end;
          end;
      end;

  end;

begin
end.