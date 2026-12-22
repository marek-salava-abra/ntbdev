{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO:TNxCustomBusinessObject;
begin
  self.SetFieldValueAsFloat('U_TotalWeight',0);
  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
  for i:=0 to mRows.CountOfNotDeleted-1 do begin
    mRowBO:=mRows.BusinessObject[i];
    self.SetFieldValueAsFloat('U_TotalWeight',self.GetFieldValueAsFloat('U_TotalWeight')+(mRowBo.GetFieldValueAsFloat('U_hmotnost')*mrowbo.GetFieldValueAsFloat('Quantity')));
  end;
end;

begin
end.