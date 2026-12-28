{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsInteger('RowType',3);
end;





procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mHead, mFirm : TNxCustomBusinessObject;
  mMon: TNxCustomBusinessMonikerCollection;
  mFirm_id:String;
begin
  if (Self.GetFieldCode('RowType') = AFieldCode) then begin
    if NxIsEmptyOID(Self.GetFieldValueAsString('BusTransaction_ID')) then begin

      mFirm_id := self.GetFieldValueAsString('Parent_ID.Firm_ID');
      if not NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID.Firm_ID.X_BusTransaction_ID')) and not(NxIsEmptyOID(mFirm_ID)) then begin
        Self.SetFieldValueAsString('BusTransaction_ID', self.GetFieldValueAsString('Parent_ID.Firm_ID.X_BusTransaction_ID'));
      end;
    end;
  end;
end;

begin
end.