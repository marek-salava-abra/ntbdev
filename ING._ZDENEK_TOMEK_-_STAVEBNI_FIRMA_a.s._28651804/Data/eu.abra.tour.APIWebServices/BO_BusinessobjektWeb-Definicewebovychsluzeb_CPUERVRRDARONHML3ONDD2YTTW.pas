
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  Self.SetFieldValueAsString('Name', Self.GetFieldValueAsString('X_FieldClass') + '.'+Self.GetFieldValueAsString('X_FieldName') );

end;

begin
end.