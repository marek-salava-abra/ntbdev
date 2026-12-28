procedure _CreateDynSQLWhere_Hook(Self: TNxBusinessRoll; var aSQLFragment: string);
var
  mUserChecked: Boolean;
  muser:TNxCustomBusinessObject;
begin
  mUser:= self.ObjectSpace.CreateObject(Class_SecurityUser);
  muser.Load(NxGetActualUserID(self.ObjectSpace),nil);
  aSQLFragment:='';
  if muser.GetFieldValueAsBoolean('U_filtrovatfirmy') then aSQLFragment:=Format('A.X_BusTransaction_ID=''%s'' ',[muser.GetFieldValueAsString('U_BusTransaction_ID')]);
  muser.Free;
end;

begin
end.