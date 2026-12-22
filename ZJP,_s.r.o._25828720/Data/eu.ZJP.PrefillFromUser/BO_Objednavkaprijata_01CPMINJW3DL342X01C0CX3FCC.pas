{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure Prefill_Hook(Self: TNxCustomBusinessObject);
var
 mUser:TNxCustomBusinessObject;
begin
   mUser:=self.ObjectSpace.CreateObject(Class_SecurityUser);
   mUser.Load(NxGetActualUserID_1(self),nil);
   self.SetFieldValueAsString('DocQueue_ID',mUser.GetFieldValueAsString('X_RO_ID'));
end;

begin
end.