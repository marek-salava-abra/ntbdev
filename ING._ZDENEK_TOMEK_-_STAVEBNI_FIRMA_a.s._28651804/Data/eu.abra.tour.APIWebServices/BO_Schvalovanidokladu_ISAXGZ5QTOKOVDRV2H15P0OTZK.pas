{
Nastavi objekt aby se odeslal email z automaticke ulohy  eu.abra.tour.ApprovingFeatures.Emails.SendIOPDFS
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var i : integer;
begin
  Self.GetOriginalValue_2('ConfirmationState', i);
  if Self.HasField('X_ForMessage') then
  if ((Self.GetFieldValueAsInteger('ConfirmationState') = 2)  and
      ( i <> 2) and
      (Self.GetFieldValueAsString('DocType')= 'IO')
     )
  then
    Self.ObjectSpace.SQLExecute('update docconfirmations set x_formessage = ''A'' where id ='+QuotedStr(Self.OID));


end;


begin
end.