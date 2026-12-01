uses '.API';


procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mOS:TNxCustomObjectSpace;
 mRows, mDocRowBatches:TNxCustomBusinessMonikerCollection;
 i,j:Integer;
 mBO, mBatchMovementBO:TNxCustomBusinessObject;
 mBatchMovement_ID:string;
 mJSON:TJSONSuperObject;
 mID:string;
begin
  if self.GetFieldValueAsBoolean('X_ZAPI') then begin
    self.GetOriginalValue('U_CZBillOfDelivery_ID',mID);
    if not(NxIsEmptyOID(mID)) then begin
       mJSON:=TJSONSuperObject.Create;
       mJSON.S['X_ExternalDocument']:='';
       API_PUT(mJSON, 'BillsOfDelivery', mID);
    end;
  end;
end;

begin
end.