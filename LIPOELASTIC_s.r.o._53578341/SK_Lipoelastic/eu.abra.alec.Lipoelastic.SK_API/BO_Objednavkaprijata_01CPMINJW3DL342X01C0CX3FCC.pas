uses '.API';

{
Vyvoláva sa po fyzickom vymazaní vlastného objektu z databázy.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mJSON:TJSONSuperObject;
 mID:string;
begin
  self.GetOriginalValue('U_CZIssuedOrder_ID',mID);
  if not(NxIsEmptyOID(mID)) then begin
     mJSON:=TJSONSuperObject.Create;
     mJSON.S['X_ExternalDocument']:='';
     API_PUT(mJSON, 'IssuedOrders', mID);
  end;
end;

begin
end.