procedure _StartEdit_PostHook(Self: TDynSiteForm);
var
 mC:TControl;
 mUser:TNxCustomBusinessObject;
begin
  if Assigned(self.CurrentObject) then begin
   mUser:=self.CurrentObject.ObjectSpace.CreateObject(Class_SecurityUser);
   mUser.Load(NxGetActualUserID_1(self.CurrentObject),nil);
   if (mUser.GetFieldValueAsBoolean('X_finished')) then begin
     mC := Self.GetParentForm.FindChildControl('mpnFinished');
     TNxCheckBoxMovablePanel(mc).Left:=300;
   end;
  end;
end;

procedure _StopEdit_PostHook(Self: TDynSiteForm);
var
 mC:TControl;
 mUser:TNxCustomBusinessObject;
begin
  if Assigned(self.CurrentObject) then begin
   mUser:=self.CurrentObject.ObjectSpace.CreateObject(Class_SecurityUser);
   mUser.Load(NxGetActualUserID_1(self.CurrentObject),nil);
    if (mUser.GetFieldValueAsBoolean('X_finished')) then begin
     mC := Self.GetParentForm.FindChildControl('mpnFinished');
     TNxCheckBoxMovablePanel(mc).Left:=0;
   end;
  end;
end;


begin
end.