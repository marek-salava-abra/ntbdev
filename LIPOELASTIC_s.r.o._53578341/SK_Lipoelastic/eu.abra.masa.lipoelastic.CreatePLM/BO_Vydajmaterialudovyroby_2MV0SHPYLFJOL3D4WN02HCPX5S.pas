{
Vyvoláva sa po fyzickom vymazaní vlastného objektu z databázy.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mID, mOperation_ID:string;
 mOperationBO:TNxCustomBusinessObject;
begin
  mID:=self.OID;
   if not(NxIsEmptyOID(mID)) then begin
     mOperation_ID:=self.ObjectSpace.SQLSelectFirstAsString('Select Destination_ID from userxlinks where source_id='+
                    QuotedStr(mID)+' and SourceCLSID='+QuotedStr(Class_MaterialDistribution)+' and DestinationCLSID='+
                    QuotedStr(Class_PLMOperation),'');
     if not(NxIsEmptyOID(mOperation_ID)) then begin
      try
       mOperationBO:=self.ObjectSpace.CreateObject(Class_PLMOperation);
       mOperationBO.Load(mOperation_ID,nil);
       mOperationBO.SetFieldValueAsBoolean('X_TariffMDCreated',false);
       mOperationBO.save;
       mOperationBO.free;
      except
      end;
     end;
   end;
end;

begin
end.