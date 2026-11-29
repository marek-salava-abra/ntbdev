{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mOrigCountOfPersons:Extended;
 mOrigSolverRole_ID:string;
 mSolverRoleBO:TNxCustomBusinessObject;
begin

 self.GetOriginalValue('SolverRole_ID',mOrigSolverRole_ID);
 if not(NxIsEmptyOID(mOrigSolverRole_ID)) then begin
 mSolverRoleBO:=self.ObjectSpace.CreateObject(Class_SecurityRole);
 mSolverRoleBO.Load(mOrigSolverRole_ID,nil);
 mOrigCountOfPersons:=mSolverRoleBO.GetFieldValueAsFloat('X_PocetPracovniku');
 if (mOrigCountOfPersons>0) and (self.GetFieldValueAsFloat('SolverRole_id.X_PocetPracovniku')>0) then begin
 //NxShowSimpleMessage('původní '+mOrigSolverRole_ID+'   nová '+self.GetFieldValueAsString('SolverRole_ID'),nil);
 self.SetFieldValueAsFloat('SheduledDuration$DATE',(self.GetFieldValueAsFloat('SheduledDuration$DATE')*mOrigCountOfPersons)/self.GetFieldValueAsFloat('SolverRole_id.X_PocetPracovniku'));
 end;
 end;
end;

begin
end.