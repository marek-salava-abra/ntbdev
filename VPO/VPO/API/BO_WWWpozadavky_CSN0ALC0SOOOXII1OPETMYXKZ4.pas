uses 'eu.vpo.constants.const';

{
Vyvolává se při předvyplňování hodnot daného objektu.
}
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
begin
  if not(DirectoryExists(cRootPath01+'vpo\B_abra\WWW\'+self.GetFieldValueAsString('Code'))) then
   CreateDir(cRootPath01+'vpo\B_abra\WWW\'+self.GetFieldValueAsString('Code'));
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
var
 mCode:string;
begin
  mCode:=self.ObjectSpace.SQLSelectFirstAsString('Select max(code) from defrolldata where clsid='+Quotedstr(Class_BO_Demands)+' and code like '+QuotedStr('PW%'),'');
  if not(NxIsBlank(mCode)) then begin
    mCode:='PW'+ AnsiRightStr('000000'+IntToStr(StrToInt(AnsiRightStr(mCode,7))+1),7);
  end else begin
    mCode:='PW0000001';
  end;
  Self.SetFieldValueAsString('Code',mCode);
end;



begin
end.