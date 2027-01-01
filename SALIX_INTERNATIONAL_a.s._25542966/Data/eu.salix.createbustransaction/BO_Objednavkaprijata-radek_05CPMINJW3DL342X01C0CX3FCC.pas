{
Vyvolává se bezprostředně před provedením softvalidace objektu.
}
procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
Var
 mBusTransaction:TNxCustomBusinessObject;

begin
  if osNew in self.state then begin
    if NxIsEmptyOID(self.GetFieldValueAsString('BusTransaction_ID')) then begin
       mBusTransaction:=self.ObjectSpace.CreateObject(Class_BusTransaction);
       mBusTransaction.new;
       mBusTransaction.Prefill;
       mBusTransaction.SetFieldValueAsString('Firm_ID',self.GetFieldValueAsString('Parent_id.Firm_ID'));
       mBusTransaction.SetFieldValueAsString('U_OBCHP_VYPRACOVAL',NxGetActualUserID_1(self));
       mBusTransaction.SetFieldValueAsString('Name',self.GetFieldValueAsString('Parent_ID.Description'));
       mBusTransaction.save;
       self.SetFieldValueAsString('BusTransaction_ID',mBusTransaction.OID);
       mBusTransaction.free;

    end;
  end;
end;

begin
end.