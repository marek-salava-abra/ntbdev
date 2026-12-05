{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mUser, mOP:TNxCustomBusinessObject;
 i:integer;
 mUser_id, mStoreCard_ID:string;
 mOPRows:TNxCustomBusinessMonikerCollection;
begin
  mUser_id:=NxGetActualUserID_1(self);
  mUser:=self.ObjectSpace.CreateObject(Class_SecurityUser);
  mUser.Load(mUser_id,nil);
  if AFieldCode=self.GetFieldCode('StoreCard_ID') then begin
   if not(NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID'))) then self.SetFieldValueAsString('Division_ID', self.GetFieldValueAsString('StoreCard_ID.X_Division_ID'));
   if not(NxIsEmptyOID(Self.GetFieldValueAsString('StoreCard_ID'))) and not(AValue.AsString=AOriginalValue.AsString) then begin
     if muser.GetFieldValueAsBoolean('U_obchodnik') then begin
       mOP:=TNxRowBusinessObject(Self).Header.BusinessObject;
       mOPRows:=mOP.GetLoadedCollectionMonikerForFieldCode(mOP.GetFieldCode('Rows'));
       for i:=0 to mOPRows.count-1 do begin
         if (self.GetFieldValueAsString('StoreCard_ID')=mOPRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID')) and
           not(self.oid=mOPRows.BusinessObject[i].oid) then NxShowSimpleMessage('Duplicitiní karta',nil);
       end;
     end;
   end;
  end;
  muser.free;
end;

begin
end.