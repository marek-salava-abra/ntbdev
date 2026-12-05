{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
 mUser:TNxCustomBusinessObject;
 pnMemo:TPanel;
begin
  mUser:=self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.Load(NxGetActualUserID(self.BaseObjectSpace),nil);
  if mUser.GetFieldValueAsBoolean('U_obchodnik') then begin
    pnMemo:= TPanel(self.FindChildControl('pnMemo'));
    pnMemo.Visible:=False;
  end;
end;

begin
end.