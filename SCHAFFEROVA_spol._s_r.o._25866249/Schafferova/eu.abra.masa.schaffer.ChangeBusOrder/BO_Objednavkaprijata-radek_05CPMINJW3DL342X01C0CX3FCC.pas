{
Vyvolává se po změně každé položky. A to vždy.
}
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin

  if (AFieldCode=self.GetFieldCode('Rowtype')) and (osNew in self.state) and not(NxGetActualUserID_1(self)='AUTO000000') then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID.Firm_ID'))) then begin
       if not(NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID.Firm_ID.X_BusTransaction_ID'))) then begin
         self.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('Parent_ID.Firm_ID.X_BusTransaction_ID'));
       end;
    end;
    if not(NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID.Firm_ID'))) then begin
       if not(NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID.Firm_ID.DealerCategory_ID'))) then begin
        if not(NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID.Firm_ID.DealerCategory_ID.X_BusOrder2_ID'))) then begin
         self.SetFieldValueAsString('BusOrder_ID',self.GetFieldValueAsString('Parent_ID.Firm_ID.DealerCategory_ID.X_BusOrder2_ID'));
        end;
       end;
    end;
  end;
end;

begin
end.