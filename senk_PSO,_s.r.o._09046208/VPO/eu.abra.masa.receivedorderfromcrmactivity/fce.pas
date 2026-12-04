
function MakeRelation(ARelation :TNxCustomBusinessObject; ARelDef : integer; ALeftSide_ID : string; ARightSide_ID : string) : string;
begin
  ARelation.New;
  ARelation.SetFieldValueAsString('LEFTSIDE_ID', ALeftSide_ID);
  ARelation.SetFieldValueAsString('RIGHTSIDE_ID', ARightSide_ID);
  ARelation.SetFieldValueAsInteger('REL_DEF', ARelDef);
  ARelation.Save;
  Result := ARelation.OID;
end;


begin
end.