uses 'eu.vpo.constants.const';




{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
{
Vyvolává se po fyzickém vymazání vlastního objektu z databáze.
}
procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.Create;
  self.ObjectSpace.SQLSelect('Select id from defrolldata where clsid=''PQQWVZ0ZBST455PE3KQYYZRDCG'' and X_Activity_ID='+QuotedStr(self.OID),mList);
  if mlist.Count>0 then begin
    for i:=0 to mlist.Count-1 do begin
     mBO:=self.ObjectSpace.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
     mbo.load(mlist.Strings[i],nil);
     mbo.delete;
    end;
  end;
end;

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
begin
 if self.GetFieldValueAsString('ActQueue_ID')='1900000101' then begin
  if not(DirectoryExists(cRootPath01+'vpo\B_abra\'+self.GetFieldValueAsString('ActQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]))) then begin
  NxCreateDir(cRootPath01+'vpo\B_abra\'+self.GetFieldValueAsString('ActQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]));
  end;
 end;
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
 if self.GetFieldValueAsString('ActQueue_ID')='1900000101' then begin
  if not(DirectoryExists(cRootPath01+'vpo\B_abra\'+self.GetFieldValueAsString('ActQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]))) then begin
  NxCreateDir(cRootPath01+'vpo\B_abra\'+self.GetFieldValueAsString('ActQueue_ID.Code')+'\'+self.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(self.DisplayName,'/','-',[srAll]));
  end;
 end;
end;



begin
end.