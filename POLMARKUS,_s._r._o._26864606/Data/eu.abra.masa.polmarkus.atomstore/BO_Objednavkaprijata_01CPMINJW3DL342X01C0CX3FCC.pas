{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mProcessed:Boolean;
 i:integer;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  self.GetOriginalValue_3('X_PPProcessed', mProcessed);
  if mProcessed and not(self.GetFieldValueAsBoolean('X_PPProcessed')) then begin
    mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
    for i:=0 to mRows.count-1 do begin
      if mRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then begin
        mRows.BusinessObject[i].SetFieldValueAsString('X_WZ_Number','');
        mrows.BusinessObject[i].SetFieldValueAsFloat('X_WZ_Quantity',0);
      end;
    end;
  end;
end;

begin
end.