procedure UHSC(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
begin
  os.SQLExecute('update storecards set ean='''' where hidden=''A'' ');
  os.SQLExecute('update storeunits set ean='''' where parent_id in (select id from storecards where hidden=''A'')');
  os.SQLExecute('update storeeans set ean='''' where parent_id in (select su.id from storeunits su left join storecards s on s.id=su.parent_id where s.hidden=''A'')' );
  Success := True;
  LogInfoStr := '';
end;

begin
end.