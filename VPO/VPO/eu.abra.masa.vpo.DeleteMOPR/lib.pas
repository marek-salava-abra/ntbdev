
{DeleteMOPR}


procedure DeleteMOPR(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
begin
  OS.SQLSelect('select id from DefRollData WHERE (Hidden = '+Quotedstr('N')+' ) AND (CLSID = '+
            QuotedStr('PQQWVZ0ZBST455PE3KQYYZRDCG')+' ) AND not(X_activity_id in (select id from crmactivities)) ',mList);
  OS.SQLExecute('delete from DefRollData WHERE (Hidden = '+Quotedstr('N')+' ) AND (CLSID = '+
            QuotedStr('PQQWVZ0ZBST455PE3KQYYZRDCG')+' ) AND not(X_activity_id in (select id from crmactivities)) ');

  Success := True;
  LogInfoStr := 'Smazáno '+IntToStr(mlist.Count)+' záznamů';
end;

begin
end.