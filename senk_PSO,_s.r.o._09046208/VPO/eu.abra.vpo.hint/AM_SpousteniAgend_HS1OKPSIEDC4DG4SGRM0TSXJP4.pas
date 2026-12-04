procedure InitSite_Hook(Self: TSiteForm);
Var
  o:TComponent;
  mTime:Integer;
begin
   o := Application.FindComponent('SiteDeskForm');
   mTime:=scrHintTime(self.CompanyObjectSpace);

   If Assigned(o) Then Begin
       Application.HintHidePause:=(1000*mTime);
      End;
end;

function scrHintTime(AOS : TNxCustomObjectSpace) : Integer;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000010 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:=0;
    if mList.Count > 0 then
      Result := StrToInt(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.