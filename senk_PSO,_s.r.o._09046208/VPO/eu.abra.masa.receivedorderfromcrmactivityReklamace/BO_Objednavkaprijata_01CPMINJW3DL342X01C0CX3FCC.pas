
uses 'eu.abra.masa.receivedorderfromcrmactivityreklamace.fce';


{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
begin
  if Assigned(GlobParams.GetOrCreateParam(dtString, 'Activity_Order_ID', pkInputOutput)) and (GlobParams.GetOrCreateParam(dtString, 'Activity_Activity_ID', pkInputOutput).asString<>'') and
     (GlobParams.GetOrCreateParam(dtString, 'Activity_Order_ID', pkInputOutput).AsString = Self.OID) then
    MakeRelation(Self.ObjectSpace.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW'), 1231, GlobParams.GetOrCreateParam(dtString, 'Activity_Activity_ID', pkInputOutput).AsString, Self.OID);
    GlobParams.GetOrCreateParam(dtString, 'Activity_Activity_ID', pkInputOutput).AsString := '';
end;

begin
end.