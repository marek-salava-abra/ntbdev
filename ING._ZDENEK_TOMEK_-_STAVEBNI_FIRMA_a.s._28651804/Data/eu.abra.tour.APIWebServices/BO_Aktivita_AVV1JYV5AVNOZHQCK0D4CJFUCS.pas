uses 'eu.abra.tour.APIWebServices.Lib';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}


procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var mRel :  integer;
begin
  if ((Self.HasField('X_Source')) and (Self.HasField('X_SourceObject'))) then
    if not NxIsEmptyOID(Self.GetFieldValueAsString('X_Source')) then
    begin
      mRel:= GetRelationNumberForModul(Self.ObjectSpace, Self.GetFieldValueAsString('X_SourceObject'), cModuleRelActivity);
      if mRel > 0 then
         NewRelation(Self.ObjectSpace,mRel,Self.OID,Self.GetFieldValueAsString('X_Source'));
    end;
end;



begin
end.