uses 'EU.Aabra.Mask.Validace.lib';
var
m_begin_save,mEnd_save:double;

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
mi:Integer;
begin
  mEnd_save:=now();
  if mEnd_save-m_begin_save<5 then
  mi:=self.ObjectSpace.SQLExecute('Update receivedorders set X_SaveTime=' +  NxFloatToIBStr(mEnd_save-m_begin_save) + ' where id=' +quotedstr(self.oid));
 m_begin_save:=0;
  mEnd_save:=0;
end;



{
Vyvolává se bezprostředně před provedením softvalidace objektu.
}
procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
  m_begin_save:=Now;
end;

begin
end.