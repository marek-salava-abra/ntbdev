procedure recreatestoremenu (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);

begin

Success := True;
LogInfoStr := '';

OS.SQLExecute(

      'merge into TABULKAMENU ' + nxCrLf +
      ' using ( ' + nxCrLf +
      ' ' + nxCrLf +
      ' with recursive T (ID, Path) as ( ' + nxCrLf +
      ' select A.ID, cast(rpad(Trim(A.Text),50,'' '') as varchar(1024)) as Path ' + nxCrLf +
      ' from StoreMenu A ' + nxCrLf +
      ' where A.Parent_ID is null ' + nxCrLf +
      ' union all ' + nxCrLf +
      ' select A.ID, cast(T.Path || rpad(Trim(A.Text),50,'' '') as varchar(1024)) as Path ' + nxCrLf +
      ' from T ' + nxCrLf +
      ' join StoreMenu A on A.Parent_ID = T.ID ' + nxCrLf +
      ' ) ' + nxCrLf +
      ' select ' + nxCrLf +
      ' id as aid ' + nxCrLf +
      ' , substring(t.path from 1 for 49) menu_level_1 ' + nxCrLf +
      ' , substring(t.path from 51 for 49) menu_level_2 ' + nxCrLf +
      ' , substring(t.path from 101 for 49) menu_level_3 ' + nxCrLf +
      ' , substring(t.path from 151 for 49) menu_level_4 ' + nxCrLf +
      ' from t ) on tabulkamenu.id=aid ' + nxCrLf +
      ' when not matched then ' + nxCrLf +
      ' insert (id, menu_level_1, menu_level_2, menu_level_3, menu_level_4) values (aid, menu_level_1, menu_level_2, menu_level_3, menu_level_4)');

LogInfoStr := 'Hotovo';


end;


begin

end.