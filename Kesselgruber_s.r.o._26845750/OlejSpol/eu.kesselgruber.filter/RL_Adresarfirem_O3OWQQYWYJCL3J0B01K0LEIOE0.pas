uses 'eu.kesselgruber.filter.fce';

{
Vyvolá se při vytváření DynSQL výrazu.
}
procedure _CreateDynSQLWhere_Hook(Self: TNxBusinessRoll; var aSQLFragment: string);
var
  mUserChecked: Boolean;

begin
  if not mUserChecked then
    mUserChecked := GetUserCheck(Self.ObjectSpace);
  if mUserChecked then begin
  //NxShowSimpleMessage('Jsem',nil);
  aSQLFragment:= CreateSQL(Self.ObjectSpace);
end;
end;

begin
end.