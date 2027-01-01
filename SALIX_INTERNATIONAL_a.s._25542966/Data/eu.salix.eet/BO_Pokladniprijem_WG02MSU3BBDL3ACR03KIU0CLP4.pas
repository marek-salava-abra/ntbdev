

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);

begin
 if Self.GetFieldValueAsBoolean('EET') then begin
       //NxShowSimpleMessage('EEX',nil);
       TNxEETTurnover(Self.GetMonikerForFieldCode(Self.GetFieldCode('EETTurnover_ID')).BusinessObject).Process(nil);
 end;
end;


begin
end.