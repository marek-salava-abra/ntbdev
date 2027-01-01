



{
Umožňuje ovlivnit to, zda je možné objekt vymazat.
}
procedure CanDelete_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  AResult := False;
end;

{
Vyvolává se poté, co se provede na objektu metoda New.
}
procedure New_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsInteger('X_ABridge_State', 1);
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  Self.SetFieldValueAsInteger('X_ABridge_State', 1);
  {AResult := False;
  ShowMessage('Doklad nelze upravovat');}
end;

begin
end.