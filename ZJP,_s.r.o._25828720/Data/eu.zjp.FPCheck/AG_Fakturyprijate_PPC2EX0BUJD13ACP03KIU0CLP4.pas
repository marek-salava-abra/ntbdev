procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mUser:TNxCustomBusinessObject;
  mParams:TNxParameters;
begin
  if not Assigned(Self.BaseObjectSpace) then exit;
    mParams:=TNxParameters.Create;
    GetEffectiveFunctionSecurityRights(self.CompanyCache,self.BaseObjectSpace,'PPC2EX0BUJD13ACP03KIU0CLP4',NxGetActualUserID(self.BaseObjectSpace),mParams);
  if (NxAt('G1TDNZSKTVCL33N2010DELDFKK:Supervisor=A',mParams.Text)>0) or (NxAt('EJ2T4X04K1R43DN20ZUNOJEEOO:Opravit=A',mParams.Text)>0) then begin
    mBut:= Self.GetNewAction;
    mBut.ShowControl := True;
    mBut.ShowMenuItem := True;
    mBut.Caption := 'Schválit';
    mBut.Category := 'tabList';
    mBut.OnExecute := @Confirm;
  end;
  mParams.Free;
end;

Procedure Confirm(sender:tcomponent);
var
 mSite:TSiteForm;
 mParams:TNxParameters;
 mOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 i:integer;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=msite.BaseObjectSpace;
  mParams:=TNxParameters.Create;
  mBO:=TDynSiteForm(mSite).CurrentObject;
  if Assigned(mbo) then begin
   mbo.SetFieldValueAsBoolean('X_Confirmed',not(mbo.GetFieldValueAsBoolean('X_confirmed')));
   mbo.SetFieldValueAsString('X_User_ID',NxGetActualUserID_1(mbo));
   mbo.save;
   TDynSiteForm(mSite).CurrentObject.Refresh;
  end;
 { GetEffectiveFunctionSecurityRights(msite.CompanyCache,msite.BaseObjectSpace,'PPC2EX0BUJD13ACP03KIU0CLP4',NxGetActualUserID(mSite.BaseObjectSpace),mParams);
  //GetEffectivePrivileges(mSite.CompanyCache,msite.BaseObjectSpace,NxGetActualUserID_1(mBO),mParams);
  NxShowSimpleMessage(mParams.Text, mSite);
  for i:=0 to mParams.Count-1 do begin
    NxShowSimpleMessage('Název parametru: '+mParams.Params[i].Name+#13#10+
                        'text parametru: '+mParams.Params[i].Text,mSite);
  end;
  mparams.SaveToFile('c:\log\log.txt');}

end;

begin
end.