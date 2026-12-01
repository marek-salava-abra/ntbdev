{
Vyvoláva sa pred fyzickým uložením vlastných dát objektu do databázy.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if nxisblank(self.GetFieldValueAsString('Name')) then begin
        self.setFieldValueAsString('Name',self.GetFieldValueAsString('Storecard_ID.Name'));
  end;
end;

begin
end.