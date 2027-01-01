uses 'eu.abra.alec.SALIX.GenEAN.libs';
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mUnits: TNxCustomBusinessMonikerCollection;
  i: Integer;
begin
  if NxIsBlank(Self.GetFieldValueAsString('EAN')) then begin
    mUnits:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('StoreUnits'));
    for i:= 0 to mUnits.Count -1 do begin
      if mUnits.BusinessObject[i].GetFieldValueAsString('Code') = Self.GetFieldValueAsString('MainUnitCode') then
        mUnits.BusinessObject[i].SetFieldValueAsString('EAN', GenIntEAN(Self, '222'));
    end;
  end;
end;

begin
end.