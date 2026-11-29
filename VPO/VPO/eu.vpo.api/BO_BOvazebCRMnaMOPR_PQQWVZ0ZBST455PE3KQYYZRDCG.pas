{
Umožňuje ovlivnit validaci.

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i:integer;
begin
  if NxGetActualUserID_1(self)='14C0000101' then begin
         mbo:=self.ObjectSpace.CreateObject(Class_CRMActivity);
         mBO.Load(self.GetFieldValueAsString('X_Activity_ID'),nil);
         self.SetFieldValueAsFloat('U_Price',NxRoundByValue(self.GetFieldValueAsFloat('U_Quantity')*self.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(mBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='1' then self.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(self.GetFieldValueAsFloat('U_Quantity')*self.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(mBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='2' then self.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(self.GetFieldValueAsFloat('U_Quantity')*self.GetFieldValueAsFloat('X_MOPR_ID.X_Cena2'),ctArithmetic,1));
         if IntToStr(mBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='3' then self.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(self.GetFieldValueAsFloat('U_Quantity')*self.GetFieldValueAsFloat('X_MOPR_ID.X_Cena3'),ctArithmetic,1));
         self.SetFieldValueAsFloat('U_Price',Round(self.GetFieldValueAsFloat('U_Price')));
         mbo.free;
     end;

end; }

begin
end.