
procedure _AfterValidate_PostHook(Self: TNxCustomBusinessObject; var AResult: Boolean);
Var
 mBO:TNxCustomBusinessObject;
begin
 {if not(NxIsEmptyOID(self.GetFieldValueAsString('U_PL_ID'))) then begin
     mBO:=self.ObjectSpace.CreateObject(Class_PLMOperation);
     mBO.Load(self.GetFieldValueAsString('U_PL_ID'),nil);
     mBO.SetFieldValueAsBoolean('U_VMVGenerated',true);
     mbo.save;
     mbo.free;
  end;}
end;

begin
end.