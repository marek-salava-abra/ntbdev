uses 'eu.abra.rone_automaticka_fakturace.Constants',
     'eu.abra.rone_automaticka_fakturace.uScFuncOS',
     'eu.abra.rone_automaticka_fakturace.Commons';

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var i: Integer;
    mRes: TStringList;
    mBO: TNxCustomBusinessObject;
begin
  if (GetValueFromStorageOS(cABillingDeleteISDOC, Self.ObjectSpace, '') = 'A') and
     (GetStavZpracovani(Self) = 0) then
  begin // zmazeme pripojeni dokument
    RemoveConnectedDocument(Self, cProcessIDI);
  end;
end;

begin
end.