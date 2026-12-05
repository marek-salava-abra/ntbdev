procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mHead, mFirm : TNxCustomBusinessObject;
  mMon: TNxCustomBusinessMonikerCollection;
begin
  if (Self.GetFieldCode('StoreCard_ID') = AFieldCode) then begin
    if NxIsEmptyOID(Self.GetFieldValueAsString('BusTransaction_ID')) then begin

      if not NxIsEmptyOID(Self.GetFieldValueAsString('Parent_id.DocQueue_ID.U_BusTransaction_ID')) then begin
        Self.SetFieldValueAsString('BusTransaction_ID', self.GetFieldValueAsString('Parent_id.DocQueue_ID.U_BusTransaction_ID'));
      end;
    end;
  end;
end;


begin
end.