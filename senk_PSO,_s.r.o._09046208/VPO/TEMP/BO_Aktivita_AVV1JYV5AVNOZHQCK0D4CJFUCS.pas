{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.create;
  self.ObjectSpace.SQLSelect('Select id from defrolldata where clsid=''PQQWVZ0ZBST455PE3KQYYZRDCG'' and X_Activity_ID='+QuotedStr(self.oid),mList);
  //NxShowSimpleMessage(IntToStr(mlist.Count),nil);
  if mlist.count>0 then begin
    for i:=0 to mList.count-1 do begin
      mbo:=self.ObjectSpace.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
      mbo.load(mlist.strings[i],nil);
      mbo.SetFieldValueAsString('Name',self.DisplayName);
      mbo.SetFieldValueAsString('Code',self.GetFieldValueAsString('BusOrder_ID.Code'));
      if NxIsEmptyOID(mbo.GetFieldValueAsString('X_BusOrder_ID')) then mBO.SetFieldValueAsString('X_BusOrder_ID',self.GetFieldValueAsString('BusOrder_ID'));
      mbo.save;
      mbo.free;
    end;
  end;
end;

begin
end.