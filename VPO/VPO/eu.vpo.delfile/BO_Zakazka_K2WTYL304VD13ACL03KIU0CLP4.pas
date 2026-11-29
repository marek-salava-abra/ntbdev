uses 'eu.vpo.constants.const';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
begin
  if self.GetFieldValueAsString('X_Stav')='1B00000101' then begin
    if FileExists(cRootPath02+'klaes\vyroba\econtrol\rapid-dgl250\'+self.GetFieldValueAsString('Code')+'.ALT') then DeleteFile(cRootPath02+'klaes\vyroba\econtrol\rapid-dgl250\'+self.GetFieldValueAsString('Code')+'.ALT');
    if FileExists(cRootPath02+'klaes\vyroba\econtrol\thorwesten-pbz\'+self.GetFieldValueAsString('Code')+'.PBZ') then DeleteFile(cRootPath02+'klaes\vyroba\econtrol\thorwesten-pbz\'+self.GetFieldValueAsString('Code')+'.PBZ');
    if FileExists(cRootPath02+'klaes\vyroba\econtrol\urban-aks6410\'+self.GetFieldValueAsString('Code')+'.OK') then DeleteFile(cRootPath02+'klaes\vyroba\econtrol\urban-aks6410\'+self.GetFieldValueAsString('Code')+'.OK');
  end;
end;

begin
end.