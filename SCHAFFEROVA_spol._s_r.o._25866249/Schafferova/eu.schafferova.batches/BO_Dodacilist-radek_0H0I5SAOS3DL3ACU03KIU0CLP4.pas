uses 'eu.schafferova.batches.fce';

{procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  MyValidate_Hook(self);
end; }



{procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
   MyValidate_Hook(self);
end; }



{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  MyValidate_Hook(self);
end;

begin
end.