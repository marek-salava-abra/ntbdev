procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mUser, mOP:TNxCustomBusinessObject;
 i:integer;
 mUser_id, mStoreCard_ID:string;
 mOPRows:TNxCustomBusinessMonikerCollection;
begin
  {if AFieldCode=self.GetFieldCode('StoreCard_ID') then begin
   if not(NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID'))) then self.SetFieldValueAsString('Division_ID', self.GetFieldValueAsString('StoreCard_ID.X_Division_ID'));
  end;}
end;
begin
end.