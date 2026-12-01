uses '.API';

{
Vyvoláva sa po fyzickom vymazaní vlastného objektu z databázy.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mJSON:TJSONSuperObject;
 mID:string;
begin
  self.GetOriginalValue('U_CZIssuedInvoice_ID',mID);
  if not(NxIsEmptyOID(mID)) then begin
     mJSON:=TJSONSuperObject.Create;
     mJSON.S['U_ReceivedInvoice_SK']:='';
     API_PUT(mJSON, 'IssuedInvoices', mID);
  end;
end;

begin
end.