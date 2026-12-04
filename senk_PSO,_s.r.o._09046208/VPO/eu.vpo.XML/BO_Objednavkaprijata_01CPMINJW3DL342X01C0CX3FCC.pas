{
Vyvolává se po fyzickém vymazání vlastního objektu z databáze.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
begin
  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
  if mrows.count>0 then begin
    for i:=0 to mRows.count-1 do begin
       mList:=TStringList.Create;
       self.ObjectSpace.SQLSelect(Format('Select id from defrolldata where clsid=''B4RUTE2AI5NOT343YRUXJEJ5PS'' and X_Parent_ID=''%s'' ',[mRows.BusinessObject[i].OID]),mlist);
       if mlist.Count>0 then begin
        for j:=0 to mlist.count-1 do begin
           mBO:=self.ObjectSpace.CreateObject('B4RUTE2AI5NOT343YRUXJEJ5PS');
           mBO.Load(mlist.strings[j],nil);
           mBO.Delete;
        end;
       end;
       mList.free;
    end;
  end;
end;

begin
end.