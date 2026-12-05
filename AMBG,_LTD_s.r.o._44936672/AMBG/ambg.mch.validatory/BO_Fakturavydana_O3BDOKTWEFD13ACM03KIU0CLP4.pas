procedure Validate_Hook(mDocument: TNxCustomBusinessObject; var AResult: Boolean);
  begin
    //MAVY podmínka pro nezobrazení hlášky v případě běhu automatizačního serveru - nelze zobrazovat modálně hlášku při opravě z auto.serveru
    if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then
    begin
      if (mDocument.GetFieldValueAsString('Firm_ID.U_CREATE_II_INFO') <> '') then
        begin
          ShowMessage(mDocument.GetFieldValueAsString('Firm_ID.U_CREATE_II_INFO'));
        end;
    end;
  end;

begin
end.