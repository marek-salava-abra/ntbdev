procedure DeleteDCL (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
begin
  OS.SQLExecute('delete from datachangeslogs where createdby_id='+Quotedstr('SUPER00000')+' and clsid='+QuotedStr('4K3EXM5PQBCL35CH000ILPWJF4')+' and servercreatedat$date<'+IntToStr(Trunc(date-7)));
  OS.SQLExecute('delete from datachangeslogs where createdby_id='+Quotedstr('SUPER00000')+' and clsid='+QuotedStr('C3V5QDVZ5BDL342M01C0CX3FCC')+' and servercreatedat$date<'+IntToStr(Trunc(date-180)));
  Success := True;
  LogInfoStr := '';
end;

begin
end.