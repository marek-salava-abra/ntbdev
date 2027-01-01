
procedure Update_Abridge_State(Self: TNxCustomBusinessObject; ATable, AParam: String);
begin
  Self.ObjectSpace.SQLExecute('UPDATE ' + ATable + ' SET X_ABridge_State=1 WHERE ID=' + QuotedStr(Self.OID));
end;

begin
end.